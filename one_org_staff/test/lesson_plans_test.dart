import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_org_staff/app/theme.dart';
import 'package:one_org_staff/features/lesson_plans/annual_plans.dart';
import 'package:one_org_staff/features/lesson_plans/plan_editor.dart';
import 'package:one_org_staff/features/lessons/domain/lessons_repository.dart';
import 'package:one_org_staff/features/lessons/presentation/plan_week_badge.dart';
import 'package:one_org_staff/l10n/generated/app_localizations.dart';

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
  home: Scaffold(body: child),
);

LessonPlan _detail() => LessonPlan.fromJson({
  'id': 3,
  'title': 'STEM 4-5',
  'subject': 'STEM',
  'teacher_id': 15,
  'grades': [5, 4],
  'group_ids': [],
  'week_count': 2,
  'weeks': [
    {
      'week_no': 2,
      'start_date': '2026-09-07',
      'end_date': '2026-09-11',
      'unit': 'Carnival of Collisions',
      'topic': 'The Anchor',
      'objectives': 'Describe a collision.\n\nName the striker.',
      'homework': 'Lesson 2: Decorate the cover',
    },
    {
      'week_no': 1,
      'start_date': '2026-09-02',
      'end_date': '2026-09-04',
      'topic': 'Orientation week',
    },
  ],
});

void main() {
  group('plan week on lessons', () {
    test('lessons read their plan week, and lessons without one stay null', () {
      final lesson = TeacherLesson.fromJson({
        'id': 1,
        'subject': 'Maths',
        'class_pair_compact': '7B',
        'plan_week': {
          'plan_id': 3,
          'week_no': 6,
          'unit': 'Fractions',
          'topic': 'Adding fractions',
        },
      });
      expect(lesson.planWeek?.weekNo, 6);
      expect(lesson.planWeek?.topic, 'Adding fractions');
      expect(
        TeacherLesson.fromJson({
          'id': 2,
          'subject': 'Maths',
          'plan_week': null,
        }).planWeek,
        isNull,
      );
      expect(
        LessonDetail.fromJson({
          'id': 9,
          'plan_week': {'week_no': 2, 'topic': 'The Anchor'},
        }).planWeek?.topic,
        'The Anchor',
      );
    });

    testWidgets('the badge shows the week and topic, and the unit when asked', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const PlanWeekBadge(
            week: PlanWeek(weekNo: 6, unit: 'Fractions', topic: 'Adding'),
            showUnit: true,
          ),
        ),
      );
      expect(find.text('W6'), findsOneWidget);
      expect(
        find.text('Adding · Fractions', findRichText: true),
        findsOneWidget,
      );
    });
  });

  group('annual plan', () {
    test('a plan sorts its weeks and splits objectives into lines', () {
      final plan = _detail();
      expect(plan.weeks.map((w) => w.weekNo), [1, 2]);
      expect(plan.grades, [4, 5]);
      expect(plan.weeks.last.objectives, [
        'Describe a collision.',
        'Name the striker.',
      ]);
      expect(plan.weeks.last.contains(DateTime(2026, 9, 11, 15)), isTrue);
      expect(plan.weeks.last.contains(DateTime(2026, 9, 12)), isFalse);
    });

    testWidgets('lists own and shared plans and opens on this week', (
      tester,
    ) async {
      final api = LessonPlansApi(
        list: () async => [
          LessonPlan.fromJson({
            'id': 3,
            'title': 'STEM 4-5',
            'subject': 'STEM',
            'teacher_id': 15,
            'grades': [4, 5],
            'week_count': 2,
          }),
          LessonPlan.fromJson({
            'id': 4,
            'title': 'STEM 6',
            'subject': 'STEM',
            'teacher_id': 20,
            'teacher': 'Karimov B.',
            'grades': [6],
            'shared': true,
            'week_count': 30,
          }),
        ],
        load: (id) async => _detail(),
      );
      await tester.pumpWidget(
        _app(
          AnnualPlansView(api: api, userId: 15, today: DateTime(2026, 9, 9)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('STEM · Grades 4, 5 · 2 weeks'), findsOneWidget);
      expect(find.text('Shared by Karimov B.'), findsOneWidget);

      await tester.tap(find.text('STEM 4-5'));
      await tester.pumpAndSettle();
      expect(find.text('The Anchor'), findsOneWidget);
      expect(find.text('This week'), findsOneWidget);
      expect(find.text('• Lesson 2: Decorate the cover'), findsOneWidget);
    });

    testWidgets('an empty list points to the web', (tester) async {
      await tester.pumpWidget(
        _app(
          AnnualPlansView(
            api: LessonPlansApi(
              list: () async => const [],
              load: (_) async => _detail(),
            ),
            userId: 1,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('No annual plans yet'), findsOneWidget);
    });
  });

  group('plan editor', () {
    const stem = {
      'subject_id': 11,
      'subject': 'STEM',
      'groups': [
        {'id': 31, 'grade': 6, 'class': 'B'},
        {'id': 32, 'grade': 6, 'class': 'C'},
      ],
    };

    late List<(int?, Map<String, dynamic>)> saves;
    late List<int> removed;

    LessonPlansApi editable({
      List<LessonPlan> plans = const [],
      LessonPlan? detail,
    }) => LessonPlansApi(
      list: () async => plans,
      load: (id) async => detail ?? _detail(),
      academicYearId: () async => 2,
      teaching: (year) async => [TaughtSubject.fromJson(stem)],
      save: (id, body) async {
        saves.add((id, body));
        return _detail();
      },
      remove: (id) async => removed.add(id),
      canCreate: true,
      canUpdate: true,
      canDelete: true,
    );

    setUp(() {
      saves = [];
      removed = [];
    });

    test('weeks send blanks as null and the next week moves on 7 days', () {
      final week = PlanWeekDraft.fromJson({
        'week_no': 3,
        'start_date': '2026-09-14',
        'end_date': '2026-09-18',
        'unit': 'Forces',
        'topic': '  ',
      });
      expect(week.toJson(), {
        'week_no': 3,
        'start_date': '2026-09-14',
        'end_date': '2026-09-18',
        'unit': 'Forces',
        'topic': null,
        'objectives': null,
        'homework': null,
      });
      final next = week.next();
      expect(next.weekNo, 4);
      expect(next.start, '2026-09-21');
      expect(next.end, '2026-09-25');
      expect(next.unit, 'Forces');
    });

    testWidgets('a new plan takes the taught subject and chosen classes', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(AnnualPlansView(api: editable(), userId: 15)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('plan-new')));
      await tester.pumpAndSettle();

      expect(find.text('New plan'), findsOneWidget);
      // Every class of the subject starts selected; one tap narrows it.
      await tester.tap(find.byKey(const ValueKey('plan-class-32')));
      await tester.pump();
      await tester.enterText(
        find.byKey(const ValueKey('plan-title')),
        'STEM 6B',
      );
      await tester.tap(find.byKey(const ValueKey('plan-add-week')));
      await tester.pump();
      await tester.enterText(
        find.widgetWithText(TextField, 'Topic'),
        'Collisions',
      );
      await tester.tap(find.byKey(const ValueKey('plan-share')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('plan-save')));
      await tester.pumpAndSettle();

      final (id, body) = saves.single;
      expect(id, isNull);
      expect(body['academic_year_id'], 2);
      expect(body['subject_id'], 11);
      expect(body['grades'], [6]);
      expect(body['group_ids'], [31]);
      expect(body['title'], 'STEM 6B');
      expect(body['shared'], isTrue);
      final weeks = body['weeks'] as List;
      expect((weeks.single as Map)['week_no'], 1);
      expect((weeks.single as Map)['topic'], 'Collisions');
      // Back on the list.
      expect(find.text('New plan'), findsOneWidget);
      expect(find.byKey(const ValueKey('plan-save')), findsNothing);
    });

    testWidgets('my plan edits and deletes; a shared one copies', (
      tester,
    ) async {
      final api = editable();
      final mine = LessonPlan.fromJson({
        'id': 3,
        'title': 'STEM 4-5',
        'teacher_id': 15,
        'academic_year_id': 2,
        'subject_id': 11,
      });
      Future<void> open(LessonPlan plan) async {
        await tester.pumpWidget(
          _app(
            Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        PlanWeeksPage(api: api, plan: plan, userId: 15),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
      }

      await open(mine);
      expect(find.byKey(const ValueKey('plan-copy')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('plan-edit')));
      await tester.pumpAndSettle();
      expect(find.text('Edit plan'), findsOneWidget);
      expect(find.text('The Anchor'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('plan-delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();
      expect(removed, [3]);
      // Deleting goes back past the plan.
      expect(find.text('open'), findsOneWidget);

      final shared = LessonPlan.fromJson({
        'id': 4,
        'title': 'STEM 6',
        'teacher_id': 20,
        'shared': true,
        'academic_year_id': 2,
        'subject_id': 11,
      });
      await open(shared);
      expect(find.byKey(const ValueKey('plan-edit')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('plan-copy')));
      await tester.pumpAndSettle();
      expect(find.text('New plan'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('plan-save')));
      await tester.pumpAndSettle();
      final (id, body) = saves.single;
      expect(id, isNull);
      expect(body['shared'], isFalse);
      expect(body['grades'], [6]);
      expect((body['weeks'] as List).length, 2);
    });

    testWidgets('leaving with changes asks first', (tester) async {
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => openPlanEditor(context, api: editable()),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('plan-title')), 'x');
      await tester.pump();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Leave without saving?'), findsOneWidget);
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
    });
  });
}
