import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:one_org_staff/app/theme.dart';
import 'package:one_org_staff/features/auth/domain/auth_repository.dart';
import 'package:one_org_staff/features/departments/department_labs.dart';
import 'package:one_org_staff/features/departments/department_meetings.dart';
import 'package:one_org_staff/features/departments/my_department_page.dart';
import 'package:one_org_staff/l10n/generated/app_localizations.dart';
import 'package:one_org_staff/shared/api_client.dart';
import 'package:one_org_staff/shared/staff_context.dart';

const _slots = [
  {'id': 1, 'name': '1', 'start_time': '08:30:00', 'end_time': '09:15:00'},
  {'id': 2, 'name': '2', 'start_time': '09:25:00', 'end_time': '10:10:00'},
];

Map<String, dynamic> _entry(
  int id, {
  required String group,
  int teacherId = 7,
  String teacher = 'Aziza Karimova',
  int day = 1,
  int timeId = 1,
  List<String> tags = const ['lab'],
  String? week,
}) => {
  'id': id,
  'teacher_id': teacherId,
  'teacher': teacher,
  'subject_id': 3,
  'subject': 'Chemistry',
  'day': day,
  'time_id': timeId,
  'tags': tags,
  'lab_week': week,
  'group': group,
};

http.Response _ok(Object result, [Map<String, dynamic> extra = const {}]) =>
    http.Response(jsonEncode({'ok': true, 'result': result, ...extra}), 200);

StaffContext _ctx(List<http.Request> sent) {
  final client = MockClient((request) async {
    sent.add(request);
    final path = request.url.path;
    if (path == '/departments/my') {
      return _ok([
        {'id': 5, 'name': 'Science', 'role': 'head', 'is_active': true},
      ]);
    }
    if (path == '/departments/5/statistics') {
      return _ok({
        'summary': {'subject_count': 2, 'member_count': 1},
        'teachers': [
          {'user_id': 7, 'full_name': 'Aziza Karimova', 'role': 'member'},
        ],
      });
    }
    if (path == '/departments/5/meetings') {
      if (request.method == 'POST') {
        return _ok(
          {'id': 9},
          {
            'clashes': [{}, {}],
          },
        );
      }
      return _ok({
        'academic_year_id': 2,
        'can_edit': true,
        'slots': _slots,
        'meetings': [
          {
            'id': 1,
            'title': 'Weekly sync',
            'day': 2,
            'time_id': 2,
            'length': 1,
            'start_time': '09:25:00',
            'end_time': '10:10:00',
            'teachers': [
              {'full_name': 'Aziza Karimova'},
              {'full_name': 'Bobur Aliyev'},
            ],
          },
        ],
      });
    }
    if (path == '/departments/5/labs') {
      if (request.method == 'PATCH') return _ok({});
      return _ok({
        'can_edit': true,
        'current_week': 'A',
        'slots': _slots,
        'entries': [
          _entry(11, group: '7A'),
          _entry(12, group: '7B'),
          _entry(13, group: '8A', timeId: 2, week: 'A'),
          _entry(14, group: '9A', day: 3, tags: const []),
        ],
      });
    }
    if (path == '/departments/5/members/7/objectives') {
      return _ok({
        'weeks': [
          {
            'id': 101,
            'subject': 'Chemistry',
            'grades': [7],
            'start_date': '2026-11-09',
            'end_date': '2026-11-13',
            'topic': 'Acids',
            'objectives': [
              {'text': 'Name three acids', 'checked': true, 'lessons': 2},
              {'text': 'Test with litmus', 'checked': false, 'lessons': 0},
            ],
          },
        ],
      });
    }
    return _ok({});
  });
  return StaffContext(
    api: ApiClient(
      client: client,
      baseUrl: 'https://api.test',
      readToken: () async => 'token',
    ),
    profile: AppUserProfile(
      id: 1,
      fullName: 'A B',
      subtitle: '',
      email: '',
      phone: '',
      department: '',
      joinedDate: '',
      roles: const [],
      permissions: const [],
    ),
    loadAcademicYears: () async => const [],
  );
}

Widget _app(Widget child) => MaterialApp(
  theme: buildAppTheme(
    accent: kDefaultAccent,
    brightness: Brightness.light,
    darkVariant: kDefaultDarkVariant,
  ),
  locale: const Locale('en'),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

void main() {
  test('science-sounding departments get the Labs view', () {
    expect(departmentHasLabs('Science'), isTrue);
    expect(departmentHasLabs('Biology & Chemistry'), isTrue);
    expect(departmentHasLabs('Mathematics'), isFalse);
  });

  test('timetable entries group into taught lessons', () {
    final lessons = LabLesson.group([
      _entry(1, group: '7A'),
      _entry(2, group: '7B'),
      _entry(3, group: '7C', tags: const []),
      _entry(4, group: '8A', week: 'B'),
    ]);
    expect(lessons, hasLength(3));
    expect(lessons.first.classes, '7A+7B');
    expect(lessons.first.mode, 'lab');
    expect(lessons[1].mode, isNull);
    expect(lessons[2].inWeek('A'), isFalse);
    expect(lessons[2].inWeek('B'), isTrue);
  });

  testWidgets('My Department shows the Meetings and Labs tiles', (
    tester,
  ) async {
    final sent = <http.Request>[];
    await tester.pumpWidget(_app(MyDepartmentPage(ctx: _ctx(sent))));
    await tester.pumpAndSettle();
    expect(find.text('Meetings'), findsOneWidget);
    expect(find.text('Labs'), findsOneWidget);
  });

  testWidgets('a teacher card opens their objective ticks', (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final sent = <http.Request>[];
    await tester.pumpWidget(_app(MyDepartmentPage(ctx: _ctx(sent))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aziza Karimova'));
    await tester.pumpAndSettle();
    expect(
      find.text('Lesson objectives · 1 week · 1/2 covered'),
      findsOneWidget,
    );
    expect(find.text('Name three acids'), findsOneWidget);
    expect(find.text('×2'), findsOneWidget);
    expect(find.byIcon(Icons.check_box_rounded), findsOneWidget);
    expect(find.byIcon(Icons.check_box_outline_blank_rounded), findsOneWidget);
  });

  testWidgets('heads list and add department meetings', (tester) async {
    final sent = <http.Request>[];
    await tester.pumpWidget(
      _app(DepartmentMeetingsPage(ctx: _ctx(sent), departmentId: 5)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Weekly sync'), findsOneWidget);
    expect(find.text('09:25–10:10'), findsOneWidget);
    expect(find.text('Tue'), findsOneWidget);
    expect(find.text('2'), findsOneWidget); // two teachers

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  Planning  ');
    await tester.tap(find.text('Thu'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final post = sent.singleWhere((r) => r.method == 'POST');
    expect(jsonDecode(post.body), {
      'title': 'Planning',
      'day': 4,
      'time_id': 1,
      'length': 1,
    });
    expect(find.text('Saved · 2 lessons clash'), findsOneWidget);
  });

  testWidgets('the lab week filters by week and saves a lesson\'s mode', (
    tester,
  ) async {
    final sent = <http.Request>[];
    await tester.pumpWidget(
      _app(DepartmentLabsPage(ctx: _ctx(sent), departmentId: 5)),
    );
    await tester.pumpAndSettle();
    expect(find.text('7A+7B'), findsOneWidget);
    expect(find.text('8A'), findsOneWidget); // Week A only, this is Week A
    expect(find.text('9A'), findsNothing); // no lab

    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    expect(find.text('8A'), findsNothing);

    await tester.tap(find.text('7A+7B'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byIcon(Icons.biotech_outlined),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final patch = sent.singleWhere((r) => r.method == 'PATCH');
    expect(jsonDecode(patch.body), {
      'entry_ids': [11, 12],
      'mode': 'practical',
      'week': null,
      'after': false,
    });
  });
}
