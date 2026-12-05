import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/api_client.dart';
import '../../calendar/calendar_page.dart';

/// Cancelled events, drafts, and tasks that are cancelled or already done
/// don't count.
bool isLiveToday(CalendarItem item) {
  if (item.cancelled || item.draft) return false;
  if (item.source == 'task') {
    final task = item.raw['task'];
    if (task is Map) {
      return task['status'] != 'cancelled' && task['my_status'] != 'done';
    }
  }
  return true;
}

/// On the first opening of the app each day, lists what is on the user's
/// calendar today (`GET /calendar`, mine only). Shown once per day per user
/// and branch on this device, like the web's reminder.
Future<void> maybeShowTodayReminder(
  BuildContext context, {
  required ApiClient api,
  required int userId,
  int? branchId,
  required VoidCallback onOpenCalendar,
  DateTime? now,
}) async {
  final day = isoDay(now ?? DateTime.now());
  final key = 'calendarTodayReminder:$userId:${branchId ?? ''}';
  SharedPreferences? prefs;
  try {
    prefs = await SharedPreferences.getInstance();
    if (prefs.getString(key) == day) return;
  } catch (_) {
    // No storage: the reminder shows on every opening that day.
  }
  final List<CalendarItem> items;
  try {
    final body = await api.get('/calendar', {'from': day, 'to': day});
    items = ApiClient.rows(
      body,
    ).map(CalendarItem.new).where(isLiveToday).toList();
  } catch (_) {
    return;
  }
  if (items.isEmpty || !context.mounted) return;
  try {
    await prefs?.setString(key, day);
  } catch (_) {}
  if (!context.mounted) return;
  final open = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => TodayReminderSheet(day: day, items: items),
  );
  if (open == true) onOpenCalendar();
}

class TodayReminderSheet extends StatelessWidget {
  const TodayReminderSheet({super.key, required this.day, required this.items});

  final String day;
  final List<CalendarItem> items;

  bool _allDay(CalendarItem i) => i.allDay || i.startTime == null;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final locale = Localizations.localeOf(context).toString();
    final date = DateTime.parse(day);
    final ordered = [
      ...items.where(_allDay),
      ...items.where((i) => !_allDay(i)),
    ];

    String hm(String t) => t.length >= 5 ? t.substring(0, 5) : t;
    String allDayText(CalendarItem i) {
      if (i.startDate == i.endDate) return l.calAllDay;
      if (i.endDate == day) return l.endsToday;
      final end = DateTime.tryParse(i.endDate);
      return end == null
          ? l.calAllDay
          : l.untilDay(DateFormat.MMMd(locale).format(end));
    }

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat.EEEE(locale).format(date),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          DateFormat.MMMMd(locale).format(date),
                          style: TextStyle(color: colors.mutedText),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: colors.softBg,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      l.todayThings(items.length),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final item in ordered)
                    ListTile(
                      leading: CircleAvatar(
                        radius: 18,
                        backgroundColor: calendarTone(
                          context,
                          item,
                        ).withValues(alpha: 0.15),
                        child: Icon(
                          _iconFor(item),
                          size: 18,
                          color: calendarTone(context, item),
                        ),
                      ),
                      title: Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        [
                          item.isEvent
                              ? calendarCategoryLabel(l, item.category)
                              : calendarSourceLabel(l, item.source),
                          ?item.place,
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Text(
                        _allDay(item)
                            ? allDayText(item)
                            : [
                                hm(item.startTime!),
                                if (item.endTime != null) hm(item.endTime!),
                              ].join('–'),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(l.gotIt),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => Navigator.pop(context, true),
                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                      label: Text(l.openCalendar),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

IconData _iconFor(CalendarItem item) => switch (item.source) {
  'holiday' => Icons.celebration_outlined,
  'exam_period' => Icons.school_outlined,
  'task' => Icons.checklist_rounded,
  'term_start' || 'term_end' => Icons.flag_outlined,
  _ when item.category == 'staff' || item.category == 'parent_meeting' =>
    Icons.groups_outlined,
  _ => Icons.event_outlined,
};
