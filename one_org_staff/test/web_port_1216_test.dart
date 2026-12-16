import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_org_staff/app/theme.dart';
import 'package:one_org_staff/features/lesson_analysis/lesson_analysis.dart';
import 'package:one_org_staff/features/lesson_plans/week_lessons.dart';
import 'package:one_org_staff/features/lessons/application/lessons_outbox.dart';
import 'package:one_org_staff/features/lessons/domain/lessons_repository.dart';
import 'package:one_org_staff/features/lessons/presentation/grading_sheet_page.dart';
import 'package:one_org_staff/l10n/generated/app_localizations.dart';

import 'support/fake_lessons_repository.dart';

void main() {
  GradingSheet sheet({String? topic}) => GradingSheet(
    lesson: LessonDetail(
      id: 7,
      subject: 'Math',
      classLabel: '7-B',
      date: DateTime.now(),
      startTime: '00:00:00',
      endTime: '23:59:00',
      planWeek: const PlanWeek(weekNo: 11, unit: 'Numbers', topic: 'Percent'),
      topic: topic,
    ),
    students: const [],
  );

  Widget app(FakeLessonsRepository repository) => MaterialApp(
    theme: buildAppTheme(
      accent: kDefaultAccent,
      brightness: Brightness.light,
      darkVariant: kDefaultDarkVariant,
    ),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: GradingSheetPage(
      repository: repository,
      outbox: LessonsOutbox(upload: repository.upload),
      lessonId: 7,
    ),
  );

  testWidgets('the topic is picked from the plan, typed or cleared', (
    tester,
  ) async {
    final repository = FakeLessonsRepository(sheet: sheet())
      ..planObjectives = const LessonPlanObjectives(
        currentWeekId: 41,
        weeks: [
          PlanObjectiveWeek(
            id: 40,
            weekNo: 10,
            startDate: '2026-11-30',
            topic: 'Fractions',
          ),
          PlanObjectiveWeek(
            id: 41,
            weekNo: 11,
            startDate: '2026-12-07',
            topic: 'Percent',
          ),
          PlanObjectiveWeek(id: 42, weekNo: 12),
        ],
      );
    await tester.pumpWidget(app(repository));
    await tester.pumpAndSettle();

    // This week's plan topic is the suggestion.
    expect(find.text('W11'), findsOneWidget);
    expect(find.byKey(const Key('lesson-topic-clear')), findsNothing);

    await tester.tap(find.byKey(const Key('lesson-topic')));
    await tester.pumpAndSettle();
    // Weeks without a topic are left out.
    expect(find.text('W12'), findsNothing);
    await tester.tap(find.text('Fractions'));
    await tester.pumpAndSettle();
    expect(repository.topicPicks, ['Fractions']);
    expect(find.byKey(const Key('lesson-topic-clear')), findsOneWidget);

    await tester.tap(find.byKey(const Key('lesson-topic')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('lesson-topic-custom')),
      '  Revision  ',
    );
    await tester.tap(find.byKey(const Key('lesson-topic-save')));
    await tester.pumpAndSettle();
    expect(repository.topicPicks.last, 'Revision');

    await tester.tap(find.byKey(const Key('lesson-topic-clear')));
    await tester.pumpAndSettle();
    expect(repository.topicPicks.last, isNull);
  });

  testWidgets('a saved topic shows instead of the suggestion', (tester) async {
    await tester.pumpWidget(
      app(FakeLessonsRepository(sheet: sheet(topic: 'Ratios'))),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ratios'), findsOneWidget);
    expect(find.text('W11'), findsNothing);
    expect(find.byKey(const Key('lesson-topic-clear')), findsOneWidget);
  });

  test(
    'tomorrow skips Sunday; the week is Mon-Sat, the next one on Sunday',
    () {
      final saturday = DateTime(2026, 12, 19);
      expect(weekLessonsRange(saturday, false).from, DateTime(2026, 12, 21));
      expect(weekLessonsRange(saturday, true), (
        from: DateTime(2026, 12, 14),
        to: DateTime(2026, 12, 19),
      ));
      expect(
        weekLessonsRange(DateTime(2026, 12, 20), true).from,
        DateTime(2026, 12, 21),
      );
    },
  );

  testWidgets('tomorrow lists lessons with their topic and homework', (
    tester,
  ) async {
    final repository = FakeLessonsRepository()
      ..records = [
        TeacherLesson.fromJson({
          'id': 5,
          'lesson_instance_id': 5,
          'subject': 'Math',
          'class_pair': '7-B',
          'date': '2026-12-17',
          'start_time': '09:00:00',
          'chosen_topic': 'Ratios',
          'homework_count': 1,
        }),
        TeacherLesson.fromJson({
          'id': 6,
          'lesson_instance_id': 6,
          'subject': 'Math',
          'class_pair': '8-A',
          'date': '2026-12-17',
          'start_time': '08:00:00',
          'plan_week': {'week_no': 11, 'topic': 'Percent'},
        }),
      ];
    final opened = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(
          accent: kDefaultAccent,
          brightness: Brightness.light,
          darkVariant: kDefaultDarkVariant,
        ),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: WeekLessonsView(
            repository: repository,
            teacherId: 11,
            today: DateTime(2026, 12, 16),
            onOpen: (lesson) async => opened.add(lesson.instanceId!),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ratios'), findsOneWidget);
    expect(find.text('W11 · Percent'), findsOneWidget);
    expect(find.text('1/2'), findsNWidgets(2));
    // Earliest first.
    expect(
      tester.getTopLeft(find.text('08:00')).dy,
      lessThan(tester.getTopLeft(find.text('09:00')).dy),
    );
    await tester.tap(find.text('Ratios'));
    await tester.pumpAndSettle();
    expect(opened, [5]);
  });

  testWidgets('an analysis lists checked and missed KPI items', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(
          accent: kDefaultAccent,
          brightness: Brightness.light,
          darkVariant: kDefaultDarkVariant,
        ),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: AnalysisRow(
            o: Observation({
              'id': 1,
              'teacher': 'Ali Elbekov',
              'date': '2026-12-14',
              'points': 4,
              'notes': [
                {
                  'criterion': 'Planning',
                  'checked': ['Objectives on the board'],
                  'missed': ['Timing per stage'],
                  'note': '',
                },
              ],
            }),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ali Elbekov'));
    await tester.pumpAndSettle();
    expect(find.text('Objectives on the board'), findsOneWidget);
    expect(find.text('Timing per stage'), findsOneWidget);
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
  });
}
