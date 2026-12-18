import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:one_org_staff/config/api_config.dart';
import '../../timetable/time_table_repository.dart';
import '../../MyLessons/lesson_points_repository.dart';
import '../../branches/domain/branches_repository.dart';
import '../../lessons/application/lessons_outbox.dart';
import '../../me/domain/my_records.dart';
import '../../MyClass/class_insights.dart';
import '../../search/domain/app_search.dart';
import '../../lessons/domain/lessons_repository.dart';
import '../../colleagues/domain/colleagues_repository.dart';
import '../../exams/domain/exams_repository.dart';
import '../../notifications/domain/notifications_repository.dart';
import '../../point_report/domain/point_report_repository.dart';
import '../../../shared/api_client.dart';
import '../data/google_auth_service.dart';
import '../data/passkey_service.dart';
import '../data/token_storage.dart';
import '../domain/auth_repository.dart';

enum AuthStatus { checking, unauthenticated, authenticated }

class AuthController extends ChangeNotifier {
  AuthController({
    required AuthRepository authRepository,
    required TokenStorage tokenStorage,
    TimetableRepository? timetableRepository,
    LessonPointsRepository? pointsRepository,
    ColleaguesRepository? colleaguesRepository,
    PointReportRepository? pointReportRepository,
    ExamsRepository? examsRepository,
    NotificationsRepository? notificationsRepository,
    BranchesRepository? branchesRepository,
    this.lessons,
    this.outbox,
    this.me,
    this.search,
    this.classInsights,
    this.api,
    this.passkeys,
    this.google,
  }) : _authRepository = authRepository,
       _tokenStorage = tokenStorage,
       _timetableRepository = timetableRepository,
       _pointsRepository = pointsRepository,
       _colleaguesRepository = colleaguesRepository,
       _pointReportRepository = pointReportRepository,
       _examsRepository = examsRepository,
       _notificationsRepository = notificationsRepository,
       _branchesRepository = branchesRepository;

  final AuthRepository _authRepository;
  final TokenStorage _tokenStorage;
  final TimetableRepository? _timetableRepository;
  final LessonPointsRepository? _pointsRepository;
  final ColleaguesRepository? _colleaguesRepository;
  final PointReportRepository? _pointReportRepository;
  final ExamsRepository? _examsRepository;
  final NotificationsRepository? _notificationsRepository;
  final BranchesRepository? _branchesRepository;

  /// The teaching day. Null in a test harness that doesn't exercise it.
  final LessonsRepository? lessons;

  /// Attendance, scores and behavior marks on their way to the server.
  final LessonsOutbox? outbox;

  /// The signed-in person's own plan, points and savings.
  final MyRepository? me;

  /// People search for the app-wide search screen.
  final SearchRepository? search;

  /// A class's grades and behavior, for My Class.
  final ClassInsightsRepository? classInsights;

  /// Plain JSON access for the pages ported from the web without a repository
  /// of their own. Null in a test harness; those pages are then hidden.
  final ApiClient? api;

  /// Runs just before the session token is discarded on sign-out, while an
  /// authenticated call is still possible. [PushService] hangs the
  /// device-token teardown off this — a token left registered would keep
  /// pushing this user's notifications to a phone they signed out of.
  /// Failures here never block the sign-out.
  Future<void> Function()? onBeforeSignOut;

  /// Passkey sign-in and the after-sign-in offer. Null in a test harness.
  final PasskeyService? passkeys;

  /// Google sign-in and linking. Null when this build has no Google client
  /// IDs for the platform (see [GoogleSignInConfig]); the buttons hide.
  final GoogleAuthService? google;

  bool get showGoogleSignIn => google != null;

  /// The last Google sign-in picked an account no OneOrg account is linked
  /// to, so the login screen says how to link it (in the user's language).
  bool _googleNotLinked = false;
  bool get googleNotLinked => _googleNotLinked;

  /// Usernames that already answered the passkey offer on this device.
  static const _passkeyOfferDoneKey = 'passkey_offer_done';

  bool _offerPasskey = false;
  String? _offerUsername;

  /// Set once a passkey is known for the account on this phone (added here,
  /// used here, or found on the account at sign-in), so the login screen
  /// offers passkey sign-in only to people who set one up.
  static const _passkeyHereKey = 'passkey_on_device';
  bool _passkeyHere = false;

  bool get showPasskeySignIn => passkeys != null && _passkeyHere;

  Future<void> _setPasskeyHere(bool value) async {
    if (_passkeyHere == value) return;
    _passkeyHere = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_passkeyHereKey, value);
    } catch (_) {
      // Kept for this run only.
    }
  }

  /// Right after a password sign-in: suggest adding a passkey, once per user
  /// on this device, and only when they have none yet.
  bool get offerPasskey => _offerPasskey;

  AuthStatus _status = AuthStatus.checking;
  bool _isSubmitting = false;
  String? _errorMessage;

  AuthStatus get status => _status;

  bool get isSubmitting => _isSubmitting;

  String? get errorMessage => _errorMessage;

  /// The last sign-in failed because the phone couldn't reach the server,
  /// so the login screen says so (in the user's language) instead of a
  /// generic failure.
  bool _offline = false;
  bool get offline => _offline;

  static bool _isNoConnection(Object error) =>
      error is http.ClientException || error is TimeoutException;

  Future<AppUserProfile> loadCurrentUserProfile() async {
    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    return _authRepository.getCurrentUser(token);
  }

  Future<List<Branch>?> loadMyBranches() async {
    final branchesRepository = _branchesRepository;
    if (branchesRepository == null) {
      throw const AuthFailure('Branches are not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    return branchesRepository.getMyBranches(token);
  }

  Future<String?> uploadProfilePicture({
    required int userId,
    required List<int> bytes,
    required String filename,
  }) async {
    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    return _authRepository.uploadProfilePicture(
      token,
      userId: userId,
      bytes: bytes,
      filename: filename,
    );
  }

  Future<String?> removeProfilePicture({required int userId}) async {
    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    return _authRepository.removeProfilePicture(token, userId: userId);
  }

  Future<void> restoreSession() async {
    _status = AuthStatus.checking;
    _errorMessage = null;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 2),
      );
      _passkeyHere = prefs.getBool(_passkeyHereKey) ?? false;
    } catch (_) {
      // No passkey button this time.
    }

    String? storedToken;
    try {
      storedToken = await _tokenStorage.readToken().timeout(
        const Duration(seconds: 12),
      );
    } catch (_) {
      _errorMessage =
          'Could not read your saved session. Try signing in again.';
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }
    if (storedToken == null || storedToken.isEmpty) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }

    try {
      await _authRepository.validate(storedToken);
      _status = AuthStatus.authenticated;
    } on AuthFailure {
      await _tokenStorage.clearToken();
      _status = AuthStatus.unauthenticated;
    } catch (_) {
      // No connection or a server error says nothing about the session, and
      // the teaching day has to open offline. An expired token is caught by
      // the first call that reaches the server.
      _status = AuthStatus.authenticated;
    }

    notifyListeners();
  }

  Future<bool> signIn({
    required String username,
    required String password,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    _offline = false;
    _googleNotLinked = false;
    notifyListeners();

    try {
      final token = await _authRepository.signIn(
        username: username,
        password: password,
      );
      await _tokenStorage
          .writeToken(token)
          .timeout(const Duration(seconds: 12));
      await _decidePasskeyOffer(token, username);
      _status = AuthStatus.authenticated;
      return true;
    } on AuthFailure catch (error) {
      _errorMessage = error.message;
      _status = AuthStatus.unauthenticated;
      return false;
    } catch (error) {
      _offline = _isNoConnection(error);
      _errorMessage = 'Unable to sign in right now.';
      _status = AuthStatus.unauthenticated;
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<String> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    return _authRepository.updatePassword(
      token,
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  /// Signs in with a passkey on this phone. Returns false when the user
  /// closed the system sheet or it failed ([errorMessage] says why).
  Future<bool> signInWithPasskey() async {
    final service = passkeys;
    if (service == null || _isSubmitting) return false;
    _isSubmitting = true;
    _errorMessage = null;
    _offline = false;
    _googleNotLinked = false;
    notifyListeners();
    try {
      final token = await service.signIn();
      await _tokenStorage
          .writeToken(token)
          .timeout(const Duration(seconds: 12));
      unawaited(_setPasskeyHere(true));
      _status = AuthStatus.authenticated;
      return true;
    } on PasskeyCancelled {
      return false;
    } on http.ClientException {
      _offline = true;
      _errorMessage = 'Unable to sign in right now.';
      return false;
    } on TimeoutException {
      _offline = true;
      _errorMessage = 'Unable to sign in right now.';
      return false;
    } catch (error) {
      _errorMessage = switch (passkeyProblemOf(error)) {
        PasskeyProblem.noneOnDevice =>
          'No passkey for this account on this phone. Sign in with your password.',
        PasskeyProblem.unavailable =>
          "Passkeys aren't available here yet. Sign in with your password.",
        PasskeyProblem.rejected =>
          "The passkey wasn't accepted. Try again or use your password.",
        _ => 'Unable to sign in with a passkey right now.',
      };
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Signs in with a Google account. Returns false when the user closed the
  /// account picker or it failed ([errorMessage] / [googleNotLinked] say why).
  Future<bool> signInWithGoogle() async {
    final service = google;
    if (service == null || _isSubmitting) return false;
    _isSubmitting = true;
    _errorMessage = null;
    _offline = false;
    _googleNotLinked = false;
    notifyListeners();
    try {
      final token = await service.signIn();
      await _tokenStorage
          .writeToken(token)
          .timeout(const Duration(seconds: 12));
      _status = AuthStatus.authenticated;
      return true;
    } on GoogleCancelled {
      return false;
    } on GoogleNotLinked {
      _googleNotLinked = true;
      return false;
    } on AuthFailure catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (error) {
      if (kDebugMode) debugPrint('Google sign-in failed: $error');
      _offline = _isNoConnection(error);
      _errorMessage = 'Unable to sign in with Google right now.';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<LinkedGoogle?> linkedGoogle() async =>
      google?.linked(await _requireToken());

  /// Opens Google's account picker; throws [GoogleCancelled] if it is closed.
  Future<void> linkGoogle() async => google?.link(await _requireToken());

  Future<void> unlinkGoogle() async => google?.unlink(await _requireToken());

  /// Creates a passkey for the signed-in account. Throws [PasskeyCancelled]
  /// if the user closes the system sheet.
  Future<void> addPasskey() async {
    final service = passkeys;
    if (service == null) {
      throw const AuthFailure('Passkeys are not configured.');
    }
    await service.add(await _requireToken());
    await _setPasskeyHere(true);
  }

  Future<List<StaffPasskey>> listPasskeys() async {
    final service = passkeys;
    if (service == null) return const [];
    final items = await service.list(await _requireToken());
    unawaited(_setPasskeyHere(items.isNotEmpty));
    return items;
  }

  Future<void> renamePasskey(String id, String name) async =>
      passkeys?.rename(await _requireToken(), id, name);

  Future<void> removePasskey(String id) async =>
      passkeys?.remove(await _requireToken(), id);

  /// The offer was answered (a passkey added, or "Not now"): don't ask this
  /// user again on this device.
  Future<void> closePasskeyOffer() async {
    final username = _offerUsername;
    _offerPasskey = false;
    _offerUsername = null;
    notifyListeners();
    if (username == null) return;
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 2),
      );
      final done = prefs.getStringList(_passkeyOfferDoneKey) ?? const [];
      if (!done.contains(username)) {
        await prefs.setStringList(_passkeyOfferDoneKey, [...done, username]);
      }
    } catch (_) {
      // Worst case the offer shows once more.
    }
  }

  Future<void> _decidePasskeyOffer(String token, String username) async {
    _offerPasskey = false;
    final service = passkeys;
    // Android only for now: iOS passkeys need the Associated Domains
    // capability and oneorg.uz's apple-app-site-association listing
    // 26HFU5FKH2.com.oneorg.staff, neither of which is set up yet.
    final phone =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    if (service == null || !phone) return;
    final key = username.trim().toLowerCase();
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 2),
      );
      final has = await service
          .hasAny(token)
          .timeout(const Duration(seconds: 4));
      unawaited(_setPasskeyHere(has));
      if ((prefs.getStringList(_passkeyOfferDoneKey) ?? const []).contains(
        key,
      )) {
        return;
      }
      if (!has) {
        _offerPasskey = true;
        _offerUsername = key;
      }
    } catch (_) {
      // Can't tell: don't hold up the sign-in.
    }
  }

  Future<String> _requireToken() async {
    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }
    return token;
  }

  Future<ProfileContact> loadContact() async =>
      _authRepository.loadContact(await _requireToken());

  Future<ProfileContact> saveContact({
    required String email,
    required String phone,
  }) async => _authRepository.updateContact(
    await _requireToken(),
    email: email,
    phone: phone,
  );

  Future<void> sendSuggestion({
    required String message,
    required bool anonymous,
  }) async => _authRepository.sendSuggestion(
    await _requireToken(),
    message: message,
    anonymous: anonymous,
  );

  Future<TimetableDaySchedule> loadMyLessonsForDate(DateTime date) async {
    final timetableRepository = _timetableRepository;
    if (timetableRepository == null) {
      throw const AuthFailure('Timetable is not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    return timetableRepository.getMyLessons(token, date: date);
  }

  Future<TimetableDaySchedule> loadTimetableForDate(DateTime date) {
    return loadMyLessonsForDate(date);
  }

  Future<List<TimetableLesson>> loadFullTimetable({int? academicYearId}) async {
    final timetableRepository = _timetableRepository;
    if (timetableRepository == null) {
      throw const AuthFailure('Timetable is not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    return timetableRepository.getTimetable(
      token,
      academicYearId: academicYearId,
    );
  }

  Future<List<Colleague>> loadColleagues() async {
    final colleaguesRepository = _colleaguesRepository;
    if (colleaguesRepository == null) {
      throw const AuthFailure('Colleagues are not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    return colleaguesRepository.getColleagues(token);
  }

  Future<List<StudentPoint>> loadPointsForReport({
    required int groupId,
    required DateTime start,
    required DateTime end,
  }) async {
    final pointReportRepository = _pointReportRepository;
    if (pointReportRepository == null) {
      throw const AuthFailure('The point report is not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    return pointReportRepository.getPoints(
      token,
      groupId: groupId,
      start: start,
      end: end,
    );
  }

  /// Shared guard for the exam calls: both a configured repository and a live
  /// session are required before any of them can run.
  Future<T> _withExams<T>(
    Future<T> Function(ExamsRepository repo, String token) action,
  ) async {
    final examsRepository = _examsRepository;
    if (examsRepository == null) {
      throw const AuthFailure('Exams are not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    return action(examsRepository, token);
  }

  Future<List<ExamPeriod>> loadExamPeriods({
    bool? isActive,
    int? academicYearId,
  }) {
    return _withExams(
      (repo, token) => repo.getExamPeriods(
        token,
        isActive: isActive,
        academicYearId: academicYearId,
      ),
    );
  }

  Future<List<Exam>> loadExams({int? examPeriodId}) => _withExams(
    (repo, token) => repo.getExams(token, examPeriodId: examPeriodId),
  );

  Future<Exam> createExam({
    required int examPeriodId,
    required int subjectId,
    required List<int> groupIds,
    required int maxScore,
  }) {
    return _withExams(
      (repo, token) => repo.createExam(
        token,
        examPeriodId: examPeriodId,
        subjectId: subjectId,
        groupIds: groupIds,
        maxScore: maxScore,
      ),
    );
  }

  Future<void> deleteExam(int examId) =>
      _withExams((repo, token) => repo.deleteExam(token, examId: examId));

  Future<List<SubjectEntry>> loadSubjects() =>
      _withExams((repo, token) => repo.getSubjects(token));

  Future<List<ExamResult>> loadExamResults(int examId) =>
      _withExams((repo, token) => repo.getExamResults(token, examId: examId));

  Future<void> createExamResultsBulk(List<ExamResultDraft> drafts) =>
      _withExams((repo, token) => repo.createExamResultsBulk(token, drafts));

  Future<void> updateExamResult({
    required int resultId,
    required double score,
  }) {
    return _withExams(
      (repo, token) =>
          repo.updateExamResult(token, resultId: resultId, score: score),
    );
  }

  Future<void> deleteExamResult(int resultId) => _withExams(
    (repo, token) => repo.deleteExamResult(token, resultId: resultId),
  );

  Future<List<AcademicYearEntry>> loadAcademicYears() async {
    final pointsRepository = _pointsRepository;
    if (pointsRepository == null) {
      throw const AuthFailure('Academic years are not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    return pointsRepository.getAcademicYears(token);
  }

  Future<List<GuardianEntry>> loadGuardians(int personId) => _withPoints(
    (repo, token) => repo.getGuardians(token, personId: personId),
  );

  Future<GuardianEntry> createGuardian({
    required int personId,
    required String fullName,
    required String relation,
    required String phone,
    String? workAddress,
    String? position,
  }) {
    return _withPoints(
      (repo, token) => repo.createGuardian(
        token,
        personId: personId,
        fullName: fullName,
        relation: relation,
        phone: phone,
        workAddress: workAddress,
        position: position,
      ),
    );
  }

  Future<GuardianEntry> updateGuardian({
    required int guardianId,
    String? fullName,
    String? relation,
    String? phone,
    String? workAddress,
    String? position,
  }) {
    return _withPoints(
      (repo, token) => repo.updateGuardian(
        token,
        guardianId: guardianId,
        fullName: fullName,
        relation: relation,
        phone: phone,
        workAddress: workAddress,
        position: position,
      ),
    );
  }

  Future<void> deleteGuardian(int guardianId) => _withPoints(
    (repo, token) => repo.deleteGuardian(token, guardianId: guardianId),
  );

  Future<List<DocumentEntry>> loadDocuments(int personId) => _withPoints(
    (repo, token) => repo.getDocuments(token, personId: personId),
  );

  Future<DocumentEntry> createDocument({
    required int personId,
    required String documentName,
    required String documentType,
    required List<int> bytes,
    required String filename,
  }) {
    return _withPoints(
      (repo, token) => repo.createDocument(
        token,
        personId: personId,
        documentName: documentName,
        documentType: documentType,
        bytes: bytes,
        filename: filename,
      ),
    );
  }

  Future<void> deleteDocument(int documentId) => _withPoints(
    (repo, token) => repo.deleteDocument(token, documentId: documentId),
  );

  /// Shared guard for the person-scoped calls: both a configured repository and
  /// a live session are required before any of them can run.
  Future<T> _withPoints<T>(
    Future<T> Function(LessonPointsRepository repo, String token) action,
  ) async {
    final pointsRepository = _pointsRepository;
    if (pointsRepository == null) {
      throw const AuthFailure('Student details are not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    return action(pointsRepository, token);
  }

  Future<String?> uploadPersonPicture({
    required int personId,
    required List<int> bytes,
    required String filename,
  }) async {
    final pointsRepository = _pointsRepository;
    if (pointsRepository == null) {
      throw const AuthFailure('Student details are not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    return pointsRepository.uploadPersonPicture(
      token,
      personId: personId,
      bytes: bytes,
      filename: filename,
    );
  }

  Future<String?> removePersonPicture({required int personId}) async {
    final pointsRepository = _pointsRepository;
    if (pointsRepository == null) {
      throw const AuthFailure('Student details are not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    return pointsRepository.removePersonPicture(token, personId: personId);
  }

  Future<PersonDetails> updatePersonDetails({
    required int personId,
    required Map<String, String> changes,
  }) async {
    final pointsRepository = _pointsRepository;
    if (pointsRepository == null) {
      throw const AuthFailure('Student details are not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    return pointsRepository.updatePersonDetails(
      token,
      personId: personId,
      changes: changes,
    );
  }

  Future<List<StudentEntry>> loadStudentsForGroup(
    int groupId, {
    bool includeContacts = false,
  }) async {
    final pointsRepository = _pointsRepository;
    if (pointsRepository == null) {
      throw const AuthFailure('Points are not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    return pointsRepository.getStudentsForGroup(
      token,
      groupId: groupId,
      includeContacts: includeContacts,
    );
  }

  /// The rewards roster: one class, or every student when [groupId] is null.
  Future<List<StudentEntry>> loadAllStudents({int? groupId}) async {
    final pointsRepository = _pointsRepository;
    if (pointsRepository == null) {
      throw const AuthFailure('Points are not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    return pointsRepository.getAllStudents(token, groupId: groupId);
  }

  /// Net point balances keyed by person id, for the same scope as
  /// [loadAllStudents].
  Future<Map<int, double>> loadPointTotalsByStudent({int? groupId}) async {
    final pointsRepository = _pointsRepository;
    if (pointsRepository == null) {
      throw const AuthFailure('Points are not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    return pointsRepository.getPointTotalsByStudent(token, groupId: groupId);
  }

  Future<void> savePointsBulk(List<StudentPointDraft> points) async {
    if (points.isEmpty) {
      return;
    }

    final pointsRepository = _pointsRepository;
    if (pointsRepository == null) {
      throw const AuthFailure('Points are not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    await pointsRepository.createPointsBulk(token, points);
  }

  /// Defaults to the configured year; My Class passes the year the teacher
  /// picked so the roster follows the dropdown.
  Future<List<GroupEntry>> loadGroups({int? academicYearId}) async {
    final pointsRepository = _pointsRepository;
    if (pointsRepository == null) {
      throw const AuthFailure('Points are not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    return pointsRepository.getGroups(
      token,
      academicYearId: academicYearId ?? ApiConfig.academicYearId,
    );
  }

  Future<List<ContactEntry>> loadContactsForStudent(int personId) async {
    final pointsRepository = _pointsRepository;
    if (pointsRepository == null) {
      throw const AuthFailure('Contacts are not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    return pointsRepository.getContactsForStudent(token, personId: personId);
  }

  Future<ContactEntry> createContact({
    required int personId,
    required String fullName,
    required String relationship,
    required String phoneNumber,
  }) async {
    final pointsRepository = _pointsRepository;
    if (pointsRepository == null) {
      throw const AuthFailure('Contacts are not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    return pointsRepository.createContact(
      token,
      personId: personId,
      fullName: fullName,
      relationship: relationship,
      phoneNumber: phoneNumber,
    );
  }

  Future<ContactEntry> updateContact({
    required int contactId,
    String? fullName,
    String? relationship,
    String? phoneNumber,
  }) async {
    final pointsRepository = _pointsRepository;
    if (pointsRepository == null) {
      throw const AuthFailure('Contacts are not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    return pointsRepository.updateContact(
      token,
      contactId: contactId,
      fullName: fullName,
      relationship: relationship,
      phoneNumber: phoneNumber,
    );
  }

  Future<void> deleteContact(int contactId) async {
    final pointsRepository = _pointsRepository;
    if (pointsRepository == null) {
      throw const AuthFailure('Contacts are not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    await pointsRepository.deleteContact(token, contactId: contactId);
  }

  Future<NotificationPage> loadNotifications({
    int page = 1,
    int limit = 20,
    bool? isRead,
  }) async {
    final notificationsRepository = _notificationsRepository;
    if (notificationsRepository == null) {
      throw const AuthFailure('Notifications are not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    return notificationsRepository.getNotifications(
      token,
      page: page,
      limit: limit,
      isRead: isRead,
    );
  }

  Future<int> loadUnreadNotificationCount() async {
    final notificationsRepository = _notificationsRepository;
    if (notificationsRepository == null) {
      throw const AuthFailure('Notifications are not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    return notificationsRepository.getUnreadCount(token);
  }

  Future<void> markNotificationRead(int id) async {
    final notificationsRepository = _notificationsRepository;
    if (notificationsRepository == null) {
      throw const AuthFailure('Notifications are not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    await notificationsRepository.markAsRead(token, id: id);
  }

  Future<void> markAllNotificationsRead() async {
    final notificationsRepository = _notificationsRepository;
    if (notificationsRepository == null) {
      throw const AuthFailure('Notifications are not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    await notificationsRepository.markAllAsRead(token);
  }

  Future<void> registerDeviceToken({
    required String deviceToken,
    required String platform,
  }) async {
    final notificationsRepository = _notificationsRepository;
    if (notificationsRepository == null) {
      throw const AuthFailure('Notifications are not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    await notificationsRepository.registerDeviceToken(
      token,
      deviceToken: deviceToken,
      platform: platform,
    );
  }

  Future<void> unregisterDeviceToken(String deviceToken) async {
    final notificationsRepository = _notificationsRepository;
    if (notificationsRepository == null) {
      throw const AuthFailure('Notifications are not configured.');
    }

    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      throw const AuthFailure('No active session found.');
    }

    await notificationsRepository.unregisterDeviceToken(
      token,
      deviceToken: deviceToken,
    );
  }

  Future<void> signOut() async {
    // Every step is best effort with a time limit: a slow server or a failed
    // cleanup must never leave the user stuck on a screen they asked to leave.
    const limit = Duration(seconds: 8);
    String? token;
    try {
      token = await _tokenStorage.readToken().timeout(limit);
    } catch (_) {}
    if (token != null && token.isNotEmpty) {
      try {
        await onBeforeSignOut?.call().timeout(limit);
      } catch (_) {
        // A device left registered is better than a user stuck.
      }

      try {
        await _authRepository.revoke(token).timeout(limit);
      } catch (_) {
        // We still want to log out locally even if revoke fails
      }
    }

    try {
      outbox?.clear();
      await lessons?.clearOffline().timeout(limit);
    } catch (_) {}
    try {
      await _tokenStorage.clearToken().timeout(limit);
    } catch (_) {}
    _offerPasskey = false;
    _offerUsername = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
