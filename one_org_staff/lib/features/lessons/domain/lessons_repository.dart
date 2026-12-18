import '../../grades/domain/gradebook.dart';
import 'lesson_grading.dart';

int? _asInt(dynamic value) {
  if (value is num) return value.toInt();
  if (value is String) return num.tryParse(value)?.toInt();
  return null;
}

double? _asDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

String? _asString(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

DateTime? _asDate(dynamic value) {
  final text = _asString(value);
  if (text == null || text.length < 10) return null;
  return DateTime.tryParse(text.substring(0, 10));
}

/// Minutes since midnight of "08:30:00" or "08:30".
int? minutesOfDay(String? time) {
  if (time == null) return null;
  final match = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(time);
  if (match == null) return null;
  return int.parse(match[1]!) * 60 + int.parse(match[2]!);
}

/// The lesson plan week a lesson's date falls in: "W6 · Adding fractions".
class PlanWeek {
  const PlanWeek({required this.weekNo, this.planId, this.unit, this.topic});

  final int? planId;
  final int weekNo;
  final String? unit;
  final String? topic;

  /// Null without a plan week, or one with no week number.
  static PlanWeek? fromJson(dynamic json) {
    if (json is! Map) return null;
    final weekNo = _asInt(json['week_no']);
    if (weekNo == null) return null;
    return PlanWeek(
      planId: _asInt(json['plan_id']),
      weekNo: weekNo,
      unit: _asString(json['unit']),
      topic: _asString(json['topic']),
    );
  }
}

/// A line of the plan week's objectives, ticked when this lesson covered it.
class LessonObjective {
  const LessonObjective({required this.text, this.checked = false});

  final String text;
  final bool checked;
}

/// An objective of the lesson's plan on this lesson's agenda: planned for
/// the lesson, or [done] once covered. It can come from any plan week.
class AgendaItem {
  const AgendaItem({
    required this.weekId,
    required this.weekNo,
    required this.text,
    this.done = false,
  });

  final int weekId;
  final int weekNo;
  final String text;
  final bool done;

  String get key => '$weekId:$text';

  AgendaItem withDone(bool value) =>
      AgendaItem(weekId: weekId, weekNo: weekNo, text: text, done: value);

  Map<String, dynamic> toJson() => {
    'week_id': weekId,
    'week_no': weekNo,
    'text': text,
    'status': done ? 'done' : 'planned',
  };

  static AgendaItem? fromJson(dynamic json) {
    if (json is! Map) return null;
    final weekId = _asInt(json['week_id']);
    final text = _asString(json['text']);
    if (weekId == null || text == null) return null;
    return AgendaItem(
      weekId: weekId,
      weekNo: _asInt(json['week_no']) ?? 0,
      text: text,
      done: json['status'] == 'done',
    );
  }
}

/// One objective of the lesson's plan, and when the class last covered it
/// in another lesson.
class PlanObjective {
  const PlanObjective({
    required this.weekId,
    required this.weekNo,
    required this.text,
    this.doneOn,
  });

  final int weekId;
  final int weekNo;
  final String text;

  /// YYYY-MM-DD, or null while the class hasn't covered it.
  final String? doneOn;

  String get key => '$weekId:$text';
}

class PlanObjectiveWeek {
  const PlanObjectiveWeek({
    required this.id,
    required this.weekNo,
    this.startDate,
    this.unit,
    this.topic,
    this.items = const [],
  });

  final int id;
  final int weekNo;
  final String? startDate;
  final String? unit;
  final String? topic;
  final List<PlanObjective> items;
}

/// The lesson's whole plan to pick its agenda from, with the class's pace:
/// `behind`, `on_track`, `ahead` or `no_objectives`.
class LessonPlanObjectives {
  const LessonPlanObjectives({
    this.currentWeekId,
    this.pace,
    this.behind = 0,
    this.ahead = 0,
    this.weeks = const [],
  });

  final int? currentWeekId;
  final String? pace;
  final int behind;
  final int ahead;
  final List<PlanObjectiveWeek> weeks;

  /// Every objective, in plan order.
  List<PlanObjective> get all => [for (final w in weeks) ...w.items];

  /// Null without a plan for the lesson.
  static LessonPlanObjectives? fromJson(dynamic json) {
    if (json is! Map || json['plan'] == null) return null;
    final progress = json['progress'];
    return LessonPlanObjectives(
      currentWeekId: _asInt(json['current_week_id']),
      pace: progress is Map ? _asString(progress['status']) : null,
      behind: progress is Map ? _asInt(progress['behind']) ?? 0 : 0,
      ahead: progress is Map ? _asInt(progress['ahead']) ?? 0 : 0,
      weeks: [
        if (json['weeks'] is List)
          for (final w in json['weeks'] as List)
            if (w is Map && _asInt(w['id']) != null)
              PlanObjectiveWeek(
                id: _asInt(w['id'])!,
                weekNo: _asInt(w['week_no']) ?? 0,
                startDate: _asString(w['start_date']),
                unit: _asString(w['unit']),
                topic: _asString(w['topic']),
                items: [
                  if (w['objectives'] is List)
                    for (final o in w['objectives'] as List)
                      if (o is Map && _asString(o['text']) != null)
                        PlanObjective(
                          weekId: _asInt(w['id'])!,
                          weekNo: _asInt(w['week_no']) ?? 0,
                          text: _asString(o['text'])!,
                          doneOn: _asString(o['done_on']),
                        ),
                ],
              ),
      ],
    );
  }
}

/// Step 3 of a lesson: this week's plan homework, none, or custom text; and
/// a note. `choice` is null until the teacher picks.
/// A photo on the homework (`POST /homework/images`).
class HomeworkPhoto {
  const HomeworkPhoto({required this.name, required this.url});

  final String name;
  final String url;

  Map<String, String> toJson() => {'name': name, 'url': url};

  static HomeworkPhoto? fromJson(dynamic json) {
    if (json is! Map) return null;
    final url = _asString(json['url']);
    if (url == null) return null;
    return HomeworkPhoto(name: _asString(json['name']) ?? 'photo', url: url);
  }
}

class HomeworkStep {
  const HomeworkStep({
    this.planItems = const [],
    this.choice,
    this.text,
    this.note,
    this.photos = const [],
    this.photosEdited = false,
  });

  static const choicePlan = 'plan';
  static const choiceCustom = 'custom';
  static const choiceNone = 'none';

  final List<String> planItems;
  final String? choice;
  final String? text;
  final String? note;

  /// Photos on the homework; photos alone are enough for custom homework.
  final List<HomeworkPhoto> photos;

  /// The photos were changed here, so the next save sends them. Left out,
  /// the server keeps the ones it has (added on the web, say).
  final bool photosEdited;

  HomeworkStep copyWith({
    String? choice,
    String? text,
    String? note,
    List<HomeworkPhoto>? photos,
  }) => HomeworkStep(
    planItems: planItems,
    choice: choice ?? this.choice,
    text: choice == choiceNone ? null : text ?? this.text,
    note: note ?? this.note,
    photos: photos ?? this.photos,
    photosEdited: photosEdited || photos != null,
  );

  /// What `PUT /lesson-instances/:id/homework` takes; null when there is
  /// nothing to send yet (no choice, or custom with no text or photos).
  Map<String, dynamic>? get body {
    if (choice == null) return null;
    if (choice == choiceCustom &&
        (text ?? '').trim().isEmpty &&
        photos.isEmpty) {
      return null;
    }
    final trimmedNote = (note ?? '').trim();
    return {
      'choice': choice,
      'text': choice == choiceNone ? null : text,
      'note': trimmedNote.isEmpty ? null : trimmedNote,
      if (photosEdited && choice != choiceNone)
        'attachments': [for (final p in photos) p.toJson()],
    };
  }

  factory HomeworkStep.fromJson(dynamic json) {
    if (json is! Map) return const HomeworkStep();
    final items = json['plan_items'];
    return HomeworkStep(
      planItems: items is List
          ? [for (final item in items) ?_asString(item)]
          : const [],
      choice: _asString(json['choice']),
      text: json['text']?.toString(),
      note: json['note']?.toString(),
      photos: [
        if (json['attachments'] is List)
          for (final a in json['attachments'] as List)
            ?HomeworkPhoto.fromJson(a),
      ],
    );
  }
}

/// One of the teacher's lessons on a day.
class TeacherLesson {
  const TeacherLesson({
    required this.id,
    required this.subject,
    required this.classLabel,
    this.instanceId,
    this.fullClassLabel,
    this.date,
    this.startTime,
    this.endTime,
    this.room,
    this.subgroup,
    this.status,
    this.isSubstitution = false,
    this.attendanceTaken = false,
    this.gradesEntered = 0,
    this.tags = const [],
    this.isLunchDuty = false,
    this.isGraded = true,
    this.substitutionType,
    this.gradedThisWeek,
    this.planWeek,
    this.isTest = false,
    this.testName,
    this.testMaxScore,
    this.gradesDraft = false,
    this.rosterSize,
    this.labWeek,
    this.branchId,
    this.chosenTopic,
    this.homeworkCount = 0,
    this.noHomework = false,
  });

  /// The topic picked for the lesson, or null (lesson records only).
  final String? chosenTopic;

  /// Homework set for the lesson (lesson records only).
  final int homeworkCount;

  /// Marked as no homework (lesson records only).
  final bool noHomework;

  /// The timetable entry id.
  final int? id;

  /// Null when the date has no lesson record: a holiday, before the published
  /// timetable starts, or not generated yet. Such a lesson can't be scored.
  final int? instanceId;
  final String subject;

  /// Short form, e.g. "9C".
  final String classLabel;

  /// Long form, e.g. "9-C".
  final String? fullClassLabel;
  final DateTime? date;
  final String? startTime;
  final String? endTime;
  final String? room;
  final String? subgroup;
  final String? status;
  final bool isSubstitution;
  final bool attendanceTaken;
  final int gradesEntered;

  /// The timetable entry's tags, e.g. `lab` or `after` ("+ after the lesson").
  final List<String> tags;

  /// A lunch duty slot: shown on the schedule, nothing to mark or grade.
  final bool isLunchDuty;

  /// False for a subject that takes attendance but no scores.
  final bool isGraded;

  /// Set on your own lesson that someone covers, merges or cancels.
  final String? substitutionType;

  /// How many of this class's lessons in the subject were graded this week.
  final int? gradedThisWeek;

  /// This week of the teacher's lesson plan for the class, if they have one.
  final PlanWeek? planWeek;

  /// A test day: one score per student, entered on the Tests page.
  final bool isTest;
  final String? testName;
  final int? testMaxScore;

  /// Most homework still unset: the grades stay out of reports for now.
  final bool gradesDraft;

  /// Students in the lesson (the Tests page's "12/25 scored").
  final int? rosterSize;

  /// 'A' or 'B' when the lab tags apply only in that week.
  final String? labWeek;

  /// The branch the class belongs to; the day spans every branch.
  final int? branchId;

  bool get isCancelled => status == 'cancelled';

  /// The web's `showsWeeklyCount`: "Graded N times this week" shows on a
  /// gradable lesson that is yours to teach today.
  bool get showsWeeklyCount =>
      instanceId != null &&
      isGraded &&
      !isLunchDuty &&
      !isCancelled &&
      (substitutionType == null || isSubstitution) &&
      gradedThisWeek != null;

  factory TeacherLesson.fromJson(Map<String, dynamic> json) {
    final grade = _asString(json['grade']);
    final letter = _asString(json['class']);
    final pair = _asString(json['class_pair']);
    return TeacherLesson(
      id: _asInt(json['id']),
      instanceId: _asInt(json['lesson_instance_id']),
      subject: _asString(json['subject']) ?? '',
      classLabel:
          _asString(json['class_pair_compact']) ??
          (grade != null && letter != null ? '$grade$letter' : pair ?? ''),
      fullClassLabel: pair,
      date: _asDate(json['date']),
      startTime: _asString(json['start_time']),
      endTime: _asString(json['end_time']),
      room: _asString(json['room']),
      subgroup: _asString(json['subgroup']),
      status: _asString(json['status']),
      isSubstitution: json['is_substitution'] == true,
      attendanceTaken: json['attendance_taken'] == true,
      gradesEntered: _asInt(json['grades_entered']) ?? 0,
      tags: json['tags'] is List
          ? [
              for (final tag in json['tags'] as List)
                if (_asString(tag) != null) _asString(tag)!,
            ]
          : const [],
      isLunchDuty: json['is_lunch_duty'] == true,
      isGraded: json['is_graded'] != false,
      substitutionType: _asString(json['substitution_type']),
      gradedThisWeek: _asInt(json['graded_lessons_this_week']),
      planWeek: PlanWeek.fromJson(json['plan_week']),
      isTest: json['is_test'] == true,
      testName: _asString(json['test_name']),
      testMaxScore: _asInt(json['test_max_score']),
      gradesDraft: json['grades_draft'] == true,
      rosterSize: _asInt(json['roster_size']),
      labWeek: _asString(json['lab_week']),
      branchId: _asInt(json['branch_id']),
      chosenTopic: _asString(json['chosen_topic']),
      homeworkCount: _asInt(json['homework_count']) ?? 0,
      noHomework: json['no_homework'] == true,
    );
  }
}

/// A weekly staff meeting. It has no class, attendance or grading.
class TeacherMeeting {
  const TeacherMeeting({
    required this.title,
    this.startTime,
    this.endTime,
    this.room,
  });

  final String title;
  final String? startTime;
  final String? endTime;
  final String? room;

  factory TeacherMeeting.fromJson(Map<String, dynamic> json) => TeacherMeeting(
    title: _asString(json['title']) ?? '',
    startTime: _asString(json['start_time']),
    endTime: _asString(json['end_time']),
    room: _asString(json['room']),
  );
}

/// A department task given to you (docs/staff/department-tasks.md), as the
/// day schedule and `/department-tasks/my` list it.
class ScheduleTask {
  const ScheduleTask({
    required this.id,
    required this.title,
    this.description,
    this.dueDate,
    this.dueTime,
    this.priority = 'normal',
    this.cancelled = false,
    this.myStatus = 'todo',
    this.department,
    this.createdByName,
    this.returnNote,
    this.points,
    this.comment,
  });

  final int id;
  final String title;
  final String? description;

  /// Your report on it: why you rejected it, while `rejected`.
  final String? comment;

  /// YYYY-MM-DD.
  final String? dueDate;

  /// HH:MM, or null when it's due any time that day.
  final String? dueTime;
  final String priority;
  final bool cancelled;

  /// Your own copy: `todo`, `pending` (you finished it; waiting for whoever
  /// gave it to confirm), `done` (confirmed) or `rejected` (you turned it
  /// down with a report).
  final String myStatus;
  final String? department;
  final String? createdByName;

  /// Why it was sent back, while it's `todo` again.
  final String? returnNote;

  /// Points given on confirming.
  final int? points;

  bool get high => priority == 'high';
  bool get done => myStatus == 'done';
  bool get waiting => myStatus == 'pending';
  bool get rejected => myStatus == 'rejected';

  ScheduleTask withStatus(String value, {String? comment}) => ScheduleTask(
    id: id,
    title: title,
    description: description,
    dueDate: dueDate,
    dueTime: dueTime,
    priority: priority,
    cancelled: cancelled,
    myStatus: value,
    department: department,
    createdByName: createdByName,
    returnNote: value == 'todo' ? returnNote : null,
    points: points,
    comment: comment ?? this.comment,
  );

  static ScheduleTask? fromJson(Map<String, dynamic> json) {
    final id = _asInt(json['id']);
    if (id == null) return null;
    final time = _asString(json['due_time']);
    return ScheduleTask(
      id: id,
      title: _asString(json['title']) ?? '',
      description: _asString(json['description']),
      dueDate: _asString(json['due_date'])?.substring(0, 10),
      dueTime: time != null && time.length >= 5 ? time.substring(0, 5) : time,
      priority: _asString(json['priority']) ?? 'normal',
      cancelled: json['status'] == 'cancelled',
      myStatus: switch (json['my_status']) {
        'done' => 'done',
        'pending' => 'pending',
        'rejected' => 'rejected',
        _ => 'todo',
      },
      department: _asString(json['department']),
      createdByName: _asString(json['created_by_name']),
      returnNote: _asString(json['return_note']),
      points: _asInt(json['points']),
      comment: _asString(json['comment']),
    );
  }
}

class LessonDay {
  const LessonDay({
    required this.lessons,
    this.meetings = const [],
    this.tasks = const [],
  });

  final List<TeacherLesson> lessons;
  final List<TeacherMeeting> meetings;

  /// Department tasks due this day.
  final List<ScheduleTask> tasks;
}

class OfflinePackInfo {
  const OfflinePackInfo({
    required this.preparedAt,
    required this.from,
    required this.through,
    required this.lessonCount,
  });

  final DateTime preparedAt;
  final DateTime from;
  final DateTime through;
  final int lessonCount;

  Map<String, dynamic> toJson() => {
    'preparedAt': preparedAt.toIso8601String(),
    'from': _dayKey(from),
    'through': _dayKey(through),
    'lessonCount': lessonCount,
  };

  factory OfflinePackInfo.fromJson(Map<String, dynamic> json) =>
      OfflinePackInfo(
        preparedAt: DateTime.parse(json['preparedAt'] as String),
        from: DateTime.parse(json['from'] as String),
        through: DateTime.parse(json['through'] as String),
        lessonCount: _asInt(json['lessonCount']) ?? 0,
      );

  static String _dayKey(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';
}

abstract interface class OfflineLessonsPreparer {
  Future<OfflinePackInfo?> prepareOffline({
    int? academicYearId,
    bool force = false,
  });
  Future<OfflinePackInfo?> readOfflinePack();
}

/// A lesson the teacher graded recently, with its class average.
class RecentGrade {
  const RecentGrade({
    required this.lessonId,
    required this.classLabel,
    required this.subject,
    required this.average,
    this.groupId,
    this.subjectId,
    this.gradesDraft = false,
  });

  final int lessonId;
  final String classLabel;
  final String subject;
  final double average;
  final int? groupId;
  final int? subjectId;

  /// Homework still unset for most: opens its sheet to finish it.
  final bool gradesDraft;

  factory RecentGrade.fromJson(Map<String, dynamic> json) => RecentGrade(
    lessonId: _asInt(json['lesson_id']) ?? 0,
    classLabel: _asString(json['class']) ?? '',
    subject: _asString(json['subject']) ?? '',
    average: _asDouble(json['average']) ?? 0,
    groupId: _asInt(json['group_id']),
    subjectId: _asInt(json['subject_id']),
    gradesDraft: json['grades_draft'] == true,
  );
}

/// One period of the school day, in minutes since midnight.
class BellPeriod {
  const BellPeriod({
    required this.number,
    required this.start,
    required this.end,
  });

  final int number;
  final int start;
  final int end;
}

/// One student's row on a lesson's sheet.
class SheetStudent {
  SheetStudent({
    required this.studentId,
    required this.fullName,
    this.status,
    this.minutesLate,
    Map<String, int?>? scores,
    this.comment = '',
    this.importedScore,
    this.makeupScore,
    this.version = gradingVersion,
    this.pictureUrl,
    this.testPoints,
  }) : scores = scores ?? {};

  /// Test day: the points out of the lesson's max.
  double? testPoints;

  /// The student's photo. The sheet doesn't carry it; it comes from the
  /// class's `/students` list.
  String? pictureUrl;

  /// 1 for rows graded before grading v2 (see lesson_grading.dart).
  final int version;

  final int studentId;
  final String fullName;
  String? status;
  int? minutesLate;
  final Map<String, int?> scores;
  String comment;
  final double? importedScore;
  final double? makeupScore;

  factory SheetStudent.fromJson(Map<String, dynamic> json) => SheetStudent(
    studentId: _asInt(json['student_id'])!,
    fullName: _asString(json['full_name']) ?? '',
    status: _asString(json['status']),
    minutesLate: _asInt(json['minutes_late']),
    scores: {
      for (final field in teacherScoreFields) field: _asInt(json[field]),
    },
    comment: _asString(json['comment']) ?? '',
    importedScore: _asDouble(json['imported_score']),
    makeupScore: _asDouble(json['makeup_score']),
    version: _asInt(json['grading_version']) ?? gradingVersion,
    testPoints: _asDouble(json['test_points']),
  );

  GradeDraft toDraft() => GradeDraft(
    status: status,
    minutesLate: minutesLate,
    scores: {...scores},
    comment: comment,
    importedScore: importedScore,
    version: version,
    testPoints: testPoints,
  );

  /// Records a mark the server accepted. Absence fixes every category at 0.
  void applyMark(String nextStatus, int? minutes) {
    status = nextStatus;
    minutesLate = nextStatus == statusLate ? minutes : null;
    if (!isGradable(nextStatus)) {
      for (final field in fieldsFor(version)) {
        scores[field] = 0;
      }
    }
  }
}

class LessonDetail {
  const LessonDetail({
    required this.id,
    this.subject,
    this.subjectId,
    this.subjectOptions = const [],
    this.classLabel,
    this.date,
    this.startTime,
    this.endTime,
    this.room,
    this.status,
    this.cancelReason,
    this.groupIds = const [],
    this.planWeek,
    this.isGraded = true,
    this.isTest = false,
    this.testMaxScore = 100,
    this.testName,
    this.gradesDraft = false,
    this.objectives = const [],
    this.agenda = const [],
    this.homeworkStep = const HomeworkStep(),
    this.topic,
  });

  final int id;
  final String? subject;
  final int? subjectId;

  /// The topic picked for this lesson (PUT /lesson-instances/:id/topic), or
  /// null while the plan week's topic is only a suggestion.
  final String? topic;

  /// Subjects this lesson can be taught as (Economics ↔ Business). With more
  /// than one, the teacher picks which one this lesson is.
  final List<({int id, String name})> subjectOptions;
  final String? classLabel;
  final DateTime? date;
  final String? startTime;
  final String? endTime;
  final String? room;
  final String? status;
  final String? cancelReason;
  final List<int> groupIds;
  final PlanWeek? planWeek;

  /// False for a subject that takes attendance but no scores.
  final bool isGraded;
  final bool isTest;
  final int testMaxScore;
  final String? testName;
  final bool gradesDraft;
  final List<LessonObjective> objectives;

  /// Objectives from any week of the plan, planned for or done in this lesson.
  final List<AgendaItem> agenda;
  final HomeworkStep homeworkStep;

  bool get isCancelled => status == 'cancelled';

  factory LessonDetail.fromJson(Map<String, dynamic> json) {
    final many = json['group_ids'];
    final single = _asInt(json['group_id']);
    return LessonDetail(
      id: _asInt(json['id'])!,
      subject: _asString(json['subject']),
      subjectId: _asInt(json['subject_id']),
      subjectOptions: [
        if (json['subject_options'] is List)
          for (final o in json['subject_options'] as List)
            if (o is Map && _asInt(o['id']) != null)
              (id: _asInt(o['id'])!, name: _asString(o['name']) ?? ''),
      ],
      classLabel: _asString(json['class_pair']),
      date: _asDate(json['date']),
      startTime: _asString(json['start_time']),
      endTime: _asString(json['end_time']),
      room: _asString(json['room']),
      status: _asString(json['status']),
      cancelReason: _asString(json['cancel_reason']),
      planWeek: PlanWeek.fromJson(json['plan_week']),
      isGraded: json['is_graded'] != false,
      isTest: json['is_test'] == true,
      testMaxScore: _asInt(json['test_max_score']) ?? 100,
      testName: _asString(json['test_name']),
      gradesDraft: json['grades_draft'] == true,
      objectives: [
        if (json['objectives'] is List)
          for (final o in json['objectives'] as List)
            if (o is Map && _asString(o['text']) != null)
              LessonObjective(
                text: _asString(o['text'])!,
                checked: o['checked'] == true,
              ),
      ],
      agenda: [
        if (json['agenda'] is List)
          for (final o in json['agenda'] as List) ?AgendaItem.fromJson(o),
      ],
      homeworkStep: HomeworkStep.fromJson(json['homework_step']),
      topic: json['topic'] is Map
          ? _asString((json['topic'] as Map)['topic'])
          : null,
      groupIds: many is List && many.isNotEmpty
          ? many.map(_asInt).whereType<int>().toList()
          : [?single],
    );
  }
}

class GradingSheet {
  const GradingSheet({required this.lesson, required this.students});

  final LessonDetail lesson;
  final List<SheetStudent> students;
}

enum UploadKind { attendance, grades, behavior, homework, objectives }

/// The server answered and refused: retrying the same thing can't help.
class UploadRefused implements Exception {
  const UploadRefused(this.message);

  final String message;
}

/// Switching test day would clear scores: "3 student(s) already have …".
class TestDayConflict implements Exception {
  const TestDayConflict(this.message);

  final String message;
}

/// No answer, a busy server, or an expired session: worth trying again.
class UploadRetryLater implements Exception {
  const UploadRetryLater(this.message);

  final String message;
}

class BehaviorReason {
  const BehaviorReason({required this.id, required this.label});

  final String id;
  final String label;

  factory BehaviorReason.fromJson(Map<String, dynamic> json) => BehaviorReason(
    id: json['id'].toString(),
    label: _asString(json['label']) ?? '',
  );
}

class BehaviorReasons {
  const BehaviorReasons({this.positive = const [], this.negative = const []});

  final List<BehaviorReason> positive;
  final List<BehaviorReason> negative;

  bool get isEmpty => positive.isEmpty && negative.isEmpty;

  List<BehaviorReason> of(String type) =>
      type == behaviorPositive ? positive : negative;
}

const behaviorPositive = 'positive';
const behaviorNegative = 'negative';

class BehaviorMark {
  const BehaviorMark({
    required this.id,
    required this.studentId,
    required this.type,
    this.reasonLabel,
    this.comment,
  });

  final String id;
  final String studentId;
  final String type;
  final String? reasonLabel;
  final String? comment;

  factory BehaviorMark.fromJson(Map<String, dynamic> json) => BehaviorMark(
    id: json['id'].toString(),
    studentId: json['studentId'].toString(),
    type: json['type'].toString(),
    reasonLabel: _asString(json['reasonLabel']),
    comment: _asString(json['comment']),
  );
}

/// A mark in the school's history, with who gave it and when.
class BehaviorHistoryEntry {
  const BehaviorHistoryEntry({
    required this.id,
    required this.studentName,
    required this.className,
    required this.type,
    this.reasonLabel,
    this.comment,
    this.authorName,
    this.createdAt,
    this.authorUserId,
  });

  final String id;
  final String studentName;

  /// The staff member who made it (null for imported marks).
  final int? authorUserId;
  final String className;
  final String type;
  final String? reasonLabel;
  final String? comment;
  final String? authorName;
  final DateTime? createdAt;

  factory BehaviorHistoryEntry.fromJson(Map<String, dynamic> json) =>
      BehaviorHistoryEntry(
        id: json['id'].toString(),
        studentName: _asString(json['studentName']) ?? '',
        className: _asString(json['className']) ?? '',
        type: json['type'].toString(),
        reasonLabel: _asString(json['reasonLabel']),
        comment: _asString(json['comment']),
        authorName: _asString(json['authorName']),
        authorUserId: _asInt(json['authorUserId']),
        createdAt: DateTime.tryParse(
          json['createdAt']?.toString() ?? '',
        )?.toLocal(),
      );
}

class BehaviorStudent {
  const BehaviorStudent({
    required this.id,
    required this.fullName,
    required this.className,
  });

  final String id;
  final String fullName;
  final String className;

  factory BehaviorStudent.fromJson(Map<String, dynamic> json) =>
      BehaviorStudent(
        id: json['id'].toString(),
        fullName: _asString(json['fullName']) ?? '',
        className: _asString(json['className']) ?? '',
      );
}

/// Every student who can be marked, and the caller's own classes.
class BehaviorRoster {
  const BehaviorRoster({
    this.students = const [],
    this.myClasses = const [],
    this.homeroomClass,
  });

  final List<BehaviorStudent> students;

  /// Homeroom first, then the classes they teach.
  final List<String> myClasses;
  final String? homeroomClass;
}

/// One bar of the statistics: a class or a week.
class BehaviorStatRow {
  const BehaviorStatRow({
    required this.label,
    required this.positive,
    required this.negative,
    required this.total,
  });

  final String label;
  final int positive;
  final int negative;
  final int total;
}

class BehaviorReasonCount {
  const BehaviorReasonCount({
    required this.id,
    required this.type,
    required this.total,
  });

  final String id;
  final String type;
  final int total;
}

class BehaviorStatistics {
  const BehaviorStatistics({
    this.total = 0,
    this.positive = 0,
    this.negative = 0,
    this.byClass = const [],
    this.byWeek = const [],
    this.byReason = const [],
  });

  final int total;
  final int positive;
  final int negative;
  final List<BehaviorStatRow> byClass;
  final List<BehaviorStatRow> byWeek;
  final List<BehaviorReasonCount> byReason;

  factory BehaviorStatistics.fromJson(Map<String, dynamic> json) {
    List<Map> rows(String key) =>
        json[key] is List ? (json[key] as List).whereType<Map>().toList() : [];
    BehaviorStatRow row(Map item, String labelKey) => BehaviorStatRow(
      label: item[labelKey]?.toString() ?? '',
      positive: _asInt(item['positive']) ?? 0,
      negative: _asInt(item['negative']) ?? 0,
      total: _asInt(item['total']) ?? 0,
    );
    final summary = json['summary'] is Map ? json['summary'] as Map : const {};
    return BehaviorStatistics(
      total: _asInt(summary['total']) ?? 0,
      positive: _asInt(summary['positive']) ?? 0,
      negative: _asInt(summary['negative']) ?? 0,
      byClass: [for (final r in rows('byClass')) row(r, 'className')],
      byWeek: [for (final r in rows('byWeek')) row(r, 'week')],
      byReason: [
        for (final r in rows('byReason'))
          BehaviorReasonCount(
            id: r['id'].toString(),
            type: r['type'].toString(),
            total: _asInt(r['total']) ?? 0,
          ),
      ],
    );
  }
}

abstract class LessonsRepository {
  /// The teacher's day, across every branch they work at.
  Future<LessonDay> getDay(DateTime date);

  /// The school day's periods. Empty when the bell schedule can't be read.
  /// With no [academicYearId], the last schedule kept on the phone.
  Future<List<BellPeriod>> getPeriods({
    int? academicYearId,
    required DateTime date,
  });

  Future<GradingSheet> getSheet(int lessonId);

  /// The teacher's latest graded lessons, newest first.
  Future<List<RecentGrade>> getRecentGrades({int limit = 3});

  /// Sends one save kept on the phone. Throws [UploadRefused] when the server
  /// says no; anything else means it can be tried again.
  Future<void> upload(UploadKind kind, int lessonId, Map<String, dynamic> body);

  /// The classes and subjects the teacher has a gradebook for. With no
  /// [academicYearId], the latest year or what's kept on the phone.
  Future<List<GradebookPair>> getMyGradebooks({int? academicYearId});

  Future<Gradebook> getGradebook(int groupId, int subjectId);

  Future<BehaviorReasons> getBehaviorReasons();

  Future<BehaviorRoster> getBehaviorRoster();

  Future<List<BehaviorHistoryEntry>> getBehaviorHistory();

  /// [from] and [to] are YYYY-MM-DD; null leaves that side open.
  Future<BehaviorStatistics> getBehaviorStatistics({String? from, String? to});

  Future<List<BehaviorMark>> getBehaviorMarks(int lessonId);

  /// The lesson's whole plan to pick its agenda from; null without a plan.
  Future<LessonPlanObjectives?> getPlanObjectives(int lessonId);

  /// Your department tasks due from [from] on that you haven't done yet.
  Future<List<ScheduleTask>> getUpcomingTasks(DateTime from);

  /// [done]: sends your copy to whoever gave the task to confirm (it goes
  /// `pending`); otherwise takes a waiting copy back to to-do. Online only.
  Future<void> setTaskDone(int taskId, bool done);

  /// Turns your copy down; [reason] goes to whoever gave it.
  Future<void> rejectTask(int taskId, String reason);

  /// Forgets what's kept for offline use. Sign-out calls this.
  Future<void> clearOffline();

  /// The teacher's lesson records from [from] to [to] (the Tests page).
  Future<List<TeacherLesson>> getLessonRecords({
    required DateTime from,
    required DateTime to,
    required int teacherId,
  });

  /// Test day on / off, a new max or name (`PUT /lesson-instances/:id/test`).
  /// Needs a connection. Throws [TestDayConflict] when scores of the other
  /// kind exist and `discard_scores` wasn't sent.
  Future<void> setTestDay(int lessonId, Map<String, dynamic> body);

  /// Which subject this lesson is, of its `subject_options`. Needs a
  /// connection; throws [UploadRefused] with the server's reason.
  Future<void> setLessonSubject(int lessonId, int subjectId);

  /// Uploads one homework photo; attach the result with the homework step.
  Future<HomeworkPhoto> uploadHomeworkPhoto(List<int> bytes, String filename);

  /// Picks the lesson's topic; null clears it.
  Future<void> setLessonTopic(int lessonId, String? topic);

  /// This lesson's grade change requests waiting for approval.
  Future<List<GradeChangeRequest>> getPendingChanges(int lessonId);

  /// After the grading window: sends changed scores for approval instead of
  /// saving them. Needs a connection; returns the lesson's pending requests.
  /// Throws [UploadRefused] with the server's reason.
  Future<List<GradeChangeRequest>> requestGradeChanges(
    int lessonId,
    List<Map<String, dynamic>> grades, {
    String? reason,
  });

  /// Withdraws one pending request.
  Future<void> withdrawGradeChange(int requestId);
}

/// One student's score changes on a closed lesson, waiting for a superadmin
/// (or the subject's HOD) to approve them.
class GradeChangeRequest {
  const GradeChangeRequest({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.changes,
  });

  factory GradeChangeRequest.fromJson(Map<String, dynamic> json) {
    final raw = json['changes'];
    return GradeChangeRequest(
      id: (json['id'] as num).toInt(),
      studentId: (json['student_id'] as num).toInt(),
      studentName: json['student_name'] as String? ?? '',
      changes: {
        if (raw is Map)
          for (final entry in raw.entries)
            if (entry.value is Map)
              '${entry.key}': (
                from: (entry.value as Map)['from'],
                to: (entry.value as Map)['to'],
              ),
      },
    );
  }

  final int id;
  final int studentId;
  final String studentName;

  /// Field (a score category, `test_points` or `comment`) → old and new value.
  final Map<String, ({Object? from, Object? to})> changes;
}

/// The lesson running at [now] among [lessons], if any; cancelled ones and
/// lunch duty don't count. Times are "HH:mm…".
TeacherLesson? currentLesson(List<TeacherLesson> lessons, DateTime now) {
  int? minutes(String? time) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(time ?? '');
    return match == null
        ? null
        : int.parse(match[1]!) * 60 + int.parse(match[2]!);
  }

  final current = now.hour * 60 + now.minute;
  for (final lesson in lessons) {
    if (lesson.isCancelled || lesson.isLunchDuty) continue;
    final start = minutes(lesson.startTime), end = minutes(lesson.endTime);
    if (start != null && end != null && start <= current && current < end) {
      return lesson;
    }
  }
  return null;
}
