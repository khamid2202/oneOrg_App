import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_org_staff/app/app.dart';
import 'package:one_org_staff/features/BottomBar/bottom_menu.dart';
import 'package:one_org_staff/features/MyClass/my_class.dart';
import 'package:one_org_staff/features/exams/presentation/create_exam_view.dart';
import 'package:one_org_staff/features/exams/presentation/exam_grading_view.dart';
import 'package:one_org_staff/features/lessons/presentation/grading_sheet_page.dart';
import 'package:one_org_staff/features/lessons/presentation/lessons_page.dart';
import 'package:one_org_staff/features/auth/application/auth_controller.dart';

import 'support/back_fixture.dart';
import 'widget_test.dart' show FakeAuthRepository, InMemoryTokenStorage;


/// Android's system back button, as the engine delivers it.
Future<void> _pressBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

Finder _bar(String label) =>
    find.descendant(of: find.byType(BottomMenu), matching: find.text(label));

/// The app with data, on Schedule: where back used to land from anywhere.
Future<void> _openFixture(WidgetTester tester) async {
  tester.view.physicalSize = const Size(420, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(OneOrgStaffApp(controller: backFixtureController()));
  await tester.pumpAndSettle();
  await tester.tap(_bar('Schedule'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('My Class: edit, then the student, then the class, then back', (
    tester,
  ) async {
    await _openFixture(tester);
    await tester.tap(_bar('Class'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aziza Karimova').first);
    await tester.pumpAndSettle();
    expect(find.text('Student info'), findsOneWidget);
    await tester.tap(find.text('Guardians').first);
    await tester.pumpAndSettle();
    expect(find.text('Student info'), findsNothing);

    await _pressBack(tester);
    expect(find.text('Student info'), findsOneWidget);
    await _pressBack(tester);
    expect(find.text('Student info'), findsNothing);
    expect(find.byType(MyClassPage), findsOneWidget);
    await _pressBack(tester);
    expect(find.byType(LessonsPage), findsOneWidget);
    await _pressBack(tester);
    expect(find.byKey(const ValueKey('home-greeting')), findsOneWidget);
  });

  testWidgets('Exams: grading, exams, periods, hub, then back', (tester) async {
    await _openFixture(tester);
    await tester.tap(_bar('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exams'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create a new exam'));
    await tester.pumpAndSettle();
    expect(find.byType(CreateExamView), findsOneWidget);
    await _pressBack(tester);
    expect(find.byType(CreateExamView), findsNothing);
    expect(find.text('Create a new exam'), findsOneWidget);

    await tester.tap(find.text('Score the exam'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Midterm 2026'));
    await tester.pumpAndSettle();
    expect(find.text('Viewing exams for Midterm 2026'), findsOneWidget);
    await tester.tap(find.textContaining('Mathematics').first);
    await tester.pumpAndSettle();
    expect(find.byType(ExamGradingView), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '90');
    await tester.pumpAndSettle();

    // Unsaved scores: asked once, and staying keeps them.
    await _pressBack(tester);
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.byType(ExamGradingView), findsOneWidget);
    await tester.tap(find.byTooltip('Back to exams'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsNothing);
    expect(find.text('Viewing exams for Midterm 2026'), findsOneWidget);

    await _pressBack(tester);
    expect(find.text('Midterm 2026'), findsOneWidget);
    expect(find.text('Viewing exams for Midterm 2026'), findsNothing);
    await _pressBack(tester);
    expect(find.text('Create a new exam'), findsOneWidget);
    await _pressBack(tester);
    expect(find.byKey(const ValueKey('home-greeting')), findsOneWidget);
  });

  testWidgets('grading sheet: Scores goes back to Attendance first', (
    tester,
  ) async {
    await _openFixture(tester);
    await tester.tap(find.textContaining('7-B').first);
    await tester.pumpAndSettle();
    expect(find.byType(GradingSheetPage), findsOneWidget);
    await tester.tap(find.text('Scores'));
    await tester.pumpAndSettle();
    await _pressBack(tester);
    expect(find.byType(GradingSheetPage), findsOneWidget);
    await _pressBack(tester);
    expect(find.byType(GradingSheetPage), findsNothing);
    expect(find.byType(LessonsPage), findsOneWidget);
  });

  testWidgets('Android back steps back through pages instead of closing', (
    tester,
  ) async {
    final controller = AuthController(
      authRepository: FakeAuthRepository(validTokens: const {'saved-token'}),
      tokenStorage: InMemoryTokenStorage(initialToken: 'saved-token'),
    );
    await tester.pumpWidget(OneOrgStaffApp(controller: controller));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('home-greeting')), findsOneWidget);

    // Home → Point Report (tile) → Profile (bottom bar).
    await tester.tap(find.text('Point Report'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(BottomMenu),
        matching: find.text('Profile'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Account'), findsOneWidget);

    // Back to Point Report, not out of the app.
    await _pressBack(tester);
    expect(find.text('Account'), findsNothing);
    expect(find.byKey(const ValueKey('home-greeting')), findsNothing);

    // Back again lands on Home.
    await _pressBack(tester);
    expect(find.byKey(const ValueKey('home-greeting')), findsOneWidget);
  });

  testWidgets('a Profile sub-screen closes first, then the tab history', (
    tester,
  ) async {
    final controller = AuthController(
      authRepository: FakeAuthRepository(validTokens: const {'saved-token'}),
      tokenStorage: InMemoryTokenStorage(initialToken: 'saved-token'),
    );
    await tester.pumpWidget(OneOrgStaffApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(BottomMenu),
        matching: find.text('Profile'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Security'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);

    await _pressBack(tester);
    expect(find.text('Account'), findsOneWidget);

    await _pressBack(tester);
    expect(find.byKey(const ValueKey('home-greeting')), findsOneWidget);
  });
}
