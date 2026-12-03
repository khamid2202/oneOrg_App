import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:one_org_staff/app/theme.dart';
import 'package:one_org_staff/features/auth/domain/auth_repository.dart';
import 'package:one_org_staff/features/ratings/my_score_page.dart';
import 'package:one_org_staff/features/ratings/ratings.dart';
import 'package:one_org_staff/features/ratings/ratings_page.dart';
import 'package:one_org_staff/l10n/generated/app_localizations.dart';
import 'package:one_org_staff/shared/api_client.dart';
import 'package:one_org_staff/shared/staff_context.dart';

final _today = DateTime.now();

final _cycle = {
  'id': 3,
  'kind': 'colleague',
  'title': 'Autumn',
  'date_from': isoDay(_today),
  'date_to': isoDay(_today.add(const Duration(days: 3))),
  'missed_penalty': 5,
  'status': 'active',
};

class _Server {
  final sent = <http.Request>[];
  bool saved = false;
  bool refuse = false;

  Future<http.Response> call(http.Request r) async {
    sent.add(r);
    http.Response ok(Object? result) => http.Response(
      jsonEncode({'ok': true, 'result': result}),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
    final path = r.url.path;
    if (r.method == 'PUT') {
      if (refuse) {
        return http.Response(jsonEncode({'message': 'Cycle closed'}), 404);
      }
      saved = true;
      return ok({});
    }
    if (path == '/my-ratings/sessions') return ok([_cycle]);
    if (path == '/my-ratings/sessions/3') {
      return ok({
        ..._cycle,
        'questions': [
          {
            'id': 1,
            'question': 'Teamwork',
            'min': -40,
            'max': 40,
            'options': [-40, 0, 40],
          },
          {'id': 2, 'question': 'Punctual', 'min': 10, 'max': 50},
        ],
      });
    }
    if (path.endsWith('/ratees')) {
      return ok([
        {'id': 11, 'full_name': 'Dilnoza Karimova', 'submitted': saved},
        {'id': 12, 'full_name': 'Jasur Aliyev', 'submitted': true},
        {'id': 13, 'full_name': 'Madina Saidova', 'submitted': false},
      ]);
    }
    if (path == '/my-ratings/results') {
      return ok([
        {
          'session': _cycle,
          'questions': [
            {'min': -40, 'average': 30.25},
            {'min': -40, 'average': 10},
          ],
          'penalty': {'missed': 2, 'per_person': 5, 'points': 10},
        },
        {
          'session': {..._cycle, 'id': 1},
          'questions': [
            {'min': -40, 'average': 99},
          ],
        },
        {
          'session': {..._cycle, 'id': 2, 'kind': 'authority'},
          'questions': [
            {'min': -40, 'average': -10},
          ],
        },
      ]);
    }
    if (path == '/my-ratings/standing') {
      return ok({
        'rank': 1,
        'of': 41,
        'points': 20.3,
        'above': null,
        'below': {'rank': 2, 'gap': 5.79},
      });
    }
    return http.Response('{}', 404);
  }

  StaffContext ctx([
    List<String> perms = const ['ratings.rate_as_colleague'],
  ]) => StaffContext(
    api: ApiClient(
      client: MockClient(call),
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

Widget _app(Widget child, {String locale = 'en'}) => MaterialApp(
  theme: buildAppTheme(
    accent: kDefaultAccent,
    brightness: Brightness.light,
    darkVariant: kDefaultDarkVariant,
  ),
  locale: Locale(locale),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _openFirst(WidgetTester tester, _Server server) async {
  _phone(tester);
  await tester.pumpWidget(_app(RatingsPage(ctx: server.ctx())));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('cycle-3')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('ratee-11')));
  await tester.pumpAndSettle();
}

void main() {
  test('scores read with a sign and one decimal', () {
    expect(signedScore(12), '+12');
    expect(signedScore(-7.26), '−7.3');
    expect(signedScore(-0.01), '0');
    expect(plainScore(4.6), '4.6');
  });

  test('a cycle is open through its last day', () {
    final c = RatingCycle.fromJson({
      'date_from': '2026-11-25',
      'date_to': '2026-12-05',
      'status': 'active',
    });
    expect(c.isOpen(DateTime(2026, 12, 5, 23, 59)), isTrue);
    expect(c.isOpen(DateTime(2026, 12, 6)), isFalse);
    expect(c.isOpen(DateTime(2026, 11, 24)), isFalse);
  });

  for (final locale in ['en', 'ru', 'uz']) {
    testWidgets('hub and my score fit a phone ($locale)', (tester) async {
      _phone(tester);
      final s = _Server();
      await tester.pumpWidget(_app(RatingsPage(ctx: s.ctx()), locale: locale));
      await tester.pumpAndSettle();
      expect(find.textContaining('2 × 5 = 10'), findsOneWidget);
      expect(
        s.sent.any((r) => r.url.path.endsWith('/results')),
        isFalse,
        reason: 'the score stays hidden until opened',
      );
      await tester.tap(find.byKey(const ValueKey('my-score')));
      await tester.pumpAndSettle();
      // 30.25 + 10 − 10 (penalty) and −10 from authority; older cycle ignored.
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('total-score'))).data,
        '+20.3',
      );
      expect(find.textContaining('2'), findsWidgets);
    });
  }

  testWidgets('a role that rates nobody still sees my score', (tester) async {
    final s = _Server();
    await tester.pumpWidget(_app(RatingsPage(ctx: s.ctx(const []))));
    await tester.pumpAndSettle();
    expect(find.text("Your role doesn't rate anyone yet."), findsOneWidget);
    expect(find.byKey(const ValueKey('my-score')), findsOneWidget);
    expect(find.byType(RatingCountdown), findsNothing);
  });

  testWidgets('pick, type, submit, back to the list', (tester) async {
    final s = _Server();
    await _openFirst(tester, s);
    await tester.tap(find.byKey(const ValueKey('score-40')));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('Punctual'), findsOneWidget);
    // "2" may still become 25, so it isn't a score yet; 99 snaps to 50.
    final input = find.byKey(const ValueKey('score-input'));
    final next = find.byKey(const ValueKey('rate-next'));
    await tester.enterText(input, '2');
    await tester.pump();
    expect(tester.widget<FilledButton>(next).onPressed, isNull);
    await tester.enterText(input, '99');
    await tester.pumpAndSettle();
    expect(find.text('Submit'), findsOneWidget);
    await tester.tap(next);
    await tester.pumpAndSettle();
    final put = s.sent.singleWhere((r) => r.method == 'PUT');
    expect(put.url.path, '/my-ratings/sessions/3/submission');
    expect(jsonDecode(put.body), {
      'ratee_id': 11,
      'answers': [
        {'question_id': 1, 'points': 40},
        {'question_id': 2, 'points': 50},
      ],
    });
    expect(find.text('2/3'), findsOneWidget);
    // Rated once: it can't be opened again.
    await tester.tap(find.byKey(const ValueKey('ratee-11')));
    await tester.pumpAndSettle();
    expect(find.text('Teamwork'), findsNothing);
  });

  testWidgets("I don't know leaves a question out, but not all", (
    tester,
  ) async {
    final s = _Server();
    await _openFirst(tester, s);
    await tester.tap(find.text("I don't know"));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.tap(find.text("I don't know"));
    await tester.pumpAndSettle();
    final next = find.byKey(const ValueKey('rate-next'));
    expect(tester.widget<FilledButton>(next).onPressed, isNull);
    await tester.enterText(find.byKey(const ValueKey('score-input')), '30');
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();
    final put = s.sent.singleWhere((r) => r.method == 'PUT');
    expect(jsonDecode(put.body)['answers'], [
      {'question_id': 2, 'points': 30},
    ]);
  });

  testWidgets('a refusal keeps the answers; leaving asks first', (
    tester,
  ) async {
    final s = _Server()..refuse = true;
    await _openFirst(tester, s);
    await tester.tap(find.byKey(const ValueKey('score-0')));
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    await tester.enterText(find.byKey(const ValueKey('score-input')), '30');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('rate-next')));
    await tester.pumpAndSettle();
    expect(find.text('Cycle closed'), findsOneWidget);
    expect(find.text('Punctual'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Teamwork'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Leave without submitting?'), findsOneWidget);
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    expect(find.text('1/3'), findsOneWidget);
  });

  testWidgets('the score shows without a rank', (tester) async {
    final s = _Server();
    final ctx = StaffContext(
      api: ApiClient(
        client: MockClient(
          (r) async => r.url.path.endsWith('/standing')
              ? http.Response('{}', 500)
              : s.call(r),
        ),
        baseUrl: 'https://api.test',
        readToken: () async => 'token',
      ),
      profile: null,
      loadAcademicYears: () async => const [],
    );
    await tester.pumpWidget(_app(MyScorePage(ctx: ctx)));
    await tester.pumpAndSettle();
    expect(find.text('Not ranked'), findsOneWidget);
    expect(find.text('+20.3'), findsOneWidget);
  });
}
