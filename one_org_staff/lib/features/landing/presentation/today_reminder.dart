import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/api_client.dart';
import '../../calendar/calendar_page.dart';
import '../application/next_lesson_day.dart';

/// What today holds for the user: their lessons and meetings, and what is on
/// their calendar.
class TodayPlan {
  const TodayPlan({required this.lessons, required this.events});

  final List<TodayItem> lessons;
  final List<CalendarItem> events;

  bool get isEmpty => lessons.isEmpty && events.isEmpty;
  int get count => lessons.length + events.length;
}

/// Cancelled events, drafts, and tasks that are cancelled or already done.
bool isLiveCalendarItem(CalendarItem item) {
  if (item.cancelled || item.draft) return false;
  if (item.source == 'task') {
    final task = item.raw['task'];
    if (task is Map) {
      return task['status'] != 'cancelled' && task['my_status'] != 'done';
    }
  }
  return true;
}

/// Once a day per user and branch on this phone, like the web's
/// `TodayReminderModal`: the first time the app is opened (or comes back to
/// the front) on a new day, today's schedule and calendar pop up.
class TodayReminder {
  TodayReminder({SharedPreferences? preferences}) : _preferences = preferences;

  SharedPreferences? _preferences;
  bool _showing = false;

  /// Off under `flutter test`, where a pop-up over every dashboard would hide
  /// what the other tests look at; its own tests turn it on.
  static bool enabled = !_underTest;
  static final _underTest = () {
    try {
      return Platform.environment.containsKey('FLUTTER_TEST');
    } catch (_) {
      return false;
    }
  }();

  static String _key(Object user, Object? branch) =>
      'today_reminder:$user:${branch ?? ''}';

  /// Whether to show it for [day] (`YYYY-MM-DD`). Marks the day as seen.
  Future<bool> claim(Object user, Object? branch, String day) async {
    if (_showing || !enabled) return false;
    try {
      final prefs = _preferences ??= await SharedPreferences.getInstance();
      final key = _key(user, branch);
      if (prefs.getString(key) == day) return false;
      await prefs.setString(key, day);
    } catch (_) {
      // No storage: show it anyway; it is once per session then.
    }
    return true;
  }

  /// Shows [plan] unless something is already showing.
  Future<void> show(
    BuildContext context, {
    required DateTime day,
    required TodayPlan plan,
    required String greeting,
    required IconData greetingIcon,
    VoidCallback? onOpenSchedule,
    VoidCallback? onOpenCalendar,
  }) async {
    if (_showing) return;
    _showing = true;
    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        builder: (context) => TodayReminderSheet(
          day: day,
          plan: plan,
          greeting: greeting,
          greetingIcon: greetingIcon,
          onOpenSchedule: onOpenSchedule,
          onOpenCalendar: onOpenCalendar,
        ),
      );
    } finally {
      _showing = false;
    }
  }
}

class TodayReminderSheet extends StatelessWidget {
  const TodayReminderSheet({
    super.key,
    required this.day,
    required this.plan,
    required this.greeting,
    required this.greetingIcon,
    this.onOpenSchedule,
    this.onOpenCalendar,
  });

  final DateTime day;
  final TodayPlan plan;
  final String greeting;
  final IconData greetingIcon;
  final VoidCallback? onOpenSchedule;
  final VoidCallback? onOpenCalendar;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = appColorsOf(context);
    final accent = colors.accent;
    final locale = Localizations.localeOf(context).toString();
    final weekday = toBeginningOfSentenceCase(
      DateFormat.EEEE(locale).format(day),
    );
    final date = DateFormat.MMMMd(locale).format(day);
    final iso = isoDay(day);
    final allDay = plan.events.where((e) => e.timeLabel.isEmpty);
    final timed = plan.events.where((e) => e.timeLabel.isNotEmpty);
    final white70 = Colors.white.withValues(alpha: 0.85);

    void close() => Navigator.of(context).pop();

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 480,
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Container(
          margin: const EdgeInsets.all(12),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: colors.solidCard,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 8, 18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [accent.from, accent.to],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(greetingIcon, size: 16, color: white70),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            greeting,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: white70,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        IconButton(
                          key: const ValueKey('today-reminder-close'),
                          onPressed: close,
                          visualDensity: VisualDensity.compact,
                          tooltip: MaterialLocalizations.of(
                            context,
                          ).closeButtonTooltip,
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.15,
                            ),
                          ),
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      weekday,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              date,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: white70,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              l.todayThings(plan.count),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  children: [
                    if (plan.lessons.isNotEmpty) ...[
                      _Heading(l.mySchedule),
                      for (final item in plan.lessons)
                        _Row(
                          icon: item.classLabel.isEmpty
                              ? Icons.groups_rounded
                              : Icons.class_outlined,
                          tone: accent.solid,
                          title: item.subject,
                          subtitle: [
                            if (item.classLabel.isNotEmpty) item.classLabel,
                            ?item.room,
                          ].join(' · '),
                          start: item.start,
                          end: item.end,
                        ),
                    ],
                    if (plan.events.isNotEmpty) ...[
                      _Heading(l.calendar),
                      for (final item in [...allDay, ...timed])
                        _Row(
                          icon: _iconFor(item),
                          tone: calendarTone(context, item),
                          title: item.title,
                          subtitle: [
                            item.isEvent
                                ? calendarCategoryLabel(l, item.category)
                                : calendarSourceLabel(l, item.source),
                            ?item.place,
                          ].join(' · '),
                          start: item.timeLabel.isEmpty
                              ? null
                              : item.startTime!.substring(0, 5),
                          end:
                              item.timeLabel.isEmpty ||
                                  (item.endTime?.length ?? 0) < 5
                              ? null
                              : item.endTime!.substring(0, 5),
                          pill: item.timeLabel.isEmpty
                              ? (item.startDate != item.endDate
                                    ? (item.endDate == iso
                                          ? l.todayEndsToday
                                          : l.todayUntil(
                                              DateFormat.MMMd(locale).format(
                                                DateTime.parse(item.endDate),
                                              ),
                                            ))
                                    : l.todayAllDay)
                              : null,
                        ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonal(
                        onPressed: close,
                        child: Text(l.todayGotIt),
                      ),
                    ),
                    if (onOpenSchedule != null || onOpenCalendar != null) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            close();
                            (plan.lessons.isNotEmpty
                                    ? onOpenSchedule ?? onOpenCalendar
                                    : onOpenCalendar ?? onOpenSchedule)!
                                .call();
                          },
                          child: Text(
                            plan.lessons.isNotEmpty && onOpenSchedule != null
                                ? l.todayOpenSchedule
                                : l.todayOpenCalendar,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static IconData _iconFor(CalendarItem item) => switch (item.source) {
    'holiday' => Icons.celebration_rounded,
    'exam_period' => Icons.school_rounded,
    'task' => Icons.checklist_rounded,
    'term_start' || 'term_end' => Icons.flag_rounded,
    _ =>
      item.category == 'parent_meeting' || item.category == 'staff'
          ? Icons.groups_rounded
          : Icons.event_rounded,
  };
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: appColorsOf(context).softText,
      ),
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.tone,
    required this.title,
    required this.subtitle,
    this.start,
    this.end,
    this.pill,
  });

  final IconData icon;
  final Color tone;
  final String title;
  final String subtitle;
  final String? start;
  final String? end;
  final String? pill;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = appColorsOf(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.line.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: tone.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: tone),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.mutedText,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (pill != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: tone.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                pill!,
                style: theme.textTheme.labelSmall?.copyWith(color: tone),
              ),
            )
          else if (start != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  start!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (end != null && end!.isNotEmpty)
                  Text(
                    end!,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.mutedText,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
