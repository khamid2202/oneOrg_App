import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:one_org_staff/features/MyLessons/http_lesson_points_repository.dart';
import 'package:one_org_staff/features/auth/application/auth_controller.dart';
import 'package:one_org_staff/features/exams/data/http_exams_repository.dart';
import 'package:one_org_staff/features/lessons/application/lessons_outbox.dart';
import 'package:one_org_staff/features/lessons/domain/lessons_repository.dart';
import 'package:one_org_staff/features/timetable/http_time_table_repository.dart';

import '../widget_test.dart' show FakeAuthRepository, InMemoryTokenStorage;
import 'fake_lessons_repository.dart';

const _rows = <String, Object>{
  '/academic-years': [
    {'id': 1, 'name': '2026-2027', 'is_active': true},
  ],
  '/groups': [
    {
      'id': 5,
      'grade': 5,
      'class': 'B',
      'class_name': 'B',
      'academic_year_id': 1,
      'teacher_name': 'OneOrg Staff User',
      'teacher_id': 11,
      'teachers': [
        {'id': 11, 'full_name': 'OneOrg Staff User'},
      ],
    },
  ],
  '/students': [
    {
      'id': 101,
      'student_id': 101,
      'person_id': 201,
      'full_name': 'Aziza Karimova',
      'status': 'present',
      'person': {'id': 201, 'full_name': 'Aziza Karimova'},
    },
  ],
  '/exam-periods': [
    {'id': 3, 'name': 'Midterm 2026', 'date': '2026-12-20', 'is_active': true},
  ],
  '/exams': [
    {
      'id': 12,
      'exam_period_id': 3,
      'subject_id': 7,
      'max_score': 100,
      'group_ids': [5],
      'created_by': 11,
    },
  ],
  '/timetable': [
    {
      'id': 1,
      'subject': 'Mathematics',
      'subject_id': 7,
      'group_id': 5,
      'group': '5B',
      'teacher_id': 11,
      'day': 'Monday',
    },
  ],
  '/subjects': [
    {'id': 7, 'name': 'Mathematics'},
  ],
};

/// The signed-in app with one class, one student, one exam and one lesson.
AuthController backFixtureController() {
  final client = MockClient(
    (r) async => http.Response(
      jsonEncode({
        'ok': true,
        'result': _rows[r.url.path.replaceFirst(RegExp(r'/$'), '')] ?? const [],
      }),
      200,
      headers: const {'content-type': 'application/json; charset=utf-8'},
    ),
  );
  const base = 'https://api.test';
  final lessons = FakeLessonsRepository(
    day: const LessonDay(
      lessons: [
        TeacherLesson(
          id: 1,
          instanceId: 7,
          subject: 'Math',
          classLabel: '7-B',
          startTime: '08:30:00',
          endTime: '09:15:00',
        ),
      ],
    ),
    periods: const [BellPeriod(number: 1, start: 510, end: 555)],
    sheet: GradingSheet(
      lesson: LessonDetail(
        id: 7,
        subject: 'Math',
        classLabel: '7-B',
        date: DateTime.now(),
        startTime: '08:30:00',
        endTime: '09:15:00',
      ),
      students: const [],
    ),
  );
  return AuthController(
    authRepository: FakeAuthRepository(validTokens: const {'saved-token'}),
    tokenStorage: InMemoryTokenStorage(initialToken: 'saved-token'),
    pointsRepository: HttpLessonPointsRepository(client: client, baseUrl: base),
    examsRepository: HttpExamsRepository(client: client, baseUrl: base),
    timetableRepository: HttpTimetableRepository(client: client, baseUrl: base),
    lessons: lessons,
    outbox: LessonsOutbox(upload: lessons.upload),
  );
}
