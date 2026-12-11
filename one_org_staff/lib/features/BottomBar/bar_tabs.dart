import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../landing/domain/app_items.dart';

/// Most tabs between Home and Profile, like the web's bar.
const maxBarTabs = 4;

/// Each user's own phone-bar tabs between Home and Profile, chosen in
/// Profile → Bottom bar (the web has the same in Settings → Preferences).
/// Kept on this phone per user id; no saved list = [AppAccess.phoneBar].
class BarTabs extends ChangeNotifier {
  BarTabs({SharedPreferences? prefs}) : _prefs = prefs;

  static const storageKey = 'phone_bar_tabs';

  SharedPreferences? _prefs;
  Object? _userId;
  List<String>? _saved;

  /// The user's own list of [AppItem] names, or null for the defaults.
  List<String>? get saved => _saved;
  bool get isCustom => _saved != null;

  Future<SharedPreferences> get _store async =>
      _prefs ??= await SharedPreferences.getInstance();

  Future<Map<String, dynamic>> _readAll() async {
    final raw = (await _store).getString(storageKey);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : {};
    } catch (_) {
      return {};
    }
  }

  /// Reads [userId]'s list.
  Future<void> load(Object userId) async {
    _userId = userId;
    final mine = (await _readAll())['$userId'];
    _saved = mine is List ? mine.map((e) => '$e').toList() : null;
    notifyListeners();
  }

  /// Saves [items] (at most [maxBarTabs]); null goes back to the defaults.
  Future<void> save(List<AppItem>? items) async {
    _saved = items == null
        ? null
        : [for (final item in items.take(maxBarTabs)) item.name];
    notifyListeners();
    final userId = _userId;
    if (userId == null) return;
    final all = await _readAll();
    if (_saved == null) {
      all.remove('$userId');
    } else {
      all['$userId'] = _saved;
    }
    await (await _store).setString(storageKey, jsonEncode(all));
  }
}

/// The tabs to draw: the [saved] ones the user can still open, in order; a
/// slot lost to a removed permission is refilled from [defaults].
List<AppItem> resolveBarTabs({
  required List<String>? saved,
  required List<AppItem> defaults,
  required List<AppItem> candidates,
}) {
  if (saved == null) return defaults.take(maxBarTabs).toList();
  final byName = {for (final item in candidates) item.name: item};
  final kept = <AppItem>[for (final name in saved) ?byName[name]];
  final wanted = saved.length < maxBarTabs ? saved.length : maxBarTabs;
  for (final item in defaults) {
    if (kept.length >= wanted) break;
    if (!kept.contains(item)) kept.add(item);
  }
  return kept.take(wanted).toList();
}
