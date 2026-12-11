import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_org_staff/features/BottomBar/bar_tabs.dart';
import 'package:one_org_staff/features/BottomBar/bottom_bar_editor.dart';
import 'package:one_org_staff/features/landing/domain/app_items.dart';
import 'package:one_org_staff/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _defaults = [AppItem.lessons, AppItem.myClass];
const _candidates = [
  AppItem.lessons,
  AppItem.myClass,
  AppItem.grades,
  AppItem.calendar,
  AppItem.colleagues,
];

Widget _app(Widget page) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: page,
);

void main() {
  group('resolveBarTabs', () {
    test('no saved list → the defaults', () {
      expect(
        resolveBarTabs(
          saved: null,
          defaults: _defaults,
          candidates: _candidates,
        ),
        _defaults,
      );
    });

    test('keeps the saved order', () {
      expect(
        resolveBarTabs(
          saved: ['calendar', 'lessons'],
          defaults: _defaults,
          candidates: _candidates,
        ),
        [AppItem.calendar, AppItem.lessons],
      );
    });

    test('a lost app is refilled from the defaults', () {
      expect(
        resolveBarTabs(
          saved: ['cashier', 'calendar'],
          defaults: _defaults,
          candidates: _candidates,
        ),
        [AppItem.calendar, AppItem.lessons],
      );
    });

    test('an empty list stays empty', () {
      expect(
        resolveBarTabs(saved: [], defaults: _defaults, candidates: _candidates),
        isEmpty,
      );
    });
  });

  test('BarTabs saves per user and resets', () async {
    SharedPreferences.setMockInitialValues({});
    final tabs = BarTabs();
    await tabs.load(7);
    expect(tabs.saved, isNull);
    await tabs.save([AppItem.grades, AppItem.calendar]);

    final again = BarTabs();
    await again.load(7);
    expect(again.saved, ['grades', 'calendar']);
    await again.load(8);
    expect(again.saved, isNull);

    await tabs.save(null);
    await again.load(7);
    expect(again.saved, isNull);
  });

  group('editor', () {
    late BarTabs tabs;

    Future<void> open(WidgetTester tester, {List<AppItem>? saved}) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      tabs = BarTabs();
      await tabs.load(1);
      if (saved != null) await tabs.save(saved);
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => BottomBarEditorPage(
                    tabs: tabs,
                    defaults: _defaults,
                    candidates: _candidates,
                  ),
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

    Finder app(AppItem item) => find.byKey(ValueKey('bar-app-${item.name}'));
    Finder slot(int i) => find.byKey(ValueKey('bar-slot-$i'));
    final done = find.byKey(const ValueKey('bar-done'));

    Future<void> drag(WidgetTester tester, Finder from, Offset to) async {
      final finger = await tester.startGesture(tester.getCenter(from));
      await tester.pump(const Duration(milliseconds: 300));
      await finger.moveTo(to - const Offset(0, 30));
      await tester.pump();
      await finger.moveTo(to);
      await tester.pump();
      await finger.up();
      await tester.pumpAndSettle();
    }

    testWidgets('nothing is saved before Done', (tester) async {
      await open(tester);
      await tester.tap(app(AppItem.grades));
      await tester.pump();
      expect(app(AppItem.grades), findsNothing);
      expect(tabs.saved, isNull);

      await tester.tap(done);
      await tester.pumpAndSettle();
      expect(tabs.saved, ['lessons', 'myClass', 'grades']);
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('an app dragged onto a tab replaces it', (tester) async {
      await open(tester);
      await drag(tester, app(AppItem.calendar), tester.getCenter(slot(0)));
      await tester.tap(done);
      await tester.pumpAndSettle();
      expect(tabs.saved, ['calendar', 'myClass']);
    });

    testWidgets('tabs reorder, and leave when dragged out', (tester) async {
      await open(tester);
      await drag(tester, slot(1), tester.getCenter(slot(0)));
      await drag(tester, slot(1), const Offset(200, 200));
      await tester.tap(done);
      await tester.pumpAndSettle();
      expect(tabs.saved, ['myClass']);
    });

    testWidgets('a full bar asks which tab to replace', (tester) async {
      await open(tester);
      await tester.tap(app(AppItem.grades));
      await tester.pump();
      await tester.tap(app(AppItem.calendar));
      await tester.pump();
      await tester.tap(app(AppItem.colleagues));
      await tester.pump();
      expect(
        find.text('The bar is full: tap the tab to replace.'),
        findsOneWidget,
      );
      await tester.tap(slot(1));
      await tester.pump();
      await tester.tap(done);
      await tester.pumpAndSettle();
      expect(tabs.saved, ['lessons', 'colleagues', 'grades', 'calendar']);
    });

    testWidgets('Reset applies at once, then both buttons go', (tester) async {
      final reset = find.byKey(const ValueKey('bar-reset'));
      await open(tester, saved: [AppItem.grades]);
      expect(reset, findsNothing);
      expect(done, findsNothing);

      await tester.tap(app(AppItem.calendar));
      await tester.pump();
      expect(done, findsOneWidget);
      await tester.tap(reset);
      await tester.pump();
      expect(tabs.saved, isNull);
      expect(reset, findsNothing);
      expect(done, findsNothing);

      await tester.tap(app(AppItem.calendar));
      await tester.pump();
      expect(reset, findsOneWidget);
      expect(done, findsOneWidget);
    });
  });
}
