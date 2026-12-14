import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:one_org_staff/features/drill/drill_alarm.dart';
import 'package:one_org_staff/features/drill/drill_page.dart';
import 'package:one_org_staff/l10n/generated/app_localizations.dart';
import 'package:one_org_staff/shared/api_client.dart';

/// A fake `/drills` API that keeps one drill.
class _Server {
  Map<String, dynamic>? drill;
  bool acked = false;
  final calls = <String>[];

  Future<http.Response> call(http.Request r) async {
    final path = r.url.path;
    calls.add('${r.method} $path');
    if (path == '/drills/active') {
      return http.Response(jsonEncode({'drill': drill, 'acked': acked}), 200);
    }
    if (r.method == 'POST' && path == '/drills') {
      final body = jsonDecode(r.body) as Map;
      drill = {
        'id': 7,
        'sound': body['sound'],
        'message': body['message'],
        'started_by_name': 'Admin',
        'test_user_id': body['test_user_id'],
        'test_user_name': body['test_user_id'] == null ? null : 'Bo Ra',
      };
      return http.Response(jsonEncode({'drill': drill}), 201);
    }
    if (path == '/drills/staff') {
      return http.Response(
        jsonEncode({
          'people': [
            {'user_id': 2, 'full_name': 'Bo Ra', 'has_device': true},
            {'user_id': 3, 'full_name': 'Cy Do', 'has_device': false},
          ],
        }),
        200,
      );
    }
    if (path == '/drills/7/end') {
      drill = null;
      return http.Response('{}', 200);
    }
    if (path == '/drills/7/ack') {
      acked = true;
      return http.Response('{}', 200);
    }
    if (path == '/drills/7/roster') {
      return http.Response(
        jsonEncode({
          'total': 2,
          'safe': 1,
          'people': [
            {'user_id': 2, 'full_name': 'Bo Ra', 'has_device': false},
            {
              'user_id': 3,
              'full_name': 'Cy Do',
              'acked_at': '2026-12-13T09:00:00Z',
            },
          ],
        }),
        200,
      );
    }
    return http.Response('{}', 404);
  }

  DrillApi get api => DrillApi(
    ApiClient(
      client: MockClient(call),
      baseUrl: 'https://api.test',
      readToken: () async => 'token',
    ),
  );
}

Widget _app(Widget child) => MaterialApp(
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
  test('an unknown sound falls back to the long alarm', () {
    expect(drillSoundOf('short'), DrillSound.short);
    expect(drillSoundOf('siren'), DrillSound.long);
    expect(drillSoundOf(null), DrillSound.long);
  });

  testWidgets('admin starts a drill with a sound, sees the roster, ends it', (
    tester,
  ) async {
    final s = _Server();
    await tester.pumpWidget(_app(DrillAdminPage(api: s.api)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('drill-sound-short')));
    await tester.enterText(find.byKey(const ValueKey('drill-message')), 'Go');
    await tester.tap(find.byKey(const ValueKey('drill-start')));
    await tester.pumpAndSettle();
    // Asks first.
    expect(s.calls, isNot(contains('POST /drills')));
    await tester.tap(find.text('Start drill').last);
    await tester.pumpAndSettle();

    expect(s.drill?['sound'], 'short');
    expect(s.drill?['message'], 'Go');
    expect(find.text('1 of 2 safe'), findsOneWidget);
    expect(find.text('No phone that can ring'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('drill-end')));
    await tester.pumpAndSettle();
    expect(s.drill, isNull);
    expect(find.byKey(const ValueKey('drill-start')), findsOneWidget);
    // Stop the poll.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a test drill rings only the picked person', (tester) async {
    final s = _Server();
    await tester.pumpWidget(_app(DrillAdminPage(api: s.api)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('drill-test')));
    await tester.pumpAndSettle();
    expect(s.calls, contains('GET /drills/staff'));

    // Start without a person: asks to pick one.
    await tester.tap(find.byKey(const ValueKey('drill-start')));
    await tester.pumpAndSettle();
    expect(s.calls, isNot(contains('POST /drills')));

    await tester.tap(find.byKey(const ValueKey('drill-test-person')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bo Ra').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drill-start')));
    await tester.pumpAndSettle();
    expect(find.text("Only Bo Ra's phone will ring."), findsOneWidget);
    await tester.tap(find.text('Start drill').last);
    await tester.pumpAndSettle();

    expect(s.drill?['test_user_id'], 2);
    expect(find.text('Test drill · Bo Ra'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets("I'm safe answers, silences and closes the alarm", (
    tester,
  ) async {
    final s = _Server()..drill = {'id': 7, 'sound': 'long', 'message': ''};
    var silenced = false;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => DrillAlarmScreen(
                  api: s.api,
                  drill: Drill.fromJson(s.drill!),
                  silence: () async => silenced = true,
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
    expect(find.text('DRILL'), findsOneWidget);
    expect(
      find.text('School drill. Follow the evacuation plan.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('drill-safe')));
    await tester.pumpAndSettle();
    expect(s.acked, isTrue);
    expect(silenced, isTrue);
    expect(find.text('DRILL'), findsNothing);
  });
}
