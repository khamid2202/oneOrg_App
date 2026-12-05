import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'greeting_catalog.dart';

/// Which greeting to show, as a catalog key and an icon — the web's
/// `pickGreeting.js`, so the app and the web greet alike.
///
/// The most specific one wins: a dated celebration (New Year, Navruz, …) or
/// Eid from a holiday's title → any other holiday → first or last day of a
/// term → first school day after a holiday → an exam period → back after two
/// weeks away → late night → Sunday → Monday morning / Friday afternoon (mixed
/// in with the time of day) → time of day.
class GreetingPick {
  const GreetingPick(this.key, this.icon, this.seed);

  final String key;
  final IconData icon;

  /// Picks one line of the key's list, the same one all day.
  final int seed;
}

/// A `/calendar` row, as much of it as the greeting needs.
class GreetingDay {
  const GreetingDay({
    required this.source,
    required this.startDate,
    String? endDate,
    this.title = '',
  }) : endDate = endDate ?? startDate;

  final String source;

  /// Local `YYYY-MM-DD`.
  final String startDate;
  final String endDate;
  final String title;

  bool covers(String day) =>
      startDate.compareTo(day) <= 0 && endDate.compareTo(day) >= 0;
}

const _longAwayDays = 14;
const _welcomeBackDays = 4;

const _dated = {
  '12-31': 'newYear',
  '01-01': 'newYear',
  '03-21': 'navruz',
  '09-01': 'independence',
  '10-01': 'teachersDay',
};

final _eid = RegExp(
  r'hayit|eid|ramaz|ramad|qurbon|kurban|курбан|ураза|рамад|хайит',
  caseSensitive: false,
);

int _daysBetween(String a, String b) =>
    (DateTime.parse(b).difference(DateTime.parse(a)).inHours / 24).round();

/// FNV-1a over UTF-16 code units, like the web's, so a pick stays put all day.
int greetingHash(String text) {
  var h = 2166136261;
  for (final unit in text.codeUnits) {
    h ^= unit;
    h = (h * 16777619) & 0xFFFFFFFF;
  }
  return h;
}

GreetingPick pickGreeting({
  required DateTime now,
  required String today,
  String userKey = '',
  List<GreetingDay> calendar = const [],
  String? lastVisit,
}) {
  final seed = greetingHash('$userKey:$today');
  final hour = now.hour;
  final weekday = now.weekday % 7; // 0 Sunday … 6 Saturday, like JS
  GreetingPick result(String key, IconData icon) =>
      GreetingPick(key, icon, seed);

  switch (_dated[today.substring(5)]) {
    case 'newYear':
      return result('newYear', Icons.celebration_rounded);
    case 'navruz':
      return result('navruz', Icons.local_florist_rounded);
    case 'independence':
      return result('independence', Icons.flag_rounded);
    case 'teachersDay':
      return result('teachersDay', Icons.favorite_rounded);
  }

  final holidays = calendar.where((i) => i.source == 'holiday').toList();
  final holidayToday = holidays.where((h) => h.covers(today)).firstOrNull;
  if (holidayToday != null) {
    return _eid.hasMatch(holidayToday.title)
        ? result('eid', Icons.nightlight_round)
        : result('holiday', Icons.beach_access_rounded);
  }

  if (calendar.any((i) => i.source == 'term_start' && i.startDate == today)) {
    return result('termStart', Icons.menu_book_rounded);
  }
  if (calendar.any((i) => i.source == 'term_end' && i.startDate == today)) {
    return result('termEnd', Icons.flag_rounded);
  }

  final holidayJustEnded = holidays.any((h) {
    final gap = _daysBetween(h.endDate, today);
    return gap >= 1 && gap <= _welcomeBackDays;
  });
  if (holidayJustEnded &&
      weekday != 0 &&
      _lastVisitBefore(lastVisit, today, holidays)) {
    return result('welcomeBack', Icons.backpack_rounded);
  }

  if (calendar.any((i) => i.source == 'exam_period' && i.covers(today))) {
    return result('exams', Icons.school_rounded);
  }

  if (lastVisit != null && _daysBetween(lastVisit, today) >= _longAwayDays) {
    return result('longTime', Icons.waving_hand_rounded);
  }

  final (slot, slotIcon) = switch (hour) {
    >= 22 || < 5 => ('late', Icons.nightlight_round),
    < 9 => ('early', Icons.wb_twilight_rounded),
    < 12 => ('morning', Icons.wb_sunny_rounded),
    < 14 => ('lunch', Icons.coffee_rounded),
    < 18 => ('afternoon', Icons.wb_sunny_rounded),
    _ => ('evening', Icons.wb_twilight_rounded),
  };
  if (slot == 'late') return result('late', slotIcon);
  if (weekday == 0) return result('sunday', Icons.coffee_rounded);
  // Every other Monday morning / Friday afternoon, so it doesn't get old.
  if (weekday == 1 && hour < 12 && seed % 2 == 0) {
    return result('monday', Icons.auto_awesome_rounded);
  }
  if (weekday == 5 && hour >= 12 && seed % 2 == 0) {
    return result('friday', Icons.celebration_rounded);
  }
  return result(slot, slotIcon);
}

/// "Welcome back" only the first time back: the last visit (if known) was
/// before or during the holiday, not earlier today.
bool _lastVisitBefore(
  String? lastVisit,
  String today,
  List<GreetingDay> holidays,
) {
  if (lastVisit == null) return true;
  if (lastVisit.compareTo(today) >= 0) return false;
  final ends =
      holidays
          .map((h) => h.endDate)
          .where((e) => e.compareTo(today) < 0)
          .toList()
        ..sort();
  return ends.isEmpty || lastVisit.compareTo(ends.last) <= 0;
}

/// One line of the key's list in [language], with [name] filled in or, when
/// there is none, left out.
String greetingText(GreetingPick pick, String language, String name) {
  final catalog = greetingCatalog[language] ?? greetingCatalog['en']!;
  final lines =
      catalog[pick.key] ?? greetingCatalog['en']![pick.key] ?? const ['{name}'];
  final line = lines[(pick.seed >> 3) % lines.length];
  if (name.isNotEmpty) return line.replaceFirst('{name}', name);
  return line
      .replaceFirst(RegExp(r',?\s*\{name\}'), '')
      .replaceFirst(RegExp(r'^\s*[—-]\s*'), '')
      .trim();
}

/// The day this user last opened the app, read once (before today
/// overwrites it) so the greeting stays the same all session.
class GreetingVisits {
  final Map<String, String?> _previous = {};

  Future<String?> previous(String userKey, String today) async {
    if (_previous.containsKey(userKey)) return _previous[userKey];
    String? last;
    try {
      final prefs = await SharedPreferences.getInstance();
      last = prefs.getString('greeting_last_visit:$userKey');
      await prefs.setString('greeting_last_visit:$userKey', today);
    } catch (_) {
      // No storage: no "long time no see".
    }
    return _previous[userKey] = last;
  }
}
