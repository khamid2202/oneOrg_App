import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:one_org_staff/app/theme.dart';
import 'package:one_org_staff/app/theme_controller.dart';
import 'package:one_org_staff/app/theme_packs.dart';
import 'package:one_org_staff/features/Profile/theme_packs_section.dart';
import 'package:one_org_staff/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The shape of a real pack (`/theme-packs/dino.json`), trimmed.
Map<String, Object> _pack(String id) => {
  'version': 4,
  'id': id,
  'name': 'Dino Land',
  'tagline': {'en': 'Volcanoes and palms', 'ru': 'Вулканы', 'uz': 'Vulqonlar'},
  'accent': {
    'from': '#84cc16',
    'to': '#f97316',
    'solid': '#4d7c0f',
    'softBg': '#f7fee7',
    'softText': '#3f6212',
    'ring': '#84cc16',
    'border': '#d9f99d',
  },
  'light': {'bg': '#f7fdf0', 'motif': '#65a30d', 'motifOpacity': 0.14},
  'dark': {'bg': '#0c1206', 'motif': '#bef264', 'motifOpacity': 0.08},
  'svg':
      "<svg xmlns='http://www.w3.org/2000/svg' width='40' height='40' "
      "viewBox='0 0 40 40'><g fill='{c}'><circle cx='20' cy='20' r='6'/></g>"
      '</svg>',
  'art':
      "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 20 12'>"
      "<path d='M0 12h20v-2H0Z' fill='#65a30d'/></svg>",
  'photos': [
    {'file': 'photo-1', 'title': 'Jungle', 'license': 'CC0'},
  ],
};

ThemePackSource _source(List<String> calls) => ThemePackSource(
  client: MockClient((request) async {
    final path = request.url.path;
    calls.add(path);
    if (path.endsWith('index.json')) {
      return http.Response(
        jsonEncode({
          'packs': [
            {
              'id': 'dino',
              'name': 'Dino Land',
              'tagline': {'en': 'Volcanoes and palms'},
              'swatch': ['#84cc16', '#f97316', '#f7fdf0', '#0c1206'],
              'photos': ['photo-1'],
              'bytes': 4096,
            },
            {
              'id': 'bad',
              'name': 'Bad',
              'swatch': ['red'],
            },
          ],
        }),
        200,
      );
    }
    if (path.endsWith('dino.json')) {
      return http.Response.bytes(utf8.encode(jsonEncode(_pack('dino'))), 200);
    }
    if (path.endsWith('.webp')) {
      return http.Response.bytes(const [1, 2, 3], 200);
    }
    return http.Response('', 404);
  }),
);

void main() {
  group('pack format', () {
    test('reads a pack and refuses anything off-shape', () {
      final pack = ThemePack.fromJson(_pack('dino'))!;
      expect(pack.accent.solid, const Color(0xFF4D7C0F));
      expect(pack.shade(Brightness.dark).bg, const Color(0xFF0C1206));
      expect(pack.photos.single.file, 'photo-1');
      expect(pack.taglineIn('ru'), 'Вулканы');
      expect(pack.taglineIn('de'), 'Volcanoes and palms');

      expect(ThemePack.fromJson({..._pack('dino'), 'id': '../x'}), isNull);
      expect(
        ThemePack.fromJson({
          ..._pack('dino'),
          'light': {'bg': 'red', 'motif': '#000000'},
        }),
        isNull,
      );
    });

    test('options keep the web names and fall back per field', () {
      final o = PackOptions.fromJson({
        'pattern': false,
        'strength': 7,
        'colors': 'mine',
        'photo': 2,
      });
      expect(o.pattern, isFalse);
      expect(o.strength, 1);
      expect(o.ownColors, isTrue);
      expect(o.photo, 2);
      expect(PackOptions.fromJson(o.toJson()).toJson(), o.toJson());
    });
  });

  group('ThemeController packs', () {
    test('install, apply, colours, remove — and it all persists', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final calls = <String>[];
      final c = ThemeController(preferences: prefs, packSource: _source(calls));
      await c.load();

      await c.installPack('dino');
      expect(c.activePack?.id, 'dino');
      expect(c.effectiveAccent.solid, const Color(0xFF4D7C0F));
      expect(c.packLook?.photo, isNotNull);
      expect(calls.where((p) => p.endsWith('photo-1.webp')), hasLength(1));

      // A fresh start reads it all back without the network.
      final again = ThemeController(
        preferences: prefs,
        packSource: _source(calls),
      );
      calls.clear();
      await again.load();
      expect(again.activePack?.id, 'dino');
      expect(again.packLook?.photo, isNotNull);
      expect(calls, isEmpty);

      // Picking a colour under a pack switches to "Mine".
      await c.setAccent(accentForKey('cyan'));
      expect(c.packOptions.ownColors, isTrue);
      expect(c.effectiveAccent.key, 'cyan');

      await c.removePack('dino');
      expect(c.activePack, isNull);
      expect(c.packs, isEmpty);
      expect(prefs.getString(ThemeController.activePackPref), isNull);
    });

    test('a failed download leaves things as they were', () async {
      SharedPreferences.setMockInitialValues({});
      final c = ThemeController(
        preferences: await SharedPreferences.getInstance(),
        packSource: ThemePackSource(
          client: MockClient((_) async => http.Response('', 500)),
        ),
      );
      await c.load();
      await expectLater(c.installPack('dino'), throwsException);
      expect(c.activePack, isNull);
    });
  });

  group('looks', () {
    testWidgets('theme under a pack: see-through pages, glass cards', (
      tester,
    ) async {
      final look = PackLook(
        pack: ThemePack.fromJson(_pack('dino'))!,
        options: const PackOptions(glassLevel: 2),
      );
      final theme = buildAppTheme(
        accent: look.pack.accent,
        brightness: Brightness.light,
        darkVariant: kDefaultDarkVariant,
        pack: look,
      );
      final colors = theme.extension<AppColors>()!;
      expect(theme.scaffoldBackgroundColor, Colors.transparent);
      expect(colors.hasBackdrop, isTrue);
      expect(colors.page, const Color(0xFFF7FDF0));
      expect(colors.card.a, closeTo(0.62, 0.01));

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(body: Text('page')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PackBackdrop), findsOneWidget);
      expect(find.text('page'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    for (final lang in ['en', 'ru', 'uz']) {
      testWidgets('Themes lists packs and applies one on tap ($lang)', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(360, 1400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        SharedPreferences.setMockInitialValues({});
        final c = ThemeController(
          preferences: await SharedPreferences.getInstance(),
          packSource: _source([]),
        );
        await c.load();
        await tester.pumpWidget(
          MaterialApp(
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
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: ThemePacksSection(controller: c),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();
        expect(find.text('Dino Land'), findsOneWidget);
        expect(find.byKey(const ValueKey('pack-bad')), findsNothing);

        await tester.tap(find.byKey(const ValueKey('pack-dino')));
        await tester.pump();
        await tester.pump();
        expect(c.activePack?.id, 'dino');
        final l = lookupAppLocalizations(Locale(lang));
        expect(find.text(l.packPattern), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.byKey(const ValueKey('pack-off')));
        await tester.pump();
        expect(c.activePack, isNull);
        expect(c.packs.keys, ['dino']);
      });
    }
  });
}
