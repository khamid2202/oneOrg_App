import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_org_staff/app/theme.dart';
import 'package:one_org_staff/features/calendar/calendar_page.dart';
import 'package:one_org_staff/features/landing/presentation/today_reminder.dart';
import 'package:one_org_staff/features/lessons/application/grading_sheet_controller.dart';
import 'package:one_org_staff/features/lessons/application/lessons_outbox.dart';
import 'package:one_org_staff/features/lessons/domain/lesson_grading.dart';
import 'package:one_org_staff/features/lessons/domain/lessons_repository.dart';
import 'package:one_org_staff/features/me/domain/my_records.dart';
import 'package:one_org_staff/features/notifications/domain/notifications_repository.dart';
import 'package:one_org_staff/l10n/generated/app_localizations.dart';

import 'support/fake_lessons_repository.dart';

GradingSheet _sheet({
  HomeworkStep homework = const HomeworkStep(),
  List<LessonObjective> objectives = const [],
}) => GradingSheet(
  lesson: LessonDetail(
    id: 7,
    subject: 'Math',
    classLabel: '7-B',
    date: DateTime.now(),
    startTime: '00:00:00',
    endTime: '23:59:00',
    homeworkStep: homework,
    objectives: objectives,
  ),
  students: [
    SheetStudent(studentId: 1, fullName: 'Ali', status: statusPresent),
  ],
);

void main() {
  group('grading rules', () {
    GradeDraft row({int? homework, int? done, int activity = 8}) => GradeDraft(
      status: statusPresent,
      scores: {
        activityScore: activity,
        homeworkScore: homework,
        homeworkDoneScore: done,
      },
    );

    test('a lesson is a draft when most scored rows lack homework', () {
      expect(isGradesDraft([row(), row(), row(homework: 5)]), isTrue);
      expect(isGradesDraft([row(), row(homework: 5)]), isFalse);
      // "Homework done" at 0 counts as set: nothing to check.
      expect(isGradesDraft([row(done: 0), row()]), isFalse);
      expect(isGradesDraft(const []), isFalse);
    });

    test('test points parse within the max, one decimal at most', () {
      expect(parseTestPoints('', 20), isNull);
      expect(parseTestPoints('12,5', 20), 12.5);
      expect(parseTestPoints('21', 20)!.isNaN, isTrue);
      expect(parseTestPoints('1.25', 20)!.isNaN, isTrue);
      expect(parseTestPoints('abc', 20)!.isNaN, isTrue);
      expect(testPercent(17, 20), 85);
      expect(testPercent(1, 3), 33.3);
    });

    test('marking opens 10 minutes before the start', () {
      expect(
        markingOpensAt(DateTime(2026, 12, 4), '08:30:00'),
        DateTime(2026, 12, 4, 8, 20),
      );
      expect(markingOpensAt(null, '08:30'), isNull);
    });

    test('homework body: nothing until a choice, custom needs text', () {
      expect(const HomeworkStep().body, isNull);
      expect(
        const HomeworkStep(choice: HomeworkStep.choiceCustom, text: ' ').body,
        isNull,
      );
      expect(
        const HomeworkStep(
          choice: HomeworkStep.choiceNone,
          text: 'x',
          note: '  ',
        ).body,
        {'choice': 'none', 'text': null, 'note': null},
      );
    });
  });

  group('homework step and objectives', () {
    late FakeLessonsRepository repository;
    late LessonsOutbox outbox;

    Future<GradingSheetController> open() async {
      final sheet = GradingSheetController(
        repository: repository,
        outbox: outbox,
        lessonId: 7,
      );
      await sheet.load();
      return sheet;
    }

    setUp(() {
      repository = FakeLessonsRepository(
        sheet: _sheet(
          homework: const HomeworkStep(planItems: ['Ex. 1-4']),
          objectives: const [
            LessonObjective(text: 'Fractions'),
            LessonObjective(text: 'Decimals'),
          ],
        ),
      );
      outbox = LessonsOutbox(upload: repository.upload);
    });

    tearDown(() => outbox.dispose());

    test('a tap on plan homework saves at once', () async {
      final sheet = await open();
      sheet.changeHomework(
        sheet.homework.copyWith(
          choice: HomeworkStep.choicePlan,
          text: 'Ex. 1-4',
        ),
      );
      await pumpEventQueue();
      expect(repository.homeworkSaves.single, {
        'choice': 'plan',
        'text': 'Ex. 1-4',
        'note': null,
      });
    });

    test('typing waits, leaving the field sends', () async {
      final sheet = await open();
      sheet.changeHomework(
        sheet.homework.copyWith(choice: HomeworkStep.choiceCustom, text: 'Re'),
        typing: true,
      );
      await pumpEventQueue();
      expect(repository.homeworkSaves, isEmpty);
      sheet.flushHomework();
      await pumpEventQueue();
      expect(repository.homeworkSaves.single['text'], 'Re');
      sheet.dispose();
    });

    test('ticking an objective sends every ticked text', () async {
      final sheet = await open();
      sheet.toggleObjective('Decimals');
      expect(sheet.objectives.where((o) => o.checked).single.text, 'Decimals');
      await pumpEventQueue();
      expect(repository.objectiveSaves.last, {
        'checked': ['Decimals'],
      });
    });

    test('switching to a test day goes to the server', () async {
      final sheet = await open();
      await sheet.switchTest({'is_test': true, 'max_score': 20});
      expect(repository.testSwitches.single, {
        'is_test': true,
        'max_score': 20,
      });
    });
  });

  test('a notification links to the lesson it is about', () {
    AppNotification of(Object? url) => AppNotification.fromJson({
      'id': 1,
      'data': {'url': url},
    });
    expect(of('/teacher/lessons/42/grades').lessonId, 42);
    expect(of('/teacher/other').lessonId, isNull);
    expect(of(null).lessonId, isNull);
  });

  test('only approved points count toward the total', () {
    const records = [
      PointRecord(id: 1, points: 5, date: '2026-12-01'),
      PointRecord(id: 2, points: 3, date: '2026-12-02', status: 'pending'),
      PointRecord(id: 3, points: -2, date: '2026-12-03', status: 'rejected'),
    ];
    expect(pointsTotal(records), 5);
  });

  group('today reminder', () {
    CalendarItem item(Map<String, dynamic> raw) =>
        CalendarItem({'start_date': '2026-12-04', ...raw});

    test('leaves out cancelled, drafts and finished tasks', () {
      expect(isLiveToday(item({'title': 'Assembly'})), isTrue);
      expect(isLiveToday(item({'status': 'cancelled'})), isFalse);
      expect(isLiveToday(item({'status': 'draft'})), isFalse);
      expect(
        isLiveToday(
          item({
            'source': 'task',
            'task': {'status': 'open', 'my_status': 'done'},
          }),
        ),
        isFalse,
      );
      expect(
        isLiveToday(
          item({
            'source': 'task',
            'task': {'status': 'open', 'my_status': 'todo'},
          }),
        ),
        isTrue,
      );
    });

    testWidgets('lists the day, all-day items first', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(
            accent: kDefaultAccent,
            brightness: Brightness.light,
            darkVariant: kDefaultDarkVariant,
          ),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: TodayReminderSheet(
              day: '2026-12-04',
              items: [
                item({
                  'title': 'Staff meeting',
                  'all_day': false,
                  'start_time': '14:00:00',
                  'end_time': '15:00:00',
                }),
                item({
                  'source': 'holiday',
                  'title': 'Winter break',
                  'end_date': '2026-12-10',
                }),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Friday'), findsOneWidget);
      expect(find.text('2 things today'), findsOneWidget);
      expect(find.text('14:00–15:00'), findsOneWidget);
      expect(find.text('Until Dec 10'), findsOneWidget);
      final titles = tester
          .widgetList<ListTile>(find.byType(ListTile))
          .map((t) => (t.title! as Text).data)
          .toList();
      expect(titles, ['Winter break', 'Staff meeting']);
    });
  });
}
