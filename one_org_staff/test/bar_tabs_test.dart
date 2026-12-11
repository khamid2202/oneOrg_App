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

  testWidgets('editor adds and removes tabs', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final tabs = BarTabs();
    await tabs.load(1);
    await tester.pumpWidget(
      _app(
        BottomBarEditorPage(
          tabs: tabs,
          defaults: _defaults,
          candidates: _candidates,
        ),
      ),
    );
    expect(find.text('2 of 4 tabs'), findsOneWidget);

    await tester.tap(find.byTooltip('Add').first);
    await tester.pump();
    expect(tabs.saved, ['lessons', 'myClass', 'grades']);
    expect(find.text('Reset'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove from the bar').first);
    await tester.pump();
    expect(tabs.saved, ['myClass', 'grades']);

    await tester.tap(find.text('Reset'));
    await tester.pump();
    expect(tabs.saved, isNull);
  });
}
