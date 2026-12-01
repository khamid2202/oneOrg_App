import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:one_org_staff/app/theme.dart';
import 'package:one_org_staff/features/auth/domain/auth_repository.dart';
import 'package:one_org_staff/features/me/domain/my_records.dart';
import 'package:one_org_staff/features/staff_points/point_periods_page.dart';
import 'package:one_org_staff/features/staff_points/staff_points_page.dart';
import 'package:one_org_staff/l10n/generated/app_localizations.dart';
import 'package:one_org_staff/shared/api_client.dart';
import 'package:one_org_staff/shared/staff_context.dart';

const _periods = [
  {
    'id': 2,
    'name': 'Q2 2026-27',
    'date_from': '2026-12-01',
    'date_to': '2027-02-28',
    'status': 'open',
    'is_current': true,
  },
  {
    'id': 1,
    'name': 'Q1 2026-27',
    'date_from': '2026-09-01',
    'date_to': '2026-11-30',
    'status': 'closed',
    'is_current': false,
  },
];

StaffContext _ctx(List<http.Request> sent, {List<String> perms = const []}) {
  final client = MockClient((request) async {
    sent.add(request);
    final path = request.url.path;
    if (path.endsWith('/point-periods')) {
      return http.Response(jsonEncode({'ok': true, 'result': _periods}), 200);
    }
    if (path.endsWith('/point-periods/1/results')) {
      return http.Response(
        jsonEncode({
          'ok': true,
          'meta': {'out_of': 2},
          'result': {
            'period': _periods[1],
            'rows': [
              {
                'user_id': 3,
                'full_name': 'Dilnoza',
                'total_points': 15,
                'records': 2,
                'rank': 1,
              },
              {
                'user_id': 4,
                'full_name': 'Jasur',
                'total_points': -5,
                'records': 1,
                'rank': 2,
              },
            ],
          },
        }),
        200,
      );
    }
    return http.Response(jsonEncode({'ok': true, 'result': {}}), 200);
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
      permissions: perms,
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
  test('a period score reads the history row', () {
    final score = PeriodScore.fromJson(const {
      'period': {
        'id': 1,
        'name': 'Q1',
        'date_from': '2026-09-01',
        'date_to': '2026-11-30',
        'status': 'closed',
      },
      'total_points': '15',
      'records': 2,
      'rank': 1,
      'out_of': 24,
    });
    expect(score.period.closed, isTrue);
    expect(score.period.current, isFalse);
    expect(score.period.contains('2026-11-30'), isTrue);
    expect(score.period.contains('2026-12-01'), isFalse);
    expect((score.total, score.rank, score.outOf), (15, 1, 24));
  });

  testWidgets('everyone sees the periods, without admin actions', (
    tester,
  ) async {
    final sent = <http.Request>[];
    await tester.pumpWidget(_app(PointPeriodsPage(ctx: _ctx(sent))));
    await tester.pumpAndSettle();
    expect(find.text('Q2 2026-27'), findsOneWidget);
    expect(find.text('CURRENT'), findsOneWidget);
    expect(find.text('CLOSED'), findsOneWidget);
    expect(find.byTooltip('Show menu'), findsNothing);
    expect(find.byType(FloatingActionButton), findsNothing);
  });

  testWidgets('a period opens its ranked results', (tester) async {
    final sent = <http.Request>[];
    await tester.pumpWidget(_app(PointPeriodsPage(ctx: _ctx(sent))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Q1 2026-27'));
    await tester.pumpAndSettle();
    expect(find.text('Dilnoza'), findsOneWidget);
    expect(find.text('+15'), findsOneWidget);
    expect(find.text('−5'), findsOneWidget);
  });

  testWidgets('closing asks first, then posts to close', (tester) async {
    final sent = <http.Request>[];
    await tester.pumpWidget(
      _app(
        PointPeriodsPage(
          ctx: _ctx(
            sent,
            perms: const [
              'point_periods.create',
              'point_periods.update',
              'point_periods.delete',
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(FloatingActionButton), findsOneWidget);
    await tester.tap(find.byTooltip('Show menu').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Close').last);
    await tester.pumpAndSettle();
    expect(
      find.text(
        "Totals freeze and its points can't be changed until it's reopened.",
      ),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Close'));
    await tester.pumpAndSettle();
    expect(
      sent.any(
        (r) =>
            r.method == 'POST' && r.url.path.endsWith('/point-periods/2/close'),
      ),
      isTrue,
    );
  });

  testWidgets('Staff Points date chips filter inside the picked period', (
    tester,
  ) async {
    String day(DateTime d) =>
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    final now = DateTime.now();
    final current = {
      'id': 2,
      'name': 'Now term',
      'date_from': day(now.subtract(const Duration(days: 40))),
      'date_to': day(now.add(const Duration(days: 40))),
      'status': 'open',
      'is_current': true,
    };
    final past = {
      'id': 1,
      'name': 'Old term',
      'date_from': day(now.subtract(const Duration(days: 200))),
      'date_to': day(now.subtract(const Duration(days: 100))),
      'status': 'closed',
      'is_current': false,
    };
    final pointQueries = <Map<String, String>>[];
    final client = MockClient((request) async {
      final path = request.url.path;
      if (path.endsWith('/point-periods')) {
        return http.Response(
          jsonEncode({
            'ok': true,
            'result': [current, past],
          }),
          200,
        );
      }
      if (path.endsWith('/user-points')) {
        pointQueries.add(request.url.queryParameters);
      }
      return http.Response(jsonEncode({'ok': true, 'result': []}), 200);
    });
    final ctx = StaffContext(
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
        permissions: const ['user_points.read'],
      ),
      loadAcademicYears: () async => const [],
    );

    await tester.pumpWidget(_app(StaffPointsPage(ctx: ctx, me: null)));
    await tester.pumpAndSettle();

    // Opens on the current period, whole term, chips inside it.
    expect(find.text('Now term'), findsOneWidget);
    expect(find.text('Whole term'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(pointQueries.last['date_from'], current['date_from']);
    expect(pointQueries.last['date_to'], current['date_to']);

    // A past period: only its whole term is left.
    await tester.tap(find.byKey(const Key('point-period-picker')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Old term'));
    await tester.pumpAndSettle();
    expect(find.text('Today'), findsNothing);
    expect(find.text('Whole term'), findsOneWidget);
    expect(pointQueries.last['date_from'], past['date_from']);
    expect(pointQueries.last['date_to'], past['date_to']);

    // All time: no date bounds, chips back.
    await tester.tap(find.byKey(const Key('point-period-picker')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All time').last);
    await tester.pumpAndSettle();
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(pointQueries.last.containsKey('date_from'), isFalse);
  });
}
