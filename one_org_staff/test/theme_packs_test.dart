import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:one_org_staff/app/pack_backdrop.dart';
import 'package:one_org_staff/app/theme.dart';
import 'package:one_org_staff/app/theme_controller.dart';
import 'package:one_org_staff/app/theme_packs.dart';
import 'package:one_org_staff/features/Profile/theme_packs_view.dart';
import 'package:one_org_staff/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, dynamic> frostJson({int version = themePackVersion}) => {
  'version': version,
  'id': 'frost',
  'name': 'Frost',
  'tagline': {'en': 'Snowy peaks', 'ru': 'Снег'},
  'accent': {
    'from': '#7dd3fc',
    'to': '#6366f1',
    'solid': '#0284c7',
    'softBg': '#f0f9ff',
    'softText': '#0369a1',
    'ring': '#38bdf8',
    'border': '#bae6fd',
  },
  'light': {'bg': '#f2f8fd'},
  'dark': {'bg': '#0a1220'},
  'svg': '<svg/>',
  'photos': [
    {'file': 'photo-1', 'title': 'Aurora', 'license': 'Public domain'},
    {'file': 'photo-2', 'title': 'Birches', 'license': 'CC0'},
  ],
};

const catalogJson = {
  'version': themePackVersion,
  'packs': [
    {
      'id': 'frost',
      'name': 'Frost',
      'tagline': {'en': 'Snowy peaks'},
      'swatch': ['#7dd3fc', '#6366f1', '#f2f8fd', '#0a1220'],
      'photos': ['photo-1', 'photo-2'],
    },
    {
      'id': 'BAD ID',
      'name': 'x',
      'swatch': ['#000000', '#ffffff'],
    },
  ],
};

/// Serves the pack files like the web host; counts what was asked.
MockClient packServer(List<String> asked) => MockClient((request) async {
  final path = request.url.path;
  asked.add(path);
  if (path.endsWith('/index.json')) {
    return http.Response(jsonEncode(catalogJson), 200);
  }
  if (path.endsWith('/frost.json')) {
    return http.Response.bytes(utf8.encode(jsonEncode(frostJson())), 200);
  }
  if (path.endsWith('.webp')) return http.Response.bytes([1, 2, 3], 200);
  return http.Response('', 404);
});

void main() {
  late Directory folder;
  late List<String> asked;

  ThemeController controller(SharedPreferences prefs) => ThemeController(
    preferences: prefs,
    packSource: ThemePackSource(
      client: packServer(asked),
      folder: () async => folder,
    ),
  );

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('packs');
    asked = [];
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    if (await folder.exists()) await folder.delete(recursive: true);
  });

  group('pack files', () {
    test('a pack must have the exact shape, colors in hex', () {
      final pack = ThemePack.fromJson(frostJson())!;
      expect(pack.accent.solid, const Color(0xFF0284C7));
      expect(pack.darkBg, const Color(0xFF0A1220));
      expect(pack.photos.map((p) => p.file), ['photo-1', 'photo-2']);
      expect(pack.taglineIn('uz'), 'Snowy peaks');
      expect(pack.json.containsKey('svg'), isFalse);

      expect(ThemePack.fromJson({...frostJson(), 'id': '../x'}), isNull);
      expect(
        ThemePack.fromJson({
          ...frostJson(),
          'accent': {...frostJson()['accent'] as Map, 'solid': 'red'},
        }),
        isNull,
      );
      expect(
        ThemePack.fromJson({
          ...frostJson(),
          'photos': [
            {'file': '../../etc'},
          ],
        }),
        isNull,
      );
    });

    test('the look reads what the web saves', () {
      final look = PackLook.fromJson({
        'colors': 'mine',
        'photo': 2,
        'photoLevel': 7,
        'glass': true,
        'glassLevel': 0,
      });
      expect(look.colors, 'mine');
      expect(look.photoLevel, 2);
      expect(look.veil, 0.4);
      expect(look.cardOpacity, 0.72);
      expect(PackLook.fromJson(look.toJson()).toJson(), look.toJson());
      expect(PackLook.fromJson('junk').photo, 1);
    });

    test('photo URLs carry the pack version', () {
      expect(
        packPhotoUrl('frost', 'photo-1', small: true),
        '${themePacksUrl}frost/photo-1-s.webp?v=$themePackVersion',
      );
    });
  });

  group('controller', () {
    test('installing applies the pack and keeps it for next time', () async {
      final prefs = await SharedPreferences.getInstance();
      final theme = controller(prefs);
      await theme.load();
      await theme.installPack('frost');

      expect(theme.packId, 'frost');
      expect(theme.effectiveAccent.solid, const Color(0xFF0284C7));
      expect(theme.accent.key, kDefaultAccent.key);
      expect(theme.packPhoto!.path, endsWith('theme-packs/frost/photo-1.webp'));
      expect(prefs.getString(ThemeController.activePackPref), 'frost');

      final again = controller(prefs);
      await again.load();
      expect(again.packId, 'frost');
      expect(again.packPhoto, isNotNull);
    });

    test('my colors keep my accent; photo 0 drops the photo', () async {
      final prefs = await SharedPreferences.getInstance();
      final theme = controller(prefs);
      await theme.installPack('frost');
      await theme.setLook(theme.look.copyWith(colors: 'mine', photo: 0));
      expect(theme.effectiveAccent.key, kDefaultAccent.key);
      expect(theme.packPhoto, isNull);
      await theme.setLook(theme.look.copyWith(photo: 2));
      expect(theme.packPhoto!.path, endsWith('photo-2.webp'));
    });

    test('removing deletes the pack and its photos', () async {
      final prefs = await SharedPreferences.getInstance();
      final theme = controller(prefs);
      await theme.installPack('frost');
      await theme.removePack('frost');
      expect(theme.pack, isNull);
      expect(theme.packs, isEmpty);
      expect(prefs.getString(ThemeController.activePackPref), isNull);
      expect(
        Directory('${folder.path}/theme-packs/frost').existsSync(),
        isFalse,
      );
    });

    test('a pack saved by an older version refreshes itself', () async {
      SharedPreferences.setMockInitialValues({
        ThemeController.packsPref: jsonEncode({'frost': frostJson(version: 2)}),
        ThemeController.activePackPref: 'frost',
      });
      final theme = controller(await SharedPreferences.getInstance());
      await theme.load();
      // The refresh downloads and writes files in the background.
      for (var i = 0; i < 100 && theme.pack!.version < themePackVersion; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(asked, contains('/theme-packs/frost.json'));
      expect(theme.pack!.version, themePackVersion);
    });
  });

  test('the theme takes the pack tint and ice glass', () {
    final theme = buildAppTheme(
      accent: kDefaultAccent,
      brightness: Brightness.light,
      darkVariant: kDefaultDarkVariant,
      pack: const PackStyle(background: Color(0xFFF2F8FD), cardOpacity: 0.55),
    );
    expect(theme.scaffoldBackgroundColor, const Color(0xFFF2F8FD));
    expect(theme.extension<AppColors>()!.card.a, closeTo(0.55, 0.01));
    expect(theme.extension<PackStyle>(), isNotNull);
  });

  Widget app(Widget child, {PackStyle? pack}) => MaterialApp(
    theme: buildAppTheme(
      accent: kDefaultAccent,
      brightness: Brightness.light,
      darkVariant: kDefaultDarkVariant,
      pack: pack,
    ),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );

  testWidgets('pages show the pack photo behind them', (tester) async {
    const page = PackBackdrop(child: Scaffold(body: Text('page')));
    await tester.pumpWidget(app(page));
    expect(find.byType(Image), findsNothing);

    await tester.pumpWidget(
      app(
        page,
        pack: PackStyle(
          background: const Color(0xFFF2F8FD),
          photo: MemoryImage(base64Decode(_pixel)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsOneWidget);
    final scaffold = tester.element(find.byType(Scaffold));
    expect(Theme.of(scaffold).scaffoldBackgroundColor, Colors.transparent);
  });

  testWidgets('tapping a theme downloads and applies it', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final theme = controller(prefs);
    await tester.pumpWidget(
      app(
        Scaffold(
          body: SingleChildScrollView(child: ThemePacksView(controller: theme)),
        ),
      ),
    );
    await tester.runAsync(() => pumpEventQueue());
    await tester.pump();
    expect(find.text('Frost'), findsOneWidget);
    expect(find.text('Snowy peaks'), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.byKey(const ValueKey('pack-frost')));
      for (var i = 0; i < 20 && theme.packId == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pump();
    expect(theme.packId, 'frost');
    expect(find.byKey(const ValueKey('pack-glass')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('pack-off')));
    await tester.runAsync(() => pumpEventQueue());
    await tester.pump();
    expect(theme.packId, isNull);
    expect(theme.packs.keys, ['frost']);
  });
}

/// A 1×1 transparent PNG.
const _pixel =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=';
