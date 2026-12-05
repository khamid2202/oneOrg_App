import 'package:flutter/material.dart';

/// The Home greeting, as on the web (`pickGreeting.js`): the most specific
/// one wins — a dated celebration (New Year, Navruz, …) or Eid from a
/// holiday's title → any other holiday → first or last day of a term → the
/// first school day after a holiday → an exam period → back after two weeks
/// away → late night → Sunday → Monday morning / Friday afternoon (mixed in
/// with the time of day) → time of day.
class Greeting {
  const Greeting(this.key, this.icon, this.seed);

  /// A key of [greetingLines].
  final String key;
  final IconData icon;

  /// Picks one line of the key's list, the same one all day.
  final int seed;
}

/// A calendar item the greeting reads: `holiday`, `term_start`, `term_end`
/// or `exam_period`, with local `YYYY-MM-DD` dates.
typedef GreetingDay = ({
  String source,
  String title,
  String start,
  String? end,
});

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
  'hayit|eid|ramaz|ramad|qurbon|kurban|курбан|ураза|рамад|хайит',
  caseSensitive: false,
);

String _key(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

int _daysBetween(String a, String b) =>
    DateTime.parse(b).difference(DateTime.parse(a)).inHours ~/ 24;

bool _covers(GreetingDay item, String day) =>
    item.start.compareTo(day) <= 0 &&
    (item.end ?? item.start).compareTo(day) >= 0;

/// A stable 32-bit hash (FNV-1a), so a pick stays the same all day.
int _hash(String text) {
  var h = 2166136261;
  for (final unit in text.codeUnits) {
    h ^= unit;
    h = (h * 16777619) & 0xFFFFFFFF;
  }
  return h;
}

Greeting pickGreeting({
  required DateTime now,
  String userKey = '',
  List<GreetingDay> calendar = const [],
  String? lastVisit,
}) {
  final day = _key(now);
  final seed = _hash('$userKey:$day');
  final hour = now.hour;
  Greeting result(String key, IconData icon) => Greeting(key, icon, seed);

  switch (_dated[day.substring(5)]) {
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
  final holidayToday = holidays.where((h) => _covers(h, day)).firstOrNull;
  if (holidayToday != null) {
    return _eid.hasMatch(holidayToday.title)
        ? result('eid', Icons.nightlight_round)
        : result('holiday', Icons.beach_access_rounded);
  }

  if (calendar.any((i) => i.source == 'term_start' && i.start == day)) {
    return result('termStart', Icons.menu_book_rounded);
  }
  if (calendar.any((i) => i.source == 'term_end' && i.start == day)) {
    return result('termEnd', Icons.flag_rounded);
  }

  // A holiday ended in the last few days, and this is the first visit since.
  final justEnded = holidays.any((h) {
    final gap = _daysBetween(h.end ?? h.start, day);
    return gap >= 1 && gap <= _welcomeBackDays;
  });
  if (justEnded &&
      now.weekday != DateTime.sunday &&
      _lastVisitBefore(lastVisit, day, holidays)) {
    return result('welcomeBack', Icons.backpack_rounded);
  }

  if (calendar.any((i) => i.source == 'exam_period' && _covers(i, day))) {
    return result('exams', Icons.school_rounded);
  }

  if (lastVisit != null && _daysBetween(lastVisit, day) >= _longAwayDays) {
    return result('longTime', Icons.waving_hand_rounded);
  }

  if (hour >= 22 || hour < 5) return result('late', Icons.nightlight_round);
  if (now.weekday == DateTime.sunday) {
    return result('sunday', Icons.coffee_rounded);
  }
  // Every other Monday morning / Friday afternoon, so it doesn't get old.
  if (now.weekday == DateTime.monday && hour < 12 && seed.isEven) {
    return result('monday', Icons.auto_awesome_rounded);
  }
  if (now.weekday == DateTime.friday && hour >= 12 && seed.isEven) {
    return result('friday', Icons.celebration_rounded);
  }
  if (hour < 9) return result('early', Icons.wb_twilight_rounded);
  if (hour < 12) return result('morning', Icons.wb_sunny_rounded);
  if (hour < 14) return result('lunch', Icons.coffee_rounded);
  if (hour < 18) return result('afternoon', Icons.wb_sunny_rounded);
  return result('evening', Icons.wb_twilight_rounded);
}

/// "Welcome back" only the first time back: the last visit was before or
/// during the holiday, not earlier today.
bool _lastVisitBefore(
  String? lastVisit,
  String day,
  List<GreetingDay> holidays,
) {
  if (lastVisit == null) return true;
  if (lastVisit.compareTo(day) >= 0) return false;
  final ends = [
    for (final h in holidays)
      if ((h.end ?? h.start).compareTo(day) < 0) h.end ?? h.start,
  ]..sort();
  return ends.isEmpty || lastVisit.compareTo(ends.last) <= 0;
}

/// The greeting's line in [language] with the first [name] filled in.
String greetingText(Greeting greeting, String language, String name) {
  final lines =
      (greetingLines[language] ?? greetingLines['en']!)[greeting.key] ??
      const ['{{name}}'];
  final line = lines[(greeting.seed >> 3) % lines.length];
  return name.isNotEmpty
      ? line.replaceFirst('{{name}}', name)
      : line
            .replaceFirst(RegExp(r',?\s*\{\{name\}\}'), '')
            .replaceFirst(RegExp(r'^\s*[—-]\s*'), '')
            .trim();
}

const greetingLines = <String, Map<String, List<String>>>{
  'en': {
    'early': [
      'Good morning, {{name}}',
      'Early start, {{name}}?',
      'Rise and shine, {{name}}',
    ],
    'morning': ['Good morning, {{name}}', 'Morning, {{name}}'],
    'lunch': ['Good afternoon, {{name}}', 'Lunch break, {{name}}?'],
    'afternoon': ['Good afternoon, {{name}}', 'Afternoon, {{name}}'],
    'evening': ['Good evening, {{name}}', 'Evening, {{name}}'],
    'late': ['Up late, {{name}}?', 'Burning the midnight oil, {{name}}?'],
    'monday': ['Happy Monday, {{name}}', 'Fresh week, {{name}}'],
    'friday': ['Happy Friday, {{name}}', 'Almost the weekend, {{name}}'],
    'sunday': ['Working on the weekend, {{name}}?'],
    'holiday': ['Enjoy the holiday, {{name}}'],
    'welcomeBack': ['Welcome back, {{name}}'],
    'termStart': ['New term, new start, {{name}}'],
    'termEnd': ['Last day of the term, {{name}}'],
    'exams': ['Exam week, {{name}} — good luck'],
    'longTime': ['Long time no see, {{name}}'],
    'firstDay': ['Welcome to OneOrg, {{name}}'],
    'newYear': ['Happy New Year, {{name}}'],
    'navruz': ['Happy Navruz, {{name}}'],
    'independence': ['Happy Independence Day, {{name}}'],
    'teachersDay': ['Happy Teachers\' Day, {{name}}'],
    'eid': ['Eid Mubarak, {{name}}'],
  },
  'uz': {
    'early': ['Xayrli tong, {{name}}', 'Erta turibsiz, {{name}}?'],
    'morning': ['Xayrli tong, {{name}}', 'Tongingiz xayrli bo\'lsin, {{name}}'],
    'lunch': ['Xayrli kun, {{name}}', 'Tushlik vaqti, {{name}}?'],
    'afternoon': ['Xayrli kun, {{name}}'],
    'evening': ['Xayrli kech, {{name}}'],
    'late': ['Hali uxlamadingizmi, {{name}}?', 'Tun yarmi bo\'ldi, {{name}}'],
    'monday': [
      'Yangi hafta muborak, {{name}}',
      'Yangi hafta, yangi imkoniyatlar, {{name}}',
    ],
    'friday': ['Juma muborak, {{name}}', 'Dam olish kunlari yaqin, {{name}}'],
    'sunday': ['Dam olish kunida ham ishdasizmi, {{name}}?'],
    'holiday': ['Dam olishingiz maroqli o\'tsin, {{name}}'],
    'welcomeBack': ['Yana xush kelibsiz, {{name}}'],
    'termStart': ['Yangi o\'quv davri boshlandi, {{name}}'],
    'termEnd': ['O\'quv davrining so\'nggi kuni, {{name}}'],
    'exams': ['Imtihonlar haftasi, {{name}} — omad!'],
    'longTime': ['Ko\'rishmaganimizga ancha bo\'ldi, {{name}}'],
    'firstDay': ['OneOrg\'ga xush kelibsiz, {{name}}'],
    'newYear': ['Yangi yil muborak, {{name}}'],
    'navruz': ['Navro\'z muborak, {{name}}'],
    'independence': ['Mustaqillik kuni muborak, {{name}}'],
    'teachersDay': ['O\'qituvchilar kuni muborak, {{name}}'],
    'eid': ['Hayit muborak, {{name}}'],
  },
  'ru': {
    'early': ['Доброе утро, {{name}}', 'Ранний старт, {{name}}?'],
    'morning': ['Доброе утро, {{name}}', 'С добрым утром, {{name}}'],
    'lunch': ['Добрый день, {{name}}', 'Время обеда, {{name}}?'],
    'afternoon': ['Добрый день, {{name}}'],
    'evening': ['Добрый вечер, {{name}}'],
    'late': ['Не спится, {{name}}?', 'Засиделись допоздна, {{name}}?'],
    'monday': ['С новой неделей, {{name}}', 'Новая неделя, {{name}}'],
    'friday': ['Хорошей пятницы, {{name}}', 'Почти выходные, {{name}}'],
    'sunday': ['Работаете в выходной, {{name}}?'],
    'holiday': ['Хорошего отдыха, {{name}}'],
    'welcomeBack': ['С возвращением, {{name}}'],
    'termStart': ['Новый учебный период, {{name}}'],
    'termEnd': ['Последний день учебного периода, {{name}}'],
    'exams': ['Неделя экзаменов, {{name}} — удачи!'],
    'longTime': ['Давно не виделись, {{name}}'],
    'firstDay': ['Добро пожаловать в OneOrg, {{name}}'],
    'newYear': ['С Новым годом, {{name}}'],
    'navruz': ['С праздником Навруз, {{name}}'],
    'independence': ['С Днём независимости, {{name}}'],
    'teachersDay': ['С Днём учителя, {{name}}'],
    'eid': ['С праздником Хайит, {{name}}'],
  },
};
