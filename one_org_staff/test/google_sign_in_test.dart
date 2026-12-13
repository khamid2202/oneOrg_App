import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:one_org_staff/app/theme.dart';
import 'package:one_org_staff/features/Profile/google_link_section.dart';
import 'package:one_org_staff/features/auth/application/auth_controller.dart';
import 'package:one_org_staff/features/auth/data/google_auth_service.dart';
import 'package:one_org_staff/features/auth/presentation/login_page.dart';
import 'package:one_org_staff/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'widget_test.dart' show FakeAuthRepository, InMemoryTokenStorage;

Widget _app(Widget home, {String lang = 'en'}) => MaterialApp(
  theme: buildAppTheme(
    accent: kDefaultAccent,
    brightness: Brightness.light,
    darkVariant: kDefaultDarkVariant,
  ),
  locale: Locale(lang),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: home),
);

/// A fake server for the Google endpoints, recording what it was sent.
class _Server {
  final requests = <http.Request>[];
  bool linked = false;
  int signInStatus = 200;

  http.Client get client => MockClient((request) async {
    requests.add(request);
    final path = request.url.path;
    if (path == '/auth/google') {
      return signInStatus == 200
          ? http.Response(
              jsonEncode({
                'user': {'token': 'google-session'},
              }),
              200,
            )
          : http.Response(
              jsonEncode({'message': 'No OneOrg account is linked'}),
              signInStatus,
            );
    }
    if (path == '/auth/account/sign-in-methods') {
      return http.Response(
        jsonEncode({
          'ok': true,
          'result': {
            'google': linked
                ? {'linked': true, 'email': 'aziza@dombit.uz'}
                : {'linked': false},
          },
        }),
        200,
      );
    }
    if (path == '/auth/account/google') {
      if (request.method == 'POST') {
        linked = true;
        return http.Response(jsonEncode({'ok': true}), 200);
      }
      if (request.method == 'DELETE') {
        linked = false;
        return http.Response(jsonEncode({'ok': true}), 200);
      }
    }
    return http.Response('', 404);
  });
}

GoogleAuthService _service(_Server server, {GoogleIdTokenSource? idToken}) =>
    GoogleAuthService(
      client: server.client,
      baseUrl: 'https://example.test/',
      idToken: idToken ?? () async => 'google-id-token',
    );

void main() {
  group('config', () {
    test('needs the server ID, and on iOS the iOS ID too', () {
      const none = GoogleSignInConfig(serverClientId: '');
      const android = GoogleSignInConfig(serverClientId: 'web.apps');
      const both = GoogleSignInConfig(
        serverClientId: 'web.apps',
        iosClientId: 'ios.apps',
      );
      expect(none.isConfiguredFor(TargetPlatform.android), isFalse);
      expect(android.isConfiguredFor(TargetPlatform.android), isTrue);
      expect(android.isConfiguredFor(TargetPlatform.iOS), isFalse);
      expect(both.isConfiguredFor(TargetPlatform.iOS), isTrue);
      expect(both.isConfiguredFor(TargetPlatform.macOS), isFalse);
    });

    test('Android is on; iOS waits for its own client', () {
      final config = GoogleSignInConfig.fromEnvironment();
      expect(config.isConfiguredFor(TargetPlatform.android), isTrue);
      expect(config.isConfiguredFor(TargetPlatform.iOS), isFalse);
    });
  });

  group('service', () {
    test('signs in with the ID token as a bearer session', () async {
      final server = _Server();
      final token = await _service(server).signIn();
      expect(token, 'google-session');
      final sent = server.requests.single;
      expect(sent.url.toString(), 'https://example.test/auth/google');
      expect(jsonDecode(sent.body), {
        'credential': 'google-id-token',
        'uses_bearer_token': true,
      });
    });

    test('a Google account nobody linked is GoogleNotLinked', () async {
      final server = _Server()..signInStatus = 401;
      await expectLater(
        _service(server).signIn(),
        throwsA(isA<GoogleNotLinked>()),
      );
    });

    test('links, reads and unlinks with the session token', () async {
      final server = _Server();
      final google = _service(server);
      expect(await google.linked('t'), isNull);
      await google.link('t');
      expect((await google.linked('t'))?.email, 'aziza@dombit.uz');
      await google.unlink('t');
      expect(await google.linked('t'), isNull);
      expect(server.requests.map((r) => r.headers['Authorization']).toSet(), {
        'Bearer t',
      });
      final post = server.requests.firstWhere((r) => r.method == 'POST');
      expect(jsonDecode(post.body), {'credential': 'google-id-token'});
    });
  });

  group('controller', () {
    test('a Google sign-in saves the session', () async {
      final storage = InMemoryTokenStorage();
      final c = AuthController(
        authRepository: FakeAuthRepository(),
        tokenStorage: storage,
        google: _service(_Server()),
      );
      expect(await c.signInWithGoogle(), isTrue);
      expect(c.status, AuthStatus.authenticated);
      expect(await storage.readToken(), 'google-session');
    });

    test('closing the picker is not an error', () async {
      final c = AuthController(
        authRepository: FakeAuthRepository(),
        tokenStorage: InMemoryTokenStorage(),
        google: _service(
          _Server(),
          idToken: () async => throw GoogleCancelled(),
        ),
      );
      expect(await c.signInWithGoogle(), isFalse);
      expect(c.errorMessage, isNull);
      expect(c.googleNotLinked, isFalse);
    });
  });

  group('login button', () {
    testWidgets('hidden without Google', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final c = AuthController(
        authRepository: FakeAuthRepository(),
        tokenStorage: InMemoryTokenStorage(),
      );
      await tester.pumpWidget(_app(LoginPage(controller: c)));
      expect(find.byKey(const ValueKey('login-google')), findsNothing);
      expect(find.text('or'), findsNothing);
    });

    for (final lang in ['en', 'uz', 'ru']) {
      testWidgets('not linked says how to link ($lang)', (tester) async {
        tester.view.physicalSize = const Size(360, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        SharedPreferences.setMockInitialValues({});
        final c = AuthController(
          authRepository: FakeAuthRepository(),
          tokenStorage: InMemoryTokenStorage(),
          google: _service(_Server()..signInStatus = 401),
        );
        await tester.pumpWidget(
          _app(
            ListenableBuilder(
              listenable: c,
              builder: (_, _) => LoginPage(controller: c),
            ),
            lang: lang,
          ),
        );
        final l = lookupAppLocalizations(Locale(lang));
        await tester.tap(find.byKey(const ValueKey('login-google')));
        await tester.pumpAndSettle();
        expect(find.text(l.googleSignIn), findsOneWidget);
        expect(find.text(l.loginGoogleNotLinked), findsOneWidget);
        expect(c.status, isNot(AuthStatus.authenticated));
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Profile → Security', () {
    testWidgets('link, then remove after asking', (tester) async {
      final server = _Server();
      final google = _service(server);
      await tester.pumpWidget(
        _app(
          GoogleLinkSection(
            google: ProfileGoogle(
              linked: () => google.linked('t'),
              link: () => google.link('t'),
              unlink: () => google.unlink('t'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Sign in with your Google account instead of a password.'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('google-link')));
      await tester.pumpAndSettle();
      expect(find.text('aziza@dombit.uz'), findsOneWidget);
      expect(server.linked, isTrue);

      await tester.tap(find.byKey(const ValueKey('google-unlink')));
      await tester.pumpAndSettle();
      expect(find.text('Remove Google sign-in?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await tester.pumpAndSettle();
      expect(server.linked, isFalse);
      expect(find.byKey(const ValueKey('google-link')), findsOneWidget);
    });
  });
}
