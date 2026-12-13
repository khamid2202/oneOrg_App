import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_org_staff/app/theme.dart';
import 'package:one_org_staff/features/exams/presentation/exam_stats_panel.dart';
import 'package:one_org_staff/features/Profile/sessions_section.dart';
import 'package:one_org_staff/features/landing/application/phone_bar_store.dart';
import 'package:one_org_staff/features/landing/domain/app_items.dart';
import 'package:one_org_staff/features/landing/presentation/phone_bar_editor.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:one_org_staff/l10n/generated/app_localizations.dart';

Widget _app(Widget child) => MaterialApp(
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
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  group('exam stats', () {
    test('percent colours follow the web bands', () {
      expect(examPctColor(95), const Color(0xFF059669));
      expect(examPctColor(80), const Color(0xFFD97706));
      expect(examPctColor(61), const Color(0xFFEA580C));
      expect(examPctColor(10), const Color(0xFFDC2626));
    });

    testWidgets('live numbers and the grade average', (tester) async {
      await tester.pumpWidget(
        _app(
          const ExamStatsPanel(
            maxScore: 50,
            scores: [45, 30, null],
            myGroupIds: {1},
            classes: [
              ExamClassStat(groupId: 1, name: '7-A', avgPct: 80, results: 10),
              ExamClassStat(groupId: 2, name: '7-B', avgPct: 60, results: 30),
            ],
          ),
        ),
      );
      expect(find.text('75%'), findsOneWidget); // (90 + 60) / 2
      expect(find.text('45/50'), findsOneWidget);
      expect(find.text('30/50'), findsOneWidget);
      expect(find.text('2/3'), findsOneWidget);
      expect(find.text('Classes of this grade · average 65%'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('phone bar', () {
    const defaults = [AppItem.lessons, AppItem.behavior, AppItem.myClass];
    const candidates = [
      AppItem.lessons,
      AppItem.behavior,
      AppItem.myClass,
      AppItem.grades,
      AppItem.exams,
    ];

    test('no choice is the defaults; lost tabs refill from them', () {
      expect(
        resolvePhoneBar(
          saved: null,
          defaults: defaults,
          candidates: candidates,
        ),
        defaults,
      );
      expect(
        resolvePhoneBar(
          saved: ['exams', 'timetable'],
          defaults: defaults,
          candidates: candidates,
        ),
        [AppItem.exams, AppItem.lessons],
      );
    });

    test('kept per person across restarts', () async {
      SharedPreferences.setMockInitialValues({});
      final store = PhoneBarStore();
      await store.save(5, [AppItem.exams, AppItem.grades]);
      final again = PhoneBarStore();
      await again.load();
      expect(again.savedFor(5), ['exams', 'grades']);
      expect(again.savedFor(6), isNull);
      await again.save(5, null);
      expect(again.savedFor(5), isNull);
    });

    testWidgets('add, remove and reset in the editor', (tester) async {
      var tabs = [...defaults];
      List<AppItem>? last;
      var reset = false;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) => PhoneBarEditor(
              tabs: tabs,
              defaults: defaults,
              candidates: candidates,
              onSave: (next) => setState(() {
                last = next;
                reset = next == null;
                tabs = next ?? [...defaults];
              }),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('bar-add-exams')));
      await tester.pumpAndSettle();
      expect(last, [...defaults, AppItem.exams]);
      // Four is the limit.
      final grades = tester.widget<ActionChip>(
        find.byKey(const ValueKey('bar-add-grades')),
      );
      expect(grades.onPressed, isNull);
      await tester.tap(find.byKey(const ValueKey('phone-bar-reset')));
      await tester.pumpAndSettle();
      expect(reset, isTrue);
      expect(find.byKey(const ValueKey('phone-bar-reset')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('sessions: revoke one, sign out the others', (tester) async {
    final revoked = <int>[];
    var othersOut = false;
    await tester.pumpWidget(
      _app(
        SingleChildScrollView(
          child: SessionsSection(
            sessions: ProfileSessions(
              list: () async => [
                SignInSession.fromJson({'id': 3, 'current': true}),
                SignInSession.fromJson({'id': 2, 'current': false}),
                SignInSession.fromJson({'id': 1, 'current': false}),
              ],
              revoke: (id) async => revoked.add(id),
              revokeOthers: () async {
                othersOut = true;
                return 1;
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('3 sessions'), findsOneWidget);
    expect(find.text('This device'), findsOneWidget);
    await tester.tap(find.text('Revoke').first);
    await tester.pumpAndSettle();
    expect(revoked, [2]);
    expect(find.text('Session #2'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('sessions-sign-out-others')));
    await tester.pumpAndSettle();
    expect(othersOut, isTrue);
    expect(find.text('Session #1'), findsNothing);
    expect(find.text('Session #3'), findsOneWidget);
  });
}
