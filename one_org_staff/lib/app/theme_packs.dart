import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import 'theme.dart';

/// Theme packs, as on the web (Settings → Themes): an accent palette, a page
/// tint and free photos (public domain / CC0), downloaded on tap from the web
/// app's `/theme-packs/` and kept on the phone until removed.
const themePacksUrl = 'https://oneorg.uz/theme-packs/';

/// Bump with the web's `PACK_VERSION`: photo URLs carry it, and packs kept
/// from an older version refresh themselves.
const themePackVersion = 4;

final _packId = RegExp(r'^[a-z0-9-]{1,40}$');
final _hex = RegExp(r'^#[0-9a-fA-F]{6}$');
final _photoFile = RegExp(r'^photo-\d{1,2}$');

Color _color(String hex) =>
    Color(int.parse('FF${hex.substring(1)}', radix: 16));

String _tagline(Map? tagline, String language) =>
    (tagline?[language] ?? tagline?['en'] ?? '').toString();

/// The URL of one of a pack's photos; [small] is the ~480 px preview.
String packPhotoUrl(String id, String file, {bool small = false}) =>
    '$themePacksUrl$id/$file${small ? '-s' : ''}.webp?v=$themePackVersion';

@immutable
class PackPhoto {
  const PackPhoto({required this.file, this.title = '', this.license = ''});

  final String file;
  final String title;
  final String license;

  Map<String, dynamic> toJson() => {
    'file': file,
    'title': title,
    'license': license,
  };
}

/// A pack in the catalog (`index.json`): enough to show its card.
@immutable
class PackSummary {
  const PackSummary({
    required this.id,
    required this.name,
    required this.tagline,
    required this.swatch,
    required this.photos,
  });

  final String id;
  final String name;
  final Map? tagline;
  final List<Color> swatch;
  final List<String> photos;

  String taglineIn(String language) => _tagline(tagline, language);

  static PackSummary? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final swatch = json['swatch'];
    if (id is! String || !_packId.hasMatch(id)) return null;
    if (swatch is! List || swatch.length < 2) return null;
    if (!swatch.every((c) => c is String && _hex.hasMatch(c))) return null;
    return PackSummary(
      id: id,
      name: (json['name'] ?? id).toString(),
      tagline: json['tagline'] is Map ? json['tagline'] as Map : null,
      swatch: [for (final c in swatch) _color(c as String)],
      photos: [
        if (json['photos'] is List)
          for (final f in json['photos'] as List)
            if (f is String && _photoFile.hasMatch(f)) f,
      ],
    );
  }
}

/// A downloaded pack (`<id>.json`).
@immutable
class ThemePack {
  const ThemePack({
    required this.id,
    required this.name,
    required this.version,
    required this.accent,
    required this.lightBg,
    required this.darkBg,
    this.tagline,
    this.photos = const [],
    required this.json,
  });

  final String id;
  final String name;
  final int version;
  final Map? tagline;
  final AppAccent accent;
  final Color lightBg;
  final Color darkBg;
  final List<PackPhoto> photos;

  /// What is kept on the phone (the web's pack JSON, minus drawings).
  final Map<String, dynamic> json;

  String taglineIn(String language) => _tagline(tagline, language);

  PackSummary get summary => PackSummary(
    id: id,
    name: name,
    tagline: tagline,
    swatch: [accent.from, accent.to],
    photos: [for (final p in photos) p.file],
  );

  /// Null unless [json] is exactly the pack shape (colors must be hex).
  static ThemePack? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final name = json['name'];
    final accent = json['accent'];
    final light = json['light'];
    final dark = json['dark'];
    if (id is! String || !_packId.hasMatch(id) || name is! String) return null;
    if (accent is! Map || light is! Map || dark is! Map) return null;
    const keys = [
      'from',
      'to',
      'solid',
      'softBg',
      'softText',
      'ring',
      'border',
    ];
    bool hex(Object? v) => v is String && _hex.hasMatch(v);
    if (!keys.every((k) => hex(accent[k]))) return null;
    if (!hex(light['bg']) || !hex(dark['bg'])) return null;
    final photos = json['photos'];
    if (photos != null &&
        (photos is! List ||
            !photos.every(
              (p) =>
                  p is Map &&
                  p['file'] is String &&
                  _photoFile.hasMatch(p['file'] as String),
            ))) {
      return null;
    }
    Color c(String k) => _color(accent[k] as String);
    return ThemePack(
      id: id,
      name: name,
      version: (json['version'] as num?)?.toInt() ?? 1,
      tagline: json['tagline'] is Map ? json['tagline'] as Map : null,
      accent: AppAccent(
        key: 'pack:$id',
        label: name,
        from: c('from'),
        to: c('to'),
        solid: c('solid'),
        softBg: c('softBg'),
        softText: c('softText'),
        ring: c('ring'),
        border: c('border'),
      ),
      lightBg: _color(light['bg'] as String),
      darkBg: _color(dark['bg'] as String),
      photos: [
        for (final p in (photos as List?) ?? const [])
          PackPhoto(
            file: p['file'] as String,
            title: (p['title'] ?? '').toString(),
            license: (p['license'] ?? '').toString(),
          ),
      ],
      json: {
        for (final e in json.entries)
          if (e.key != 'svg' && e.key != 'art') e.key.toString(): e.value,
      },
    );
  }
}

/// How an applied pack is shown, the web's `system_theme_look`.
@immutable
class PackLook {
  const PackLook({
    this.colors = 'pack',
    this.photo = 1,
    this.photoLevel = 1,
    this.glass = false,
    this.glassLevel = 1,
  });

  /// `pack`: the pack's accent; `mine`: keep your own.
  final String colors;

  /// Which photo is the page background (1-based); 0 for none.
  final int photo;

  /// How much of the photo shows: 0 soft, 1 mid, 2 bold.
  final int photoLevel;

  /// Ice glass: see-through cards and bars.
  final bool glass;
  final int glassLevel;

  /// The veil over the photo, per [photoLevel] (the web's `PHOTO_VEIL`).
  double get veil => const [0.8, 0.62, 0.4][photoLevel.clamp(0, 2)];

  /// Card opacity per [glassLevel] (the web's `GLASS`).
  double get cardOpacity => const [0.72, 0.55, 0.38][glassLevel.clamp(0, 2)];

  PackLook copyWith({
    String? colors,
    int? photo,
    int? photoLevel,
    bool? glass,
    int? glassLevel,
  }) => PackLook(
    colors: colors ?? this.colors,
    photo: photo ?? this.photo,
    photoLevel: photoLevel ?? this.photoLevel,
    glass: glass ?? this.glass,
    glassLevel: glassLevel ?? this.glassLevel,
  );

  Map<String, dynamic> toJson() => {
    'colors': colors,
    'photo': photo,
    'photoLevel': photoLevel,
    'glass': glass,
    'glassLevel': glassLevel,
  };

  factory PackLook.fromJson(Object? json) {
    if (json is! Map) return const PackLook();
    int level(Object? v, int fallback) =>
        v is num ? v.toInt().clamp(0, 2) : fallback;
    return PackLook(
      colors: json['colors'] == 'mine' ? 'mine' : 'pack',
      photo: json['photo'] is num ? (json['photo'] as num).toInt() : 1,
      photoLevel: level(json['photoLevel'], 1),
      glass: json['glass'] == true,
      glassLevel: level(json['glassLevel'], 1),
    );
  }
}

/// Downloads packs and keeps their photos in the app's files.
class ThemePackSource {
  ThemePackSource({http.Client? client, Future<Directory> Function()? folder})
    : _client = client ?? http.Client(),
      _folder = folder ?? getApplicationSupportDirectory;

  final http.Client _client;
  final Future<Directory> Function() _folder;

  Future<Object?> _json(String url) async {
    final res = await _client.get(Uri.parse(url));
    if (res.statusCode != 200) {
      throw HttpException('HTTP ${res.statusCode}', uri: Uri.parse(url));
    }
    return jsonDecode(utf8.decode(res.bodyBytes));
  }

  Future<List<PackSummary>> catalog() async {
    final data = await _json('${themePacksUrl}index.json');
    final packs = data is Map ? data['packs'] : null;
    return [
      if (packs is List)
        for (final p in packs) ?PackSummary.fromJson(p),
    ];
  }

  /// The pack and its photos, saved for offline use.
  Future<ThemePack> download(String id) async {
    if (!_packId.hasMatch(id)) throw ArgumentError.value(id, 'id');
    final pack = ThemePack.fromJson(await _json('$themePacksUrl$id.json'));
    if (pack == null || pack.id != id) {
      throw const FormatException('Not a theme pack');
    }
    final dir = await _packDir(id);
    for (final photo in pack.photos) {
      final res = await _client.get(Uri.parse(packPhotoUrl(id, photo.file)));
      if (res.statusCode != 200) continue;
      await File('${dir.path}/${photo.file}.webp').writeAsBytes(res.bodyBytes);
    }
    return pack;
  }

  Future<Directory> _packDir(String id) async {
    final dir = Directory('${(await _folder()).path}/theme-packs/$id');
    await dir.create(recursive: true);
    return dir;
  }

  /// The saved photo, or null when it couldn't be downloaded.
  Future<File?> photoFile(String id, String file) async {
    try {
      final f = File('${(await _folder()).path}/theme-packs/$id/$file.webp');
      return await f.exists() ? f : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> forget(String id) async {
    try {
      final dir = Directory('${(await _folder()).path}/theme-packs/$id');
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (_) {}
  }
}
