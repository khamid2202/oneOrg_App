import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme.dart';
import 'theme_packs.dart';

/// Holds the user's appearance preferences and persists them.
///
/// The storage keys match the web app's localStorage keys (`system_accent`,
/// `system_theme_mode`, `system_dark_variant`) so the two apps describe the
/// same settings the same way.
///
/// Preferences deliberately survive sign-out: they are a device preference, not
/// account data, and snapping back to purple-on-light at the login screen after
/// someone has chosen True Black reads as a bug.
class ThemeController extends ChangeNotifier {
  ThemeController({SharedPreferences? preferences, ThemePackSource? packSource})
    : _preferences = preferences,
      _packSource = packSource;

  static const accentKeyPref = 'system_accent';
  static const themeModePref = 'system_theme_mode';
  static const darkVariantPref = 'system_dark_variant';

  // The web's theme-pack keys (`ThemeContext.jsx`).
  static const packsPref = 'system_theme_packs';
  static const activePackPref = 'system_theme_pack';
  static const packOptionsPref = 'system_theme_pack_opts';
  static const _photoPref = 'system_theme_pack_photo';

  SharedPreferences? _preferences;

  AppAccent _accent = kDefaultAccent;
  ThemeMode _themeMode = ThemeMode.light;
  AppDarkVariant _darkVariant = kDefaultDarkVariant;

  AppAccent get accent => _accent;
  ThemeMode get themeMode => _themeMode;
  AppDarkVariant get darkVariant => _darkVariant;

  bool get isDark => _themeMode == ThemeMode.dark;

  ThemePackSource? _packSource;
  ThemePackSource get packSource => _packSource ??= ThemePackSource();

  Map<String, ThemePack> _packs = const {};
  String? _packId;
  PackOptions _packOptions = const PackOptions();

  /// The applied photo's bytes, kept on the phone so it works offline.
  Uint8List? _photo;
  String? _photoKey;

  /// Packs downloaded to this phone.
  Map<String, ThemePack> get packs => _packs;
  ThemePack? get activePack => _packId == null ? null : _packs[_packId];
  PackOptions get packOptions => _packOptions;

  /// The accent in use: the pack's while a pack is on (unless its colours
  /// are switched to "Mine"), else the user's.
  AppAccent get effectiveAccent {
    final pack = activePack;
    return pack != null && !_packOptions.ownColors ? pack.accent : _accent;
  }

  /// What the backdrop paints; null without a pack.
  PackLook? get packLook {
    final pack = activePack;
    if (pack == null) return null;
    return PackLook(
      pack: pack,
      options: _packOptions,
      photo: _photoKey == _wantedPhotoKey ? _photo : null,
    );
  }

  PackPhoto? get _wantedPhoto {
    final pack = activePack;
    if (pack == null || _packOptions.photo <= 0 || pack.photos.isEmpty) {
      return null;
    }
    return pack.photos[(_packOptions.photo.clamp(1, pack.photos.length)) - 1];
  }

  String? get _wantedPhotoKey {
    final photo = _wantedPhoto;
    return photo == null ? null : '${activePack!.id}/${photo.file}';
  }

  /// Reads the stored preferences. Safe to call before [runApp] finishes — a
  /// failure here just leaves the defaults in place rather than blocking start.
  Future<void> load() async {
    try {
      final prefs = _preferences ??= await SharedPreferences.getInstance();

      _accent = accentForKey(prefs.getString(accentKeyPref));
      _darkVariant = darkVariantForKey(prefs.getString(darkVariantPref));
      _themeMode = prefs.getString(themeModePref) == 'dark'
          ? ThemeMode.dark
          : ThemeMode.light;
      _packs = _readPacks(prefs.getString(packsPref));
      _packId = prefs.getString(activePackPref);
      if (_packId != null && !_packs.containsKey(_packId)) _packId = null;
      try {
        _packOptions = PackOptions.fromJson(
          jsonDecode(prefs.getString(packOptionsPref) ?? '{}'),
        );
      } catch (_) {
        _packOptions = const PackOptions();
      }
      final stored = prefs.getString(_photoPref);
      if (stored != null) {
        final split = stored.indexOf('|');
        if (split > 0) {
          _photoKey = stored.substring(0, split);
          _photo = base64Decode(stored.substring(split + 1));
        }
      }

      notifyListeners();
      unawaited(_ensurePhoto());
    } catch (_) {
      // Defaults are already set; appearance is never worth failing start-up.
    }
  }

  Future<void> setAccent(AppAccent accent) async {
    // Under a pack, picking a colour means "use mine", like the web.
    if (activePack != null && !_packOptions.ownColors) {
      await setPackOptions(_packOptions.copyWith(colors: 'mine'));
    }
    if (_accent.key == accent.key) {
      return;
    }
    _accent = accent;
    notifyListeners();
    await _write(accentKeyPref, accent.key);
  }

  /// Records which shade of dark to use. Like the web, this does **not** turn
  /// dark mode on — [setThemeMode] is the only thing that does.
  Future<void> setDarkVariant(AppDarkVariant variant) async {
    if (_darkVariant.key == variant.key) {
      return;
    }
    _darkVariant = variant;
    notifyListeners();
    await _write(darkVariantPref, variant.key);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) {
      return;
    }
    _themeMode = mode;
    notifyListeners();
    await _write(themeModePref, mode == ThemeMode.dark ? 'dark' : 'light');
  }

  Future<void> toggleThemeMode() {
    return setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark);
  }

  static Map<String, ThemePack> _readPacks(String? raw) {
    if (raw == null) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const {};
      final packs = [for (final v in decoded.values) ?ThemePack.fromJson(v)];
      return {for (final pack in packs) pack.id: pack};
    } catch (_) {
      return const {};
    }
  }

  Future<void> _savePacks() => _write(
    packsPref,
    jsonEncode({for (final p in _packs.values) p.id: p.raw}),
  );

  /// Applies a downloaded pack, or none.
  Future<void> applyPack(String? id) async {
    if (id != null && !_packs.containsKey(id)) return;
    _packId = id;
    notifyListeners();
    if (id == null) {
      await _remove(activePackPref);
    } else {
      await _write(activePackPref, id);
      await _ensurePhoto();
    }
  }

  /// Downloads [id] if it isn't on the phone yet, then applies it.
  Future<void> installPack(String id) async {
    if (!_packs.containsKey(id)) {
      final pack = await packSource.pack(id);
      _packs = {..._packs, id: pack};
      await _savePacks();
    }
    await applyPack(id);
  }

  /// Deletes a downloaded pack; un-applies it if it was on.
  Future<void> removePack(String id) async {
    if (!_packs.containsKey(id)) return;
    _packs = {..._packs}..remove(id);
    if (_packId == id) {
      _packId = null;
      await _remove(activePackPref);
    }
    if (_photoKey?.startsWith('$id/') ?? false) {
      _photo = null;
      _photoKey = null;
      await _remove(_photoPref);
    }
    notifyListeners();
    await _savePacks();
  }

  Future<void> setPackOptions(PackOptions options) async {
    _packOptions = options;
    notifyListeners();
    await _write(packOptionsPref, jsonEncode(options.toJson()));
    await _ensurePhoto();
  }

  /// Fetches the chosen photo once and keeps it; offline, the page shows
  /// without it.
  Future<void> _ensurePhoto() async {
    final key = _wantedPhotoKey;
    final photo = _wantedPhoto;
    if (key == null || photo == null || key == _photoKey) return;
    try {
      final bytes = await packSource.photo(activePack!.id, photo.file);
      if (_wantedPhotoKey != key) return;
      _photo = bytes;
      _photoKey = key;
      notifyListeners();
      await _write(_photoPref, '$key|${base64Encode(bytes)}');
    } catch (_) {
      // Shown without the photo until it can be fetched.
    }
  }

  Future<void> _remove(String key) async {
    try {
      final prefs = _preferences ??= await SharedPreferences.getInstance();
      await prefs.remove(key);
    } catch (_) {}
  }

  Future<void> _write(String key, String value) async {
    try {
      final prefs = _preferences ??= await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } catch (_) {
      // The in-memory choice already applied; losing the write only means it
      // won't survive a restart.
    }
  }
}
