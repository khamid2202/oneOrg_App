import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../lessons/domain/lessons_repository.dart';

/// Tomorrow (Monday after a Saturday) and this week, Mon–Sat; on Sunday the
/// coming week.
({DateTime from, DateTime to}) weekLessonsRange(DateTime now, bool week) {
  final today = DateTime(now.year, now.month, now.day);
  if (!week) {
    var tomorrow = today.add(const Duration(days: 1));
    if (tomorrow.weekday == DateTime.sunday) {
      tomorrow = tomorrow.add(const Duration(days: 1));
    }
    return (from: tomorrow, to: tomorrow);
  }
  final base = today.weekday == DateTime.sunday
      ? today.add(const Duration(days: 1))
      : today;
  final monday = base.subtract(Duration(days: base.weekday - 1));
  return (from: monday, to: monday.add(const Duration(days: 5)));
}

/// My Plan → "Tomorrow & week": the teacher's lessons with the topic and
/// homework each still needs. The web's `WeekLessons`.
class WeekLessonsView extends StatefulWidget {
  const WeekLessonsView({
    super.key,
    required this.repository,
    required this.teacherId,
    required this.onOpen,
    this.bottomInset = 0,
    this.today,
  });

  final LessonsRepository repository;
  final int teacherId;

  /// Opens the lesson; the list reloads when it comes back.
  final Future<void> Function(TeacherLesson lesson) onOpen;
  final double bottomInset;
  final DateTime? today;

  @override
  State<WeekLessonsView> createState() => _WeekLessonsViewState();
}

class _WeekLessonsViewState extends State<WeekLessonsView> {
  bool _week = false;
  List<TeacherLesson>? _lessons;
  bool _failed = false;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _lessons = null;
      _failed = false;
    });
    final range = weekLessonsRange(widget.today ?? DateTime.now(), _week);
    try {
      final rows = [
        ...await widget.repository.getLessonRecords(
          from: range.from,
          to: range.to,
          teacherId: widget.teacherId,
        ),
      ];
      rows.sort((a, b) {
        final day = (a.date ?? DateTime(0)).compareTo(b.date ?? DateTime(0));
        return day != 0
            ? day
            : (a.startTime ?? '').compareTo(b.startTime ?? '');
      });
      if (mounted && request == _request) setState(() => _lessons = rows);
    } catch (_) {
      if (mounted && request == _request) {
        setState(() {
          _lessons = const [];
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final lessons = _lessons;
    final active = [
      for (final lesson in lessons ?? const <TeacherLesson>[])
        if (!lesson.isCancelled) lesson,
    ];
    final withTopic = active.where((x) => x.chosenTopic != null).length;
    final withHomework = active
        .where((x) => x.homeworkCount > 0 || x.noHomework)
        .length;

    final days = <DateTime?, List<TeacherLesson>>{};
    for (final lesson in lessons ?? const <TeacherLesson>[]) {
      days.putIfAbsent(lesson.date, () => []).add(lesson);
    }
    final locale = Localizations.localeOf(context).toLanguageTag();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + widget.bottomInset),
        children: [
          Row(
            children: [
              SegmentedButton<bool>(
                showSelectedIcon: false,
                style: const ButtonStyle(visualDensity: VisualDensity.compact),
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text(l.weekLessonsTomorrow),
                  ),
                  ButtonSegment(value: true, label: Text(l.weekLessonsWeek)),
                ],
                selected: {_week},
                onSelectionChanged: (value) {
                  _week = value.first;
                  _load();
                },
              ),
              const Spacer(),
              if (active.isNotEmpty) ...[
                Tooltip(
                  message: l.weekLessonsTopicChosen,
                  child: _Count(
                    icon: Icons.check_rounded,
                    text: '$withTopic/${active.length}',
                  ),
                ),
                const SizedBox(width: 10),
                Tooltip(
                  message: l.weekLessonsHomeworkSet,
                  child: _Count(
                    icon: Icons.menu_book_rounded,
                    text: '$withHomework/${active.length}',
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          if (lessons == null)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_failed)
            Padding(
              padding: const EdgeInsets.all(40),
              child: Text(
                l.weekLessonsFailed,
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.mutedText),
              ),
            )
          else if (lessons.isEmpty)
            Padding(
              padding: const EdgeInsets.all(40),
              child: Text(
                l.weekLessonsNone,
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.mutedText),
              ),
            )
          else
            for (final MapEntry(key: date, value: list) in days.entries) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 6, top: 4),
                child: Text(
                  date == null
                      ? ''
                      : DateFormat.MMMEd(locale).format(date).toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: colors.mutedText,
                  ),
                ),
              ),
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (final (i, lesson) in list.indexed) ...[
                      if (i > 0) Divider(height: 1, color: colors.line),
                      _LessonRow(
                        lesson: lesson,
                        onTap: lesson.instanceId == null
                            ? null
                            : () async {
                                await widget.onOpen(lesson);
                                if (mounted) _load();
                              },
                      ),
                    ],
                  ],
                ),
              ),
            ],
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final muted = appColorsOf(context).mutedText;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: muted),
        const SizedBox(width: 3),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: muted,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({required this.lesson, required this.onTap});

  final TeacherLesson lesson;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final cancelled = lesson.isCancelled;
    final plan = lesson.planWeek;
    const green = Color(0xFF047857);
    const amber = Color(0xFFD97706);

    final Widget topic;
    if (lesson.chosenTopic case final chosen?) {
      topic = Row(
        children: [
          const Icon(Icons.check_rounded, size: 14, color: green),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              chosen,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, color: green),
            ),
          ),
        ],
      );
    } else if ((plan?.topic ?? '').isNotEmpty) {
      topic = Text(
        'W${plan!.weekNo} · ${plan.topic}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 14, color: colors.mutedText),
      );
    } else {
      topic = Tooltip(
        message: l.weekLessonsNoTopic,
        child: const Align(
          alignment: Alignment.centerLeft,
          child: Icon(Icons.error_outline_rounded, size: 15, color: amber),
        ),
      );
    }

    final Widget? homework = cancelled
        ? null
        : lesson.homeworkCount > 0
        ? Tooltip(
            message: l.weekLessonsHomeworkSet,
            child: const Icon(Icons.menu_book_rounded, size: 18, color: green),
          )
        : lesson.noHomework
        ? Tooltip(
            message: l.weekLessonsNoHomework,
            child: Icon(
              Icons.remove_rounded,
              size: 18,
              color: colors.mutedText,
            ),
          )
        : Tooltip(
            message: l.weekLessonsHomeworkMissing,
            child: const Icon(Icons.menu_book_outlined, size: 18, color: amber),
          );

    return Opacity(
      opacity: cancelled ? 0.5 : 1,
      child: InkWell(
        key: ValueKey('week-lesson-${lesson.instanceId}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              SizedBox(
                width: 44,
                child: Text(
                  (lesson.startTime ?? '').length >= 5
                      ? lesson.startTime!.substring(0, 5)
                      : '',
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.mutedText,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              SizedBox(
                width: 56,
                child: Text(
                  lesson.classLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson.subject,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.mutedText,
                        decoration: cancelled
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    topic,
                  ],
                ),
              ),
              if (homework != null) ...[const SizedBox(width: 8), homework],
            ],
          ),
        ),
      ),
    );
  }
}
