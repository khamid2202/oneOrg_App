import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/lesson_grading.dart';
import '../domain/lessons_repository.dart';
import 'lessons_outbox.dart';

enum SheetProblem {
  minutesMissing,
  attendanceFirst,
  commentRequired,
  testPoints,
}

/// The server's rows with this lesson's saves still on the phone laid over
/// them, so the sheet shows what the teacher saved before it has uploaded.
List<SheetStudent> withWaitingSaves(
  List<SheetStudent> rows,
  List<OutboxEntry> waiting,
) {
  final byId = {for (final row in rows) row.studentId: row};
  for (final entry in waiting) {
    switch (entry.kind) {
      case UploadKind.attendance:
        for (final mark in entry.body['marks'] as List) {
          byId[mark['student_id']]?.applyMark(
            mark['status'] as String,
            mark['minutes_late'] as int?,
          );
        }
      case UploadKind.grades:
        for (final grade in entry.body['grades'] as List) {
          final row = byId[grade['student_id']];
          if (row == null) continue;
          for (final field in teacherScoreFields) {
            if ((grade as Map).containsKey(field)) {
              row.scores[field] = grade[field] as int?;
            }
          }
          if ((grade as Map).containsKey('comment')) {
            row.comment = grade['comment'] as String? ?? '';
          }
          if (grade.containsKey('test_points')) {
            row.testPoints = (grade['test_points'] as num?)?.toDouble();
          }
        }
      case UploadKind.behavior:
      case UploadKind.homework:
      case UploadKind.objectives:
        break; // Behavior through marksOf; the others through the lesson.
    }
  }
  return rows;
}

/// One lesson's sheet: the server's rows plus a local draft per student.
/// Saving never waits for the network: changes go to the [LessonsOutbox] and
/// the sheet shows them as saved at once.
class GradingSheetController extends ChangeNotifier {
  GradingSheetController({
    required LessonsRepository repository,
    required LessonsOutbox outbox,
    required this.lessonId,
    DateTime Function()? clock,
  }) : _repository = repository,
       _outbox = outbox,
       _clock = clock ?? DateTime.now {
    _outbox.addListener(_outboxChanged);
    _uploaded = _outbox.uploaded.listen((id) {
      if (id == lessonId && _outbox.waitingFor(id).isEmpty) {
        unawaited(_refreshFromServer());
      }
    });
  }

  final LessonsRepository _repository;
  final LessonsOutbox _outbox;
  final int lessonId;
  final DateTime Function() _clock;
  late final StreamSubscription<int> _uploaded;

  LessonDetail? _lesson;
  List<SheetStudent> _students = const [];
  Map<int, GradeDraft> _drafts = const {};
  bool _loading = true;
  bool _edited = false;
  bool _disposed = false;
  Object? _loadError;

  BehaviorReasons _reasons = const BehaviorReasons();
  HomeworkStep _homework = const HomeworkStep();
  Timer? _homeworkTyping;
  List<AgendaItem> _agenda = const [];
  LessonPlanObjectives? _plan;
  Map<String, List<BehaviorMark>> _marksByStudent = const {};

  LessonDetail? get lesson => _lesson;
  List<SheetStudent> get students => _students;
  bool get loading => _loading;
  Object? get loadError => _loadError;
  GradeDraft? draftOf(int studentId) => _drafts[studentId];

  /// The teacher changed something since the last save. Prefilled defaults
  /// don't count, so opening and leaving a lesson doesn't warn.
  bool get hasUnsavedEdits => _edited;

  int get waitingCount => _outbox.waitingFor(lessonId).length;
  int get rejectedCount => _outbox.rejectedFor(lessonId);

  bool get canGiveBehavior =>
      !_reasons.isEmpty && !(_lesson?.isCancelled ?? false);
  BehaviorReasons get behaviorReasons => _reasons;

  /// What the server has, then marks still on their way.
  List<BehaviorMark> marksOf(int studentId) => [
    ...?_marksByStudent['$studentId'],
    for (final entry in _outbox.waitingFor(lessonId))
      if (entry.kind == UploadKind.behavior &&
          (entry.body['studentIds'] as List).contains('$studentId'))
        BehaviorMark(
          id: entry.body['requestId'] as String,
          studentId: '$studentId',
          type: entry.body['type'] as String,
          reasonLabel: _reasonLabel(entry),
          comment: entry.body['comment'] as String?,
        ),
  ];

  String? _reasonLabel(OutboxEntry entry) {
    final ids = entry.body['reasonIds'] as List;
    if (ids.isEmpty) return null;
    return _reasons
        .of(entry.body['type'] as String)
        .where((reason) => reason.id == ids.first)
        .firstOrNull
        ?.label;
  }

  bool get windowClosed {
    final closes = editWindowClosesAt(_lesson?.date, _lesson?.endTime);
    return closes != null && _clock().isAfter(closes);
  }

  /// Marking opens 10 minutes before the lesson; the server refuses earlier.
  DateTime? get opensAt => markingOpensAt(_lesson?.date, _lesson?.startTime);
  bool get notStarted {
    final opens = opensAt;
    return opens != null && _clock().isBefore(opens);
  }

  bool get readOnly =>
      (_lesson?.isCancelled ?? false) || notStarted || windowClosed;

  /// After the window a teacher's score changes go for approval instead of
  /// being saved. Attendance stays locked.
  bool get requestMode =>
      windowClosed &&
      !(_lesson?.isCancelled ?? false) &&
      !notStarted &&
      isGraded &&
      !isTest;

  bool get scoresReadOnly => readOnly && !requestMode;

  /// The lesson can be taught as another subject and is still editable.
  bool get canPickSubject =>
      (_lesson?.subjectOptions.length ?? 0) > 1 && !readOnly;

  /// Makes this lesson [subjectId]; its scores count for that subject.
  Future<void> pickSubject(int subjectId) async {
    if (subjectId == _lesson?.subjectId) return;
    await _repository.setLessonSubject(lessonId, subjectId);
    await load();
  }

  /// Set by [setTopic] until the next [load].
  String? _pickedTopic;
  bool _topicPicked = false;

  /// The picked topic, or null while the plan week's topic is a suggestion.
  String? get topic => _topicPicked ? _pickedTopic : _lesson?.topic;

  /// Picks the lesson's topic (null clears it), then re-reads the lesson:
  /// the homework options follow the chosen topic's plan week. Scores and
  /// attendance on screen stay.
  Future<void> setTopic(String? topic) async {
    final value = topic?.trim();
    if (value != null && value.isEmpty) return;
    final saved = value == null || value.length <= 255
        ? value
        : value.substring(0, 255);
    await _repository.setLessonTopic(lessonId, saved);
    _pickedTopic = saved;
    _topicPicked = true;
    _notify();
    try {
      final sheet = await _repository.getSheet(lessonId);
      if (!_disposed) _setLesson(sheet.lesson);
    } catch (_) {
      // The next load catches up.
    }
    _notify();
  }

  List<GradeChangeRequest> _pending = const [];

  /// This lesson's grade change requests waiting for approval.
  List<GradeChangeRequest> get pendingChanges => _pending;
  GradeChangeRequest? pendingFor(int studentId) =>
      _pending.where((r) => r.studentId == studentId).firstOrNull;

  /// Homework has no grading window: only a cancelled lesson locks it.
  bool get homeworkReadOnly => _lesson?.isCancelled ?? false;

  bool get isGraded => _lesson?.isGraded ?? true;
  bool get isTest => _lesson?.isTest ?? false;
  int get testMax => _lesson?.testMaxScore ?? 100;

  /// Most homework still empty: saved as a draft, left out of reports.
  bool get isDraft => isGraded && !isTest && isGradesDraft(_drafts.values);

  /// Step 3 as the teacher left it, saved or on its way.
  HomeworkStep get homework => _homework;

  /// The step has a choice that was sent (or is waiting to upload).
  bool get homeworkSaved => _homework.body != null && _homeworkTyping == null;

  /// The lesson's agenda: plan objectives planned for it or done in it.
  List<AgendaItem> get agenda => _agenda;

  /// The lesson's whole plan and the class's pace; null until loaded, or
  /// without a plan.
  LessonPlanObjectives? get plan => _plan;

  bool get hasPlan => _plan != null || _agenda.isNotEmpty;

  /// The first plan objectives the class hasn't covered and that aren't on
  /// the agenda yet.
  List<PlanObjective> get upNext {
    final onAgenda = {for (final a in _agenda) a.key};
    return [
      for (final o in _plan?.all ?? const <PlanObjective>[])
        if (o.doneOn == null && !onAgenda.contains(o.key)) o,
    ].take(5).toList();
  }

  void _outboxChanged() {
    if (!_disposed) notifyListeners();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> load() async {
    _loading = true;
    _loadError = null;
    _notify();
    try {
      final sheet = await _repository.getSheet(lessonId);
      _topicPicked = false;
      _setLesson(sheet.lesson);
      // Nothing is filled in on open: the teacher marks and scores (one by
      // one, or everybody from the header checkboxes).
      _show(_overlaid(sheet.students));
    } catch (error) {
      _loadError = error;
    }
    _loading = false;
    _notify();
    unawaited(loadPlan());
    await Future.wait([_loadBehavior(), _loadPending()]);
  }

  /// The lesson's plan, to pick objectives from (kept for offline use).
  Future<void> loadPlan() async {
    try {
      _plan = await _repository.getPlanObjectives(lessonId);
    } catch (_) {
      // Without the plan the agenda still shows what was picked.
    }
    _notify();
  }

  List<SheetStudent> _overlaid(List<SheetStudent> rows) =>
      withWaitingSaves(rows, _outbox.waitingFor(lessonId));

  Future<void> _loadBehavior() async {
    try {
      _reasons = await _repository.getBehaviorReasons();
      await _reloadMarks();
    } catch (_) {
      // Without access to behavior the sheet just has no thumbs.
      _reasons = const BehaviorReasons();
    }
    _notify();
  }

  Future<void> _reloadMarks() async {
    final byStudent = <String, List<BehaviorMark>>{};
    for (final mark in await _repository.getBehaviorMarks(lessonId)) {
      byStudent.putIfAbsent(mark.studentId, () => []).add(mark);
    }
    _marksByStudent = byStudent;
  }

  /// Everything of this lesson has uploaded: take the server's own copy, unless
  /// the teacher has started changing something again.
  Future<void> _refreshFromServer() async {
    try {
      await _reloadMarks();
      unawaited(loadPlan());
      if (!_edited) {
        final sheet = await _repository.getSheet(lessonId);
        if (!_edited && !_disposed) {
          _setLesson(sheet.lesson);
          _show(_overlaid(sheet.students));
        }
      }
    } catch (_) {
      // What's on screen is already what the teacher saved.
    }
    _notify();
  }

  /// The lesson, with homework and ticks still on their way laid over it.
  /// Typing in progress is kept.
  void _setLesson(LessonDetail lesson) {
    _lesson = lesson;
    var homework = lesson.homeworkStep;
    var agenda = lesson.agenda;
    for (final entry in _outbox.waitingFor(lessonId)) {
      if (entry.kind == UploadKind.homework) {
        final sent = entry.body['attachments'];
        homework = HomeworkStep(
          planItems: homework.planItems,
          choice: entry.body['choice'] as String?,
          text: entry.body['text'] as String?,
          note: entry.body['note'] as String?,
          photos: sent is List
              ? [for (final a in sent) ?HomeworkPhoto.fromJson(a)]
              : homework.photos,
          photosEdited: sent is List,
        );
      } else if (entry.kind == UploadKind.objectives &&
          entry.body['items'] is List) {
        agenda = [
          for (final o in entry.body['items'] as List) ?AgendaItem.fromJson(o),
        ];
      }
    }
    if (_homeworkTyping == null) _homework = homework;
    _agenda = agenda;
  }

  /// Picks or types step 3. A tap saves at once; typing after a pause.
  void changeHomework(HomeworkStep next, {bool typing = false}) {
    _homework = next;
    _homeworkTyping?.cancel();
    _homeworkTyping = null;
    if (typing) {
      _homeworkTyping = Timer(const Duration(milliseconds: 700), flushHomework);
    } else {
      _queueHomework();
    }
    _notify();
  }

  /// Sends what's on screen now (leaving the field, or Done).
  void flushHomework() {
    if (_homeworkTyping == null) return;
    _homeworkTyping?.cancel();
    _homeworkTyping = null;
    _queueHomework();
    _notify();
  }

  /// Photos being uploaded right now.
  int _uploadingPhotos = 0;
  int get uploadingPhotos => _uploadingPhotos;

  /// At most this many photos on one homework (the server's limit).
  static const maxHomeworkPhotos = 10;

  /// Uploads [photos] (JPEG bytes) and adds them to the homework. With no
  /// homework chosen yet it becomes photo-only custom homework. Returns how
  /// many failed; needs a connection.
  Future<int> addHomeworkPhotos(List<List<int>> photos) async {
    final room = maxHomeworkPhotos - _homework.photos.length - _uploadingPhotos;
    final batch = photos.take(room < 0 ? 0 : room).toList();
    _uploadingPhotos += batch.length;
    _notify();
    var failed = photos.length - batch.length;
    final stamp = _clock().millisecondsSinceEpoch;
    await Future.wait([
      for (final (i, bytes) in batch.indexed)
        _repository
            .uploadHomeworkPhoto(bytes, 'homework-$stamp-$i.jpg')
            .then((photo) {
              if (_disposed) return;
              final hw = _homework;
              changeHomework(
                hw.choice == null || hw.choice == HomeworkStep.choiceNone
                    ? hw.copyWith(
                        choice: HomeworkStep.choiceCustom,
                        text: hw.choice == null ? '' : hw.text ?? '',
                        photos: [...hw.photos, photo],
                      )
                    : hw.copyWith(photos: [...hw.photos, photo]),
              );
            })
            .catchError((Object _) {
              failed++;
            })
            .whenComplete(() {
              _uploadingPhotos--;
              _notify();
            }),
    ]);
    return failed;
  }

  /// Takes a photo off. The last one off photo-only homework leaves none.
  void removeHomeworkPhoto(String url) {
    final hw = _homework;
    final photos = [
      for (final p in hw.photos)
        if (p.url != url) p,
    ];
    if (hw.choice == HomeworkStep.choiceCustom &&
        (hw.text ?? '').trim().isEmpty &&
        photos.isEmpty) {
      changeHomework(
        HomeworkStep(
          planItems: hw.planItems,
          choice: HomeworkStep.choiceNone,
          note: hw.note,
          photosEdited: true,
        ),
      );
    } else {
      changeHomework(hw.copyWith(photos: photos));
    }
  }

  void _queueHomework() {
    final body = _homework.body;
    if (body == null) return;
    _outbox.enqueue(
      kind: UploadKind.homework,
      lessonId: lessonId,
      label: _label,
      body: body,
    );
  }

  /// Puts an objective on the agenda, or changes it: planned, or done.
  /// Planning first is optional. Saves at once.
  void setObjective(AgendaItem item) {
    final order = {
      for (final (i, o) in (_plan?.all ?? const <PlanObjective>[]).indexed)
        o.key: i,
    };
    final next =
        [
          for (final o in _agenda)
            if (o.key != item.key) o,
          item,
        ]..sort(
          (a, b) =>
              (order[a.key] ?? 1 << 30).compareTo(order[b.key] ?? 1 << 30),
        );
    _queueAgenda(next);
  }

  /// Takes an objective off the agenda. Saves at once.
  void removeObjective(String key) => _queueAgenda([
    for (final o in _agenda)
      if (o.key != key) o,
  ]);

  void _queueAgenda(List<AgendaItem> next) {
    _agenda = next;
    _outbox.enqueue(
      kind: UploadKind.objectives,
      lessonId: lessonId,
      label: _label,
      body: {
        'items': [for (final o in next) o.toJson()],
      },
    );
    _notify();
  }

  /// Test day: the typed points for a student.
  void setTestPoints(int studentId, String text) => update(studentId, (draft) {
    draft
      ..testInput = text
      ..testPoints = parseTestPoints(text, testMax);
  });

  /// Test day on / off, a new max or a name: online only, then reloads.
  /// [discard] clears the other kind of scores after the teacher agreed.
  Future<void> switchTest(
    Map<String, dynamic> change, {
    bool discard = false,
  }) async {
    await _repository.setTestDay(lessonId, {
      ...change,
      if (discard) 'discard_scores': true,
    });
    _edited = false;
    await load();
  }

  void _show(List<SheetStudent> rows) {
    _students = rows;
    _drafts = {for (final row in rows) row.studentId: row.toDraft()};
  }

  /// Changes one row. Everything on screen goes through here.
  void update(int studentId, void Function(GradeDraft draft) change) {
    final draft = _drafts[studentId];
    if (draft == null) return;
    change(draft);
    _edited = true;
    notifyListeners();
  }

  int countMarked(String status) =>
      _drafts.values.where((draft) => draft.status == status).length;

  /// Every row was created before grading v2 (version 1).
  bool get allOldGrading =>
      _drafts.isNotEmpty && _drafts.values.every((draft) => draft.version == 1);

  int get unmarkedCount =>
      _drafts.values.where((draft) => draft.status == null).length;

  void _updateEvery(
    void Function(GradeDraft draft, GradeDraft original) change,
  ) {
    for (final row in _students) {
      change(_drafts[row.studentId]!, _originalOf(row));
    }
    _edited = true;
    notifyListeners();
  }

  /// Header checkbox: everybody gets [status] (present or absent).
  void markAll(String status) => _updateEvery((draft, _) {
    if (draft.status != status) draft.mark(status);
  });

  /// Unticking it: those marked [status] go back to what the server holds,
  /// which is "not marked" unless attendance was already saved.
  void unmarkAll(String status) => _updateEvery((draft, original) {
    if (draft.status != status) return;
    if (original.status == null) {
      draft.clearMark();
    } else {
      draft.mark(
        original.status!,
        minutes: original.minutesLate,
        keepMinutes: false,
      );
    }
  });

  Iterable<GradeDraft> _gradableFor(String field) => _drafts.values.where(
    (draft) => isGradable(draft.status) && appliesTo(field, draft.version),
  );

  /// Present / late students [field] applies to.
  int gradableCount(String field) => _gradableFor(field).length;

  /// Of those, how many have the category's usual mark.
  int givenCount(String field) => _gradableFor(field)
      .where((draft) => draft.scores[field] == startFor(field, draft.version))
      .length;

  /// Header checkbox, scores: every present / late student gets the usual
  /// mark (full marks), or [value] when picked by holding the checkbox.
  void fillAll(String field, [int? value]) => _updateEvery((draft, _) {
    if (isGradable(draft.status) && appliesTo(field, draft.version)) {
      draft.scores[field] = value ?? startFor(field, draft.version);
    }
  });

  /// The [field] score every present / late student shares, if they do.
  int? sharedScore(String field) {
    final values = _gradableFor(field).map((d) => d.scores[field]).toSet();
    return values.length == 1 ? values.first : null;
  }

  /// Unticking it: the category goes back to what the server holds.
  void unfillAll(String field) => _updateEvery((draft, original) {
    if (isGradable(draft.status)) draft.scores[field] = original.scores[field];
  });

  GradeDraft _originalOf(SheetStudent row) => row.toDraft();

  List<int> get _changedMarks => [
    for (final row in _students)
      if (_drafts[row.studentId]!.status != null &&
          _drafts[row.studentId]!.attendanceDiffers(_originalOf(row)))
        row.studentId,
  ];

  List<int> get _changedGrades => [
    for (final row in _students)
      if (_drafts[row.studentId]!.gradesDiffer(_originalOf(row))) row.studentId,
  ];

  Set<int> get _dirtyIds => {..._changedMarks, ..._changedGrades};

  int get dirtyCount => _dirtyIds.length;
  bool get attendanceDirty => _changedMarks.isNotEmpty;
  bool get attendanceStored => _students.any((row) => row.status != null);

  /// A score or comment changed. Nothing touched means the teacher may skip
  /// grading; attendance is saved on its own.
  bool get scoresTouched => _students.any((row) {
    final draft = _drafts[row.studentId]!;
    final original = _originalOf(row);
    if (draft.comment.trim() != original.comment.trim()) return true;
    if (!isGradable(draft.status)) return false;
    return teacherScoreFields.any(
      (field) => draft.scores[field] != original.scores[field],
    );
  });

  /// What the server would refuse, per student, before anything is sent.
  Map<int, SheetProblem> get problems {
    final found = <int, SheetProblem>{};
    final byId = {for (final row in _students) row.studentId: row};
    for (final id in _dirtyIds) {
      final draft = _drafts[id]!;
      if (draft.status == statusLate) {
        final minutes = draft.minutesLate;
        if (minutes == null || minutes < 1 || minutes > 600) {
          found[id] = SheetProblem.minutesMissing;
          continue;
        }
      }
      final original = byId[id]!.toDraft();
      if (draft.testPoints?.isNaN ?? false) {
        found[id] = SheetProblem.testPoints;
        continue;
      }
      final gradedNow =
          teacherScoreFields.any(
            (field) => draft.scores[field] != original.scores[field],
          ) ||
          draft.testPoints != original.testPoints;
      if (gradedNow && draft.status == null) {
        found[id] = SheetProblem.attendanceFirst;
      } else if (draft.needsComment) {
        found[id] = SheetProblem.commentRequired;
      }
    }
    return found;
  }

  int get lateMissingCount => problems.values
      .where((problem) => problem == SheetProblem.minutesMissing)
      .length;

  String get _label {
    final lesson = _lesson;
    return [
      lesson?.classLabel,
      lesson?.subject,
    ].whereType<String>().join(' · ');
  }

  void _queueMarks() {
    final ids = _changedMarks;
    if (ids.isEmpty) return;
    _outbox.enqueue(
      kind: UploadKind.attendance,
      lessonId: lessonId,
      label: _label,
      body: {
        'marks': [
          for (final id in ids)
            {
              'student_id': id,
              'status': _drafts[id]!.status,
              if (_drafts[id]!.status == statusLate &&
                  _drafts[id]!.minutesLate != null)
                'minutes_late': _drafts[id]!.minutesLate,
            },
        ],
      },
    );
    for (final row in _students) {
      if (ids.contains(row.studentId)) {
        final draft = _drafts[row.studentId]!;
        row.applyMark(draft.status!, draft.minutesLate);
      }
    }
  }

  /// Step 1 on its own, so attendance is kept even if the teacher never
  /// grades. Scores already given stay as drafts for step 2.
  void saveAttendance() {
    _queueMarks();
    _edited = scoresTouched;
    notifyListeners();
  }

  /// The changed score fields and comment of each changed row, as the API
  /// takes them. Absent and excused rows stay at 0; only their comment can
  /// change.
  List<Map<String, dynamic>> _gradeEntries() {
    final grades = <Map<String, dynamic>>[];
    for (final row in _students) {
      final draft = _drafts[row.studentId]!;
      final original = _originalOf(row);
      final entry = <String, dynamic>{};
      if (isGradable(draft.status)) {
        for (final field in teacherScoreFields) {
          if (draft.scores[field] != original.scores[field]) {
            entry[field] = draft.scores[field];
          }
        }
        if (draft.testPoints != original.testPoints) {
          entry['test_points'] = draft.testPoints;
        }
      }
      final comment = draft.comment.trim();
      if (comment != original.comment.trim()) {
        entry['comment'] = comment.isEmpty ? null : comment;
      }
      if (entry.isNotEmpty) grades.add({'student_id': row.studentId, ...entry});
    }
    return grades;
  }

  /// Step 2: changed marks first, then changed scores and comments.
  void save() {
    _queueMarks();

    final savedAt = _clock().toUtc().toIso8601String();
    final grades = _gradeEntries();
    final byId = {for (final row in _students) row.studentId: row};
    for (final entry in grades) {
      final row = byId[entry['student_id']]!;
      for (final field in teacherScoreFields) {
        if (entry.containsKey(field)) row.scores[field] = entry[field] as int?;
      }
      if (entry.containsKey('test_points')) {
        row.testPoints = entry['test_points'] as double?;
      }
      if (entry.containsKey('comment')) {
        row.comment = entry['comment'] as String? ?? '';
      }
      entry['client_saved_at'] = savedAt;
    }

    if (grades.isNotEmpty) {
      _outbox.enqueue(
        kind: UploadKind.grades,
        lessonId: lessonId,
        label: _label,
        body: {'grades': grades},
      );
    }
    _edited = false;
    notifyListeners();
  }

  /// After the grading window: the changed scores go for approval instead of
  /// being saved. Needs a connection. The sheet goes back to the stored
  /// scores, with the requests shown as pending. Returns how many students.
  Future<int> requestChanges({String? reason}) async {
    final grades = _gradeEntries();
    if (grades.isEmpty) return 0;
    _pending = await _repository.requestGradeChanges(
      lessonId,
      grades,
      reason: reason,
    );
    _show(_students);
    _edited = false;
    _notify();
    return grades.length;
  }

  /// Withdraws one of this lesson's pending requests.
  Future<void> withdrawChange(int requestId) async {
    await _repository.withdrawGradeChange(requestId);
    _pending = [
      for (final r in _pending)
        if (r.id != requestId) r,
    ];
    _notify();
  }

  Future<void> _loadPending() async {
    try {
      _pending = await _repository.getPendingChanges(lessonId);
    } catch (_) {
      // Best effort: the sheet works without them.
    }
    _notify();
  }

  /// Behavior marks are events of their own: they leave at once, outside the
  /// sheet's Save, and the grading window doesn't lock them.
  void addBehaviorMark({
    required int studentId,
    required String type,
    required List<String> reasonIds,
    required String comment,
  }) {
    _outbox.enqueue(
      kind: UploadKind.behavior,
      lessonId: lessonId,
      label: _label,
      body: {
        'studentIds': ['$studentId'],
        'type': type,
        'reasonIds': reasonIds,
        'comment': comment,
        'requestId': newRequestId(),
        'lessonInstanceId': lessonId,
      },
    );
  }

  @override
  void dispose() {
    _disposed = true;
    flushHomework();
    _outbox.removeListener(_outboxChanged);
    _uploaded.cancel();
    super.dispose();
  }
}
