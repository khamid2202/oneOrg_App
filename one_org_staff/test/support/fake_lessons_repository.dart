import 'package:one_org_staff/features/grades/domain/gradebook.dart';
import 'package:one_org_staff/features/lessons/domain/lessons_repository.dart';

/// An in-memory teaching day that records what the app sends.
class FakeLessonsRepository implements LessonsRepository {
  FakeLessonsRepository({
    this.day = const LessonDay(lessons: []),
    this.periods = const [],
    GradingSheet? sheet,
    this.reasons = const BehaviorReasons(),
  }) : sheet =
           sheet ??
           GradingSheet(lesson: const LessonDetail(id: 1), students: const []);

  LessonDay day;
  List<BellPeriod> periods;
  GradingSheet sheet;
  BehaviorReasons reasons;
  List<RecentGrade> recentGrades = const [];
  List<GradebookPair> gradebookPairs = const [];
  Gradebook gradebook = const Gradebook();
  final List<(int, int)> gradebookLoads = [];
  BehaviorRoster roster = const BehaviorRoster();
  List<BehaviorHistoryEntry> history = const [];
  BehaviorStatistics statistics = const BehaviorStatistics();
  int historyLoads = 0;

  /// Thrown by [upload] while set: stands in for no connection or a refusal.
  Exception? uploadError;

  int dayLoads = 0;
  bool cleared = false;
  final List<UploadKind> uploadOrder = [];
  final List<List<Map<String, dynamic>>> attendanceSaves = [];
  final List<List<Map<String, dynamic>>> gradeSaves = [];
  final List<Map<String, dynamic>> behaviorSaves = [];
  final List<BehaviorMark> behaviorMarks = [];
  final List<Map<String, dynamic>> homeworkSaves = [];
  final List<Map<String, dynamic>> objectiveSaves = [];

  /// The Tests page's week, and the test switches it sent.
  List<TeacherLesson> records = const [];
  final List<Map<String, dynamic>> testSwitches = [];

  /// Thrown once by [setTestDay] unless the body discards scores.
  TestDayConflict? testConflict;

  @override
  Future<LessonDay> getDay(DateTime date) async {
    dayLoads += 1;
    return day;
  }

  @override
  Future<List<BellPeriod>> getPeriods({
    int? academicYearId,
    required DateTime date,
  }) async => periods;

  @override
  Future<GradingSheet> getSheet(int lessonId) async => sheet;

  @override
  Future<List<RecentGrade>> getRecentGrades({int limit = 3}) async =>
      recentGrades;

  @override
  Future<void> upload(
    UploadKind kind,
    int lessonId,
    Map<String, dynamic> body,
  ) async {
    final error = uploadError;
    if (error != null) throw error;
    uploadOrder.add(kind);
    List<Map<String, dynamic>> rows(String field) =>
        (body[field] as List).cast<Map<String, dynamic>>().toList();
    switch (kind) {
      case UploadKind.attendance:
        attendanceSaves.add(rows('marks'));
      case UploadKind.grades:
        gradeSaves.add(rows('grades'));
      case UploadKind.behavior:
        behaviorSaves.add(body);
        behaviorMarks.add(
          BehaviorMark(
            id: body['requestId'] as String,
            studentId: (body['studentIds'] as List).first as String,
            type: body['type'] as String,
          ),
        );
      case UploadKind.homework:
        homeworkSaves.add(body);
      case UploadKind.objectives:
        objectiveSaves.add(body);
    }
  }

  @override
  Future<List<TeacherLesson>> getLessonRecords({
    required DateTime from,
    required DateTime to,
    required int teacherId,
  }) async => records;

  final List<int> subjectPicks = [];

  @override
  Future<void> setLessonSubject(int lessonId, int subjectId) async {
    subjectPicks.add(subjectId);
  }

  /// Photos uploaded, by file name.
  final List<String> photoUploads = [];

  @override
  Future<HomeworkPhoto> uploadHomeworkPhoto(
    List<int> bytes,
    String filename,
  ) async {
    photoUploads.add(filename);
    return HomeworkPhoto(
      name: filename,
      url: 'https://cdn.test/${photoUploads.length}.jpg',
    );
  }

  /// Topics picked (null for a clear).
  final List<String?> topicPicks = [];

  @override
  Future<void> setLessonTopic(int lessonId, String? topic) async {
    topicPicks.add(topic);
  }

  /// Pending change requests per lesson, and what was sent.
  final Map<int, List<GradeChangeRequest>> pendingChanges = {};
  final List<Map<String, dynamic>> changeRequests = [];

  @override
  Future<List<GradeChangeRequest>> getPendingChanges(int lessonId) async =>
      pendingChanges[lessonId] ?? const [];

  @override
  Future<List<GradeChangeRequest>> requestGradeChanges(
    int lessonId,
    List<Map<String, dynamic>> grades, {
    String? reason,
  }) async {
    changeRequests.add({
      'lesson': lessonId,
      'grades': grades,
      'reason': reason,
    });
    final list = pendingChanges.putIfAbsent(lessonId, () => []);
    for (final grade in grades) {
      list.add(
        GradeChangeRequest(
          id: list.length + 1,
          studentId: grade['student_id'] as int,
          studentName: 'Student ${grade['student_id']}',
          changes: {
            for (final e in grade.entries)
              if (e.key != 'student_id') e.key: (from: null, to: e.value),
          },
        ),
      );
    }
    return list;
  }

  @override
  Future<void> withdrawGradeChange(int requestId) async {
    for (final list in pendingChanges.values) {
      list.removeWhere((r) => r.id == requestId);
    }
  }

  @override
  Future<void> setTestDay(int lessonId, Map<String, dynamic> body) async {
    final conflict = testConflict;
    if (conflict != null && body['discard_scores'] != true) throw conflict;
    testSwitches.add(body);
  }

  @override
  Future<void> clearOffline() async => cleared = true;

  @override
  Future<List<GradebookPair>> getMyGradebooks({int? academicYearId}) async =>
      gradebookPairs;

  @override
  Future<Gradebook> getGradebook(int groupId, int subjectId) async {
    gradebookLoads.add((groupId, subjectId));
    return gradebook;
  }

  @override
  Future<BehaviorReasons> getBehaviorReasons() async => reasons;

  @override
  Future<BehaviorRoster> getBehaviorRoster() async => roster;

  @override
  Future<List<BehaviorHistoryEntry>> getBehaviorHistory() async {
    historyLoads += 1;
    return history;
  }

  @override
  Future<BehaviorStatistics> getBehaviorStatistics({
    String? from,
    String? to,
  }) async => statistics;

  @override
  Future<List<BehaviorMark>> getBehaviorMarks(int lessonId) async =>
      behaviorMarks;

  LessonPlanObjectives? planObjectives;
  List<ScheduleTask> upcomingTasks = const [];
  final List<(int, bool)> taskDoneCalls = [];

  /// The days upcoming tasks were asked from.
  final List<DateTime> upcomingFrom = [];

  @override
  Future<List<ScheduleTask>> getUpcomingTasks(DateTime from) async {
    upcomingFrom.add(from);
    return upcomingTasks;
  }

  @override
  Future<void> setTaskDone(int taskId, bool done) async =>
      taskDoneCalls.add((taskId, done));

  final List<(int, String)> taskRejects = [];

  @override
  Future<void> rejectTask(int taskId, String reason) async =>
      taskRejects.add((taskId, reason));

  @override
  Future<LessonPlanObjectives?> getPlanObjectives(int lessonId) async =>
      planObjectives;
}
