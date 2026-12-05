import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:one_org_staff/app/theme.dart';
import 'package:one_org_staff/features/Profile/passkeys_section.dart';
import 'package:one_org_staff/features/auth/data/passkey_service.dart';
import 'package:one_org_staff/features/calendar/calendar_page.dart';
import 'package:one_org_staff/features/landing/application/greeting.dart';
import 'package:one_org_staff/features/landing/application/next_lesson_day.dart';
import 'package:one_org_staff/features/landing/presentation/today_reminder.dart';
import 'package:one_org_staff/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:one_org_staff/app/app.dart';
import 'package:one_org_staff/features/auth/application/auth_controller.dart';

import 'package:one_org_staff/features/auth/domain/auth_repository.dart';

import 'widget_test.dart' show FakeAuthRepository, InMemoryTokenStorage;

/// Signs in by throwing [error], like the HTTP repository does offline.
class _FailingSignIn extends FakeAuthRepository {
  _FailingSignIn(this.error);

  final Object error;

  @override
  Future<String> signIn({
    required String username,
    required String password,
  }) async => throw error;
}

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

void main() {
  setUpAll(() => initializeDateFormatting());

  group('greeting, like the web', () {
    GreetingPick at(
      String today,
      int hour, {
      List<GreetingDay> calendar = const [],
      String? lastVisit,
    }) => pickGreeting(
      now: DateTime.parse('${today}T${hour.toString().padLeft(2, '0')}:00'),
      today: today,
      userKey: '7',
      calendar: calendar,
      lastVisit: lastVisit,
    );

    test('time of day', () {
      expect(at('2026-12-03', 7).key, 'early');
      expect(at('2026-12-03', 10).key, 'morning');
      expect(at('2026-12-03', 13).key, 'lunch');
      expect(at('2026-12-03', 19).key, 'evening');
      expect(at('2026-12-03', 23).key, 'late');
      expect(at('2026-12-06', 10).key, 'sunday');
    });

    test('dated days and the calendar win', () {
      expect(at('2027-03-21', 10).key, 'navruz');
      expect(
        at(
          '2026-12-03',
          10,
          calendar: const [
            GreetingDay(
              source: 'holiday',
              startDate: '2026-12-01',
              endDate: '2026-12-05',
              title: 'Winter break',
            ),
          ],
        ).key,
        'holiday',
      );
      expect(
        at(
          '2027-03-10',
          10,
          calendar: const [
            GreetingDay(
              source: 'holiday',
              startDate: '2027-03-10',
              title: 'Ramazon hayiti',
            ),
          ],
        ).key,
        'eid',
      );
      expect(
        at(
          '2026-12-03',
          10,
          calendar: const [
            GreetingDay(
              source: 'exam_period',
              startDate: '2026-12-01',
              endDate: '2026-12-10',
            ),
          ],
        ).key,
        'exams',
      );
      expect(at('2026-12-03', 10, lastVisit: '2026-11-01').key, 'longTime');
    });

    test('welcome back only the first time after a holiday', () {
      const holiday = [
        GreetingDay(
          source: 'holiday',
          startDate: '2026-11-30',
          endDate: '2026-12-01',
        ),
      ];
      expect(
        at('2026-12-02', 10, calendar: holiday, lastVisit: '2026-11-28').key,
        'welcomeBack',
      );
      expect(
        at('2026-12-02', 10, calendar: holiday, lastVisit: '2026-12-02').key,
        isNot('welcomeBack'),
      );
    });

    test('text in each language, with or without a name', () {
      final pick = at('2027-03-21', 10);
      expect(greetingText(pick, 'en', 'Aziza'), 'Happy Navruz, Aziza');
      expect(greetingText(pick, 'en', ''), 'Happy Navruz');
      expect(greetingText(pick, 'ru', 'Aziza'), contains('Aziza'));
      expect(greetingText(pick, 'uz', 'Aziza'), contains('Aziza'));
    });
  });

  group('today reminder', () {
    test('once a day per user and branch', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      TodayReminder.enabled = true;
      addTearDown(() => TodayReminder.enabled = false);
      final reminder = TodayReminder(preferences: prefs);
      expect(await reminder.claim(1, 2, '2026-12-04'), isTrue);
      expect(await reminder.claim(1, 2, '2026-12-04'), isFalse);
      expect(await reminder.claim(1, 3, '2026-12-04'), isTrue);
      expect(await reminder.claim(1, 2, '2026-12-05'), isTrue);
    });

    test('leaves out cancelled, drafts and finished tasks', () {
      CalendarItem item(Map<String, dynamic> raw) =>
          CalendarItem({'title': 'x', 'start_date': '2026-12-04', ...raw});
      expect(isLiveCalendarItem(item({'source': 'event'})), isTrue);
      expect(
        isLiveCalendarItem(item({'source': 'event', 'status': 'cancelled'})),
        isFalse,
      );
      expect(
        isLiveCalendarItem(
          item({
            'source': 'task',
            'task': {'my_status': 'done'},
          }),
        ),
        isFalse,
      );
    });

    for (final lang in ['en', 'ru', 'uz']) {
      testWidgets('sheet lists lessons and events on a small phone ($lang)', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        var opened = false;
        await tester.pumpWidget(
          _app(
            TodayReminderSheet(
              day: DateTime(2026, 12, 4),
              greeting: 'Good morning, Aziza',
              greetingIcon: Icons.wb_sunny_rounded,
              plan: TodayPlan(
                lessons: const [
                  TodayItem(
                    start: '08:30',
                    end: '09:15',
                    classLabel: '9B',
                    subject: 'Mathematics',
                    room: '204',
                  ),
                ],
                events: [
                  CalendarItem({
                    'source': 'holiday',
                    'title': 'Winter break',
                    'start_date': '2026-12-04',
                    'end_date': '2026-12-08',
                  }),
                  CalendarItem({
                    'source': 'event',
                    'category': 'parent_meeting',
                    'title': 'Parents meeting',
                    'start_date': '2026-12-04',
                    'all_day': false,
                    'start_time': '15:00:00',
                    'end_time': '16:00:00',
                  }),
                ],
              ),
              onOpenSchedule: () => opened = true,
            ),
            lang: lang,
          ),
        );
        await tester.pumpAndSettle();
        final l = lookupAppLocalizations(Locale(lang));
        expect(tester.takeException(), isNull);
        expect(find.text('Good morning, Aziza'), findsOneWidget);
        expect(find.text('Mathematics'), findsOneWidget);
        expect(find.text('Parents meeting'), findsOneWidget);
        expect(find.text('15:00'), findsOneWidget);
        expect(find.text(l.todayThings(3)), findsOneWidget);
        await tester.tap(find.text(l.todayOpenSchedule));
        expect(opened, isTrue);
      });
    }
  });

  group('passkeys in Profile', () {
    testWidgets('lists, adds, renames and removes', (tester) async {
      final keys = [
        StaffPasskey(
          id: '1',
          name: 'iPhone',
          synced: true,
          lastUsedAt: DateTime(2026, 12, 1),
        ),
      ];
      final calls = <String>[];
      await tester.pumpWidget(
        _app(
          SingleChildScrollView(
            child: PasskeysSection(
              passkeys: ProfilePasskeys(
                list: () async => List.of(keys),
                add: () async {
                  calls.add('add');
                  keys.add(const StaffPasskey(id: '2', name: 'Pixel'));
                },
                rename: (id, name) async {
                  calls.add('rename $id $name');
                  keys[0] = StaffPasskey(id: id, name: name);
                },
                remove: (id) async {
                  calls.add('remove $id');
                  keys.removeWhere((k) => k.id == id);
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('iPhone'), findsOneWidget);
      expect(find.text('Synced · Used 1 Dec 2026'), findsOneWidget);

      await tester.tap(find.text('Add a passkey'));
      await tester.pumpAndSettle();
      expect(find.text('Pixel'), findsOneWidget);
      expect(find.textContaining('Never used'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.more_vert_rounded).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rename'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Work phone');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Work phone'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.more_vert_rounded).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
      await tester.pumpAndSettle();
      expect(find.text('Pixel'), findsNothing);
      expect(calls, ['add', 'rename 1 Work phone', 'remove 2']);
    });

    testWidgets('closing the system sheet says nothing', (tester) async {
      await tester.pumpWidget(
        _app(
          PasskeysSection(
            passkeys: ProfilePasskeys(
              list: () async => const [],
              add: () async => throw PasskeyCancelled(),
              rename: (_, _) async {},
              remove: (_) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No passkeys yet.'), findsOneWidget);
      await tester.tap(find.text('Add a passkey'));
      await tester.pumpAndSettle();
      expect(
        find.text("Couldn't add the passkey. Try again later."),
        findsNothing,
      );
    });
  });

  group('login passkey button', () {
    for (final setUp in [false, true]) {
      testWidgets(setUp ? 'shows once set up here' : 'hidden until set up', (
        tester,
      ) async {
        SharedPreferences.setMockInitialValues({'passkey_on_device': setUp});
        final controller = AuthController(
          authRepository: FakeAuthRepository(),
          tokenStorage: InMemoryTokenStorage(),
          passkeys: PasskeyService(
            client: MockClient((_) async => http.Response('{}', 200)),
            baseUrl: 'https://example.test',
          ),
        );
        await tester.pumpWidget(OneOrgStaffApp(controller: controller));
        await tester.pumpAndSettle();
        expect(find.text('Sign in to OneOrg'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('login-passkey')),
          setUp ? findsOneWidget : findsNothing,
        );
      });
    }
  });

  group('login errors', () {
    Future<void> signIn(WidgetTester tester, Object error) async {
      SharedPreferences.setMockInitialValues({});
      final controller = AuthController(
        authRepository: _FailingSignIn(error),
        tokenStorage: InMemoryTokenStorage(),
      );
      await tester.pumpWidget(OneOrgStaffApp(controller: controller));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('login-username')),
        'bobur',
      );
      await tester.enterText(
        find.byKey(const ValueKey('login-password')),
        'secret123',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();
    }

    testWidgets('offline says so', (tester) async {
      await signIn(tester, http.ClientException('Failed host lookup'));
      expect(
        find.text(
          'No internet connection. Check your connection and try again.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a wrong password still shows the server message', (
      tester,
    ) async {
      await signIn(tester, const AuthFailure('Invalid username or password'));
      expect(find.text('Invalid username or password'), findsOneWidget);
      expect(find.textContaining('No internet'), findsNothing);
    });
  });
}
