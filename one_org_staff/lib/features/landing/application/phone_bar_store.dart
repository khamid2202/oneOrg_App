import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/app_items.dart';

/// Tabs between Home and Profile on the phone bar.
const maxPhoneBarTabs = 4;

/// Saved names → items the person can open; lost slots are refilled from the
/// defaults, as on the web (`resolveMobileTabs`). No saved list = defaults.
List<AppItem> resolvePhoneBar({
  required List<String>? saved,
  required List<AppItem> defaults,
  required List<AppItem> candidates,
}) {
  if (saved == null) return defaults.take(maxPhoneBarTabs).toList();
  final byName = {for (final item in candidates) item.name: item};
  final kept = [for (final name in saved) ?byName[name]];
  final wanted = saved.length < maxPhoneBarTabs
      ? saved.length
      : maxPhoneBarTabs;
  for (final item in defaults) {
    if (kept.length >= wanted) break;
    if (!kept.contains(item)) kept.add(item);
  }
  return kept.take(wanted).toList();
}

/// Each person's phone bar tabs, chosen in Profile → Preferences. Stored as
/// `{userId: [item, …]}` under the web's `mobile_bar_tabs` key, and kept
/// across sign-out like the theme.
class PhoneBarStore extends ChangeNotifier {
  PhoneBarStore({SharedPreferences? preferences}) : _preferences = preferences;

  static const storageKey = 'mobile_bar_tabs';

  SharedPreferences? _preferences;
  Map<String, List<String>> _all = const {};

  Future<void> load() async {
    try {
      final prefs = _preferences ??= await SharedPreferences.getInstance();
      final decoded = jsonDecode(prefs.getString(storageKey) ?? '{}');
      if (decoded is Map) {
        _all = {
          for (final entry in decoded.entries)
            if (entry.value is List)
              '${entry.key}': [for (final v in entry.value as List) '$v'],
        };
        notifyListeners();
      }
    } catch (_) {
      // The defaults are a fine bar.
    }
  }

  List<String>? savedFor(int? userId) =>
      userId == null ? null : _all['$userId'];

  /// Saves [items] as this person's tabs, or goes back to the defaults.
  Future<void> save(int? userId, List<AppItem>? items) async {
    if (userId == null) return;
    _all = {..._all};
    if (items == null) {
      _all.remove('$userId');
    } else {
      _all['$userId'] = [
        for (final item in items.take(maxPhoneBarTabs)) item.name,
      ];
    }
    notifyListeners();
    try {
      final prefs = _preferences ??= await SharedPreferences.getInstance();
      await prefs.setString(storageKey, jsonEncode(_all));
    } catch (_) {
      // Still applied for this run.
    }
  }
}
