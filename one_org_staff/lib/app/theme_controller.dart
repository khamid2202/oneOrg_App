import 'dart:convert';
import 'dart:io';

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
      _packSourceOverride = packSource;

  static const accentKeyPref = 'system_accent';
  static const themeModePref = 'system_theme_mode';
  static const darkVariantPref = 'system_dark_variant';

  /// The web's keys for downloaded packs, the applied one, and its look.
  static const packsPref = 'system_theme_packs';
  static const activePackPref = 'system_theme_pack';
  static const packLookPref = 'system_theme_look';

  final ThemePackSource? _packSourceOverride;
  late final ThemePackSource _packSource =
      _packSourceOverride ?? ThemePackSource();

  /// Fetches the pack catalog (names, taglines, swatches) for Settings.
  Future<List<PackSummary>> packCatalog() => _packSource.catalog();

  Map<String, ThemePack> _packs = const {};
  String? _packId;
  PackLook _look = const PackLook();
  File? _packPhoto;

  /// Downloaded packs by id.
  Map<String, ThemePack> get packs => _packs;
  String? get packId => _packId;

  /// The applied pack, if any.
  ThemePack? get pack => _packId == null ? null : _packs[_packId];
  PackLook get look => _look;

  /// The applied pack's chosen photo on the phone, for the page background.
  File? get packPhoto => _packPhoto;

  /// The accent the app paints with: the pack's unless "my colors" is on.
  AppAccent get effectiveAccent {
    final p = pack;
    return p != null && _look.colors == 'pack' ? p.accent : _accent;
  }

  SharedPreferences? _preferences;

  AppAccent _accent = kDefaultAccent;
  ThemeMode _themeMode = ThemeMode.light;
  AppDarkVariant _darkVariant = kDefaultDarkVariant;

  AppAccent get accent => _accent;
  ThemeMode get themeMode => _themeMode;
  AppDarkVariant get darkVariant => _darkVariant;

  bool get isDark => _themeMode == ThemeMode.dark;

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
      if (!_packs.containsKey(_packId)) _packId = null;
      _look = PackLook.fromJson(_decode(prefs.getString(packLookPref)));

      notifyListeners();
      await _resolvePhoto();
      _refreshStalePacks();
    } catch (_) {
      // Defaults are already set; appearance is never worth failing start-up.
    }
  }

  Future<void> setAccent(AppAccent accent) async {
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

  /// Downloads [id] (its colors and photos) and applies it.
  Future<void> installPack(String id) async {
    final pack = await _packSource.download(id);
    _packs = {..._packs, id: pack};
    await _savePacks();
    await applyPack(id);
  }

  /// Applies a downloaded pack; null goes back to no pack.
  Future<void> applyPack(String? id) async {
    if (id != null && !_packs.containsKey(id)) return;
    _packId = id;
    notifyListeners();
    await _resolvePhoto();
    if (id == null) {
      await _remove(activePackPref);
    } else {
      await _write(activePackPref, id);
    }
  }

  /// Deletes a pack and its photos from the phone.
  Future<void> removePack(String id) async {
    _packs = {..._packs}..remove(id);
    if (_packId == id) _packId = null;
    _packPhoto = _packId == null ? null : _packPhoto;
    notifyListeners();
    await _savePacks();
    if (_packId == null) await _remove(activePackPref);
    await _packSource.forget(id);
  }

  Future<void> setLook(PackLook look) async {
    _look = look;
    notifyListeners();
    await _resolvePhoto();
    await _write(packLookPref, jsonEncode(look.toJson()));
  }

  Future<void> _resolvePhoto() async {
    final p = pack;
    File? file;
    if (p != null && _look.photo > 0 && p.photos.isNotEmpty) {
      final photo = p.photos[(_look.photo.clamp(1, p.photos.length)) - 1];
      file = await _packSource.photoFile(p.id, photo.file);
    }
    if (file?.path == _packPhoto?.path) return;
    _packPhoto = file;
    notifyListeners();
  }

  /// Packs kept from an older version refresh themselves once.
  void _refreshStalePacks() {
    for (final p in _packs.values.toList()) {
      if (p.version >= themePackVersion) continue;
      _packSource.download(p.id).then((fresh) async {
        _packs = {..._packs, p.id: fresh};
        notifyListeners();
        await _savePacks();
        await _resolvePhoto();
      }, onError: (_) {});
    }
  }

  Future<void> _savePacks() => _write(
    packsPref,
    jsonEncode({for (final e in _packs.entries) e.key: e.value.json}),
  );

  static Object? _decode(String? text) {
    if (text == null) return null;
    try {
      return jsonDecode(text);
    } catch (_) {
      return null;
    }
  }

  static Map<String, ThemePack> _readPacks(String? text) {
    final data = _decode(text);
    if (data is! Map) return const {};
    return {
      for (final e in data.entries)
        if (ThemePack.fromJson(e.value) case final pack?)
          if (pack.id == e.key) pack.id: pack,
    };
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
