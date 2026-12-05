import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:http/http.dart' as http;

import 'theme.dart';

/// Theme packs, the web's Settings → Preferences → Themes: an optional
/// palette, a scattered pattern, a corner picture and a few free photos,
/// downloaded from the web app on demand (`/theme-packs/`, see the web's
/// `ThemeContext.jsx`) and kept on this phone until removed.
const themePacksUrl = 'https://oneorg.uz/theme-packs/';

final _hex = RegExp(r'^#[0-9a-fA-F]{6}$');
final _packId = RegExp(r'^[a-z0-9-]{1,40}$');

Color? _color(Object? value) {
  if (value is! String || !_hex.hasMatch(value)) return null;
  return Color(int.parse(value.substring(1), radix: 16) | 0xFF000000);
}

String _taglineIn(Map<String, String> tagline, String language) =>
    tagline[language] ?? tagline['en'] ?? '';

Map<String, String> _tagline(Object? raw) => {
  if (raw is Map)
    for (final e in raw.entries)
      if (e.value is String) '${e.key}': e.value as String,
};

/// One shade of a pack: the page colour and the pattern's colour.
class PackShade {
  const PackShade({
    required this.bg,
    required this.motif,
    required this.motifOpacity,
  });

  final Color bg;
  final Color motif;
  final double motifOpacity;

  static PackShade? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final bg = _color(raw['bg']);
    final motif = _color(raw['motif']);
    if (bg == null || motif == null) return null;
    final opacity = raw['motifOpacity'];
    return PackShade(
      bg: bg,
      motif: motif,
      motifOpacity: opacity is num ? opacity.toDouble() : 0.12,
    );
  }
}

class PackPhoto {
  const PackPhoto({required this.file, this.title = '', this.license = ''});

  final String file;
  final String title;
  final String license;
}

/// A downloaded pack (`/theme-packs/<id>.json`).
class ThemePack {
  const ThemePack({
    required this.id,
    required this.name,
    required this.tagline,
    required this.accent,
    required this.light,
    required this.dark,
    required this.svg,
    this.art,
    this.photos = const [],
    required this.raw,
  });

  final String id;
  final String name;
  final Map<String, String> tagline;
  final AppAccent accent;
  final PackShade light;
  final PackShade dark;

  /// The pattern tile; `{c}` is its colour.
  final String svg;

  /// The corner picture.
  final String? art;
  final List<PackPhoto> photos;

  /// As downloaded, for keeping it on the phone.
  final Map<String, dynamic> raw;

  PackShade shade(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  String taglineIn(String language) => _taglineIn(tagline, language);

  /// Null unless [raw] is exactly a pack: colours must be hex, like the web
  /// checks, since this comes from the network.
  static ThemePack? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final json = raw.cast<String, dynamic>();
    final id = json['id'];
    final name = json['name'];
    final svg = json['svg'];
    final a = json['accent'];
    if (id is! String || !_packId.hasMatch(id)) return null;
    if (name is! String || svg is! String || a is! Map) return null;
    final from = _color(a['from']);
    final to = _color(a['to']);
    final solid = _color(a['solid']);
    final softBg = _color(a['softBg']);
    final softText = _color(a['softText']);
    final ring = _color(a['ring']);
    final border = _color(a['border']);
    final light = PackShade.fromJson(json['light']);
    final dark = PackShade.fromJson(json['dark']);
    if ([
      from,
      to,
      solid,
      softBg,
      softText,
      ring,
      border,
      light,
      dark,
    ].contains(null)) {
      return null;
    }
    return ThemePack(
      id: id,
      name: name,
      tagline: _tagline(json['tagline']),
      accent: AppAccent(
        key: 'pack:$id',
        label: name,
        from: from!,
        to: to!,
        solid: solid!,
        softBg: softBg!,
        softText: softText!,
        ring: ring!,
        border: border!,
      ),
      light: light!,
      dark: dark!,
      svg: svg,
      art: json['art'] is String ? json['art'] as String : null,
      photos: [
        for (final p in json['photos'] as List? ?? const [])
          if (p is Map && p['file'] is String && _packId.hasMatch(p['file']))
            PackPhoto(
              file: p['file'] as String,
              title: '${p['title'] ?? ''}',
              license: '${p['license'] ?? ''}',
            ),
      ],
      raw: json,
    );
  }
}

/// A pack in the catalog (`/theme-packs/index.json`): enough for its card.
class PackCatalogEntry {
  const PackCatalogEntry({
    required this.id,
    required this.name,
    required this.tagline,
    required this.swatch,
    this.photos = const [],
    this.bytes,
  });

  final String id;
  final String name;
  final Map<String, String> tagline;

  /// Accent from, accent to, light page, dark page.
  final List<Color> swatch;
  final List<String> photos;
  final int? bytes;

  String taglineIn(String language) => _taglineIn(tagline, language);

  factory PackCatalogEntry.of(ThemePack pack) => PackCatalogEntry(
    id: pack.id,
    name: pack.name,
    tagline: pack.tagline,
    swatch: [pack.accent.from, pack.accent.to, pack.light.bg, pack.dark.bg],
    photos: [for (final p in pack.photos) p.file],
  );

  static PackCatalogEntry? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    final name = raw['name'];
    if (id is! String || !_packId.hasMatch(id) || name is! String) return null;
    final swatch = [
      for (final c in raw['swatch'] as List? ?? const []) _color(c),
    ];
    if (swatch.length < 3 || swatch.contains(null)) return null;
    return PackCatalogEntry(
      id: id,
      name: name,
      tagline: _tagline(raw['tagline']),
      swatch: swatch.cast<Color>(),
      photos: [
        for (final p in raw['photos'] as List? ?? const [])
          if (p is String && _packId.hasMatch(p)) p,
      ],
      bytes: raw['bytes'] is int ? raw['bytes'] as int : null,
    );
  }
}

String packPictureUrl(String id) => '$themePacksUrl$id.svg';
String packPhotoUrl(String id, String file, {bool small = false}) =>
    '$themePacksUrl$id/$file${small ? '-s' : ''}.webp';

/// Downloads from the web app's `/theme-packs/`.
class ThemePackSource {
  ThemePackSource({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<PackCatalogEntry>> catalog() async {
    final r = await _client
        .get(Uri.parse('${themePacksUrl}index.json'))
        .timeout(const Duration(seconds: 15));
    if (r.statusCode != 200) throw Exception('catalog ${r.statusCode}');
    final body = jsonDecode(utf8.decode(r.bodyBytes));
    return [
      for (final p in (body is Map ? body['packs'] : null) as List? ?? const [])
        ?PackCatalogEntry.fromJson(p),
    ];
  }

  Future<ThemePack> pack(String id) async {
    if (!_packId.hasMatch(id)) throw ArgumentError('bad pack id');
    final r = await _client
        .get(Uri.parse('$themePacksUrl$id.json'))
        .timeout(const Duration(seconds: 15));
    if (r.statusCode != 200) throw Exception('pack ${r.statusCode}');
    final pack = ThemePack.fromJson(jsonDecode(utf8.decode(r.bodyBytes)));
    if (pack == null || pack.id != id) throw Exception('invalid pack');
    return pack;
  }

  Future<Uint8List> photo(String id, String file) async {
    final r = await _client
        .get(Uri.parse(packPhotoUrl(id, file)))
        .timeout(const Duration(seconds: 30));
    if (r.statusCode != 200) throw Exception('photo ${r.statusCode}');
    return r.bodyBytes;
  }
}

/// How the applied pack is shown — the web's `DEFAULT_PACK_OPTS`, stored
/// under the same names.
@immutable
class PackOptions {
  const PackOptions({
    this.picture = false,
    this.pattern = true,
    this.strength = 1,
    this.size = 1,
    this.colors = 'pack',
    this.photo = 1,
    this.photoLevel = 1,
    this.glass = true,
    this.glassLevel = 1,
  });

  /// The corner picture.
  final bool picture;
  final bool pattern;

  /// Pattern strength and tile size, 0–2.
  final int strength;
  final int size;

  /// `pack` uses the pack's accent, `mine` keeps the user's own.
  final String colors;

  /// Which photo is the background, 1-based; 0 is none.
  final int photo;
  final int photoLevel;

  /// See-through cards, and how see-through, 0–2.
  final bool glass;
  final int glassLevel;

  bool get ownColors => colors == 'mine';

  static int _level(Object? v, int fallback) =>
      v is int && v >= 0 && v <= 2 ? v : fallback;

  factory PackOptions.fromJson(Object? raw) {
    const d = PackOptions();
    if (raw is! Map) return d;
    return PackOptions(
      picture: raw['picture'] is bool ? raw['picture'] as bool : d.picture,
      pattern: raw['pattern'] is bool ? raw['pattern'] as bool : d.pattern,
      strength: _level(raw['strength'], d.strength),
      size: _level(raw['size'], d.size),
      colors: raw['colors'] == 'mine' ? 'mine' : 'pack',
      photo: raw['photo'] is int && (raw['photo'] as int) >= 0
          ? raw['photo'] as int
          : d.photo,
      photoLevel: _level(raw['photoLevel'], d.photoLevel),
      glass: raw['glass'] is bool ? raw['glass'] as bool : d.glass,
      glassLevel: _level(raw['glassLevel'], d.glassLevel),
    );
  }

  Map<String, Object> toJson() => {
    'picture': picture,
    'pattern': pattern,
    'strength': strength,
    'size': size,
    'colors': colors,
    'photo': photo,
    'photoLevel': photoLevel,
    'glass': glass,
    'glassLevel': glassLevel,
  };

  PackOptions copyWith({
    bool? picture,
    bool? pattern,
    int? strength,
    int? size,
    String? colors,
    int? photo,
    int? photoLevel,
    bool? glass,
    int? glassLevel,
  }) => PackOptions(
    picture: picture ?? this.picture,
    pattern: pattern ?? this.pattern,
    strength: strength ?? this.strength,
    size: size ?? this.size,
    colors: colors ?? this.colors,
    photo: photo ?? this.photo,
    photoLevel: photoLevel ?? this.photoLevel,
    glass: glass ?? this.glass,
    glassLevel: glassLevel ?? this.glassLevel,
  );
}

// The web's GLASS, PHOTO_VEIL, STRENGTH and SIZE steps.
const _glass = [0.90, 0.78, 0.62];
const _photoVeil = [0.86, 0.70, 0.42];
const _strength = [0.55, 1.0, 1.8];
const _size = [0.7, 1.0, 1.5];

/// How opaque cards are with glass on, or 1.
double packCardOpacity(PackOptions options) =>
    options.glass ? _glass[options.glassLevel] : 1;

/// What [PackBackdrop] paints: the pack, its options and the photo's bytes.
@immutable
class PackLook {
  const PackLook({required this.pack, required this.options, this.photo});

  final ThemePack pack;
  final PackOptions options;
  final Uint8List? photo;
}

/// The page behind every screen while a pack is on, top to bottom: picture,
/// pattern, veil (keeps text readable), photo, the pack's page colour.
class PackBackdrop extends StatelessWidget {
  const PackBackdrop({super.key, required this.look, required this.child});

  final PackLook look;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final pack = look.pack;
    final o = look.options;
    final shade = pack.shade(brightness);
    final photo = look.photo;
    final art = pack.art;
    final wide = MediaQuery.sizeOf(context).width >= 768;
    return ColoredBox(
      color: shade.bg,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (photo != null) ...[
            Image.memory(photo, fit: BoxFit.cover, gaplessPlayback: true),
            ColoredBox(
              color: shade.bg.withValues(alpha: _photoVeil[o.photoLevel]),
            ),
          ],
          if (o.pattern)
            _Pattern(
              svg: pack.svg,
              color: shade.motif,
              opacity: (shade.motifOpacity * _strength[o.strength]).clamp(
                0,
                0.6,
              ),
              scale: _size[o.size],
            ),
          if (o.picture && art != null)
            Positioned(
              right: wide ? 24 : 12,
              // Above the phone's tab bar.
              bottom: wide ? 20 : 84,
              width: wide ? 300 : 180,
              child: IgnorePointer(child: SvgPicture.string(art)),
            ),
          child,
        ],
      ),
    );
  }
}

/// The pattern tile repeated over the page.
class _Pattern extends StatefulWidget {
  const _Pattern({
    required this.svg,
    required this.color,
    required this.opacity,
    required this.scale,
  });

  final String svg;
  final Color color;
  final double opacity;
  final double scale;

  @override
  State<_Pattern> createState() => _PatternState();
}

class _PatternState extends State<_Pattern> {
  ui.Image? _tile;
  String? _key;

  String get _wanted =>
      '${widget.svg.hashCode}:${widget.color.toARGB32()}:'
      '${widget.opacity}:${widget.scale}';

  @override
  void initState() {
    super.initState();
    _render();
  }

  @override
  void didUpdateWidget(_Pattern old) {
    super.didUpdateWidget(old);
    if (_wanted != _key) _render();
  }

  @override
  void dispose() {
    _tile?.dispose();
    super.dispose();
  }

  Future<void> _render() async {
    final key = _wanted;
    _key = key;
    final hex =
        '#${(widget.color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    final opacity = widget.opacity.toStringAsFixed(3);
    final svg = widget.svg
        .replaceAll("fill='{c}'", "fill='$hex' fill-opacity='$opacity'")
        .replaceAll('fill="{c}"', 'fill="$hex" fill-opacity="$opacity"')
        .replaceAll('{c}', hex);
    try {
      final info = await vg.loadPicture(SvgStringLoader(svg), null);
      final width = (info.size.width * widget.scale).round().clamp(8, 1200);
      final height = (info.size.height * widget.scale).round().clamp(8, 1200);
      final recorder = ui.PictureRecorder();
      Canvas(recorder)
        ..scale(width / info.size.width, height / info.size.height)
        ..drawPicture(info.picture);
      info.picture.dispose();
      final picture = recorder.endRecording();
      final image = await picture.toImage(width, height);
      picture.dispose();
      if (!mounted || key != _key) {
        image.dispose();
        return;
      }
      setState(() {
        _tile?.dispose();
        _tile = image;
      });
    } catch (_) {
      // No pattern rather than a broken page.
    }
  }

  @override
  Widget build(BuildContext context) {
    final tile = _tile;
    if (tile == null) return const SizedBox.shrink();
    return CustomPaint(painter: _TilePainter(tile));
  }
}

class _TilePainter extends CustomPainter {
  const _TilePainter(this.tile);

  final ui.Image tile;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ImageShader(
          tile,
          TileMode.repeated,
          TileMode.repeated,
          Matrix4.identity().storage,
        ),
    );
  }

  @override
  bool shouldRepaint(_TilePainter old) => old.tile != tile;
}

/// Puts [PackBackdrop] under every page while a pack is on: each route gets
/// its own, so a page sliding in covers the one under it.
class PackPageTransitionsBuilder extends PageTransitionsBuilder {
  const PackPageTransitionsBuilder(this.look);

  final PackLook look;
  static const _inner = CupertinoPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _inner.buildTransitions(
    route,
    context,
    animation,
    secondaryAnimation,
    PackBackdrop(look: look, child: child),
  );
}
