import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../shared/lesson_tags.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../MyLessons/lesson_points_repository.dart';
import '../application/lessons_outbox.dart';
import '../domain/day_rows.dart';
import '../domain/lessons_repository.dart';
import 'grading_sheet_page.dart';
import 'plan_week_badge.dart';
import 'package:one_org_staff/shared/app_toast.dart';

const _emerald = Color(0xFF059669);
const _amber = Color(0xFFB45309);

class LessonsPage extends StatefulWidget {
  const LessonsPage({
    super.key,
    required this.repository,
    required this.outbox,
    required this.loadAcademicYears,
    this.bottomInset = 0,
    this.initialDate,
    this.branchNames = const {},
    this.activeBranchId,
  });

  /// Branch names by id, to label lessons at another branch.
  final Map<int, String> branchNames;
  final int? activeBranchId;

  /// The day to open on; today when null.
  final DateTime? initialDate;
  final LessonsRepository repository;
  final LessonsOutbox outbox;
  final Future<List<AcademicYearEntry>> Function() loadAcademicYears;
  final double bottomInset;

  @override
  State<LessonsPage> createState() => _LessonsPageState();
}

class _LessonsPageState extends State<LessonsPage> {
  late DateTime _date = _dayOf(widget.initialDate ?? DateTime.now());
  late Future<LessonDay> _day = widget.repository.getDay(_date);
  List<BellPeriod> _periods = const [];
  int? _academicYearId;
  OfflinePackInfo? _offlinePack;
  bool _preparingOffline = false;
  Timer? _clock;
  late final StreamSubscription<int> _uploaded;

  /// The now line, to scroll to when today opens mid-day.
  final _nowKey = GlobalKey();
  DateTime? _scrolledFor;

  /// Department tasks due after the shown day, listed above its lessons: a
  /// task shows on every day (today on) until its deadline day, where it
  /// sits on the timeline instead.
  late Future<List<ScheduleTask>> _upcoming = _loadUpcoming();

  /// Task copies sent for confirmation (or taken back) since the day loaded.
  final Map<int, String> _taskDone = {};
  final Map<int, String> _taskReason = {};
  int? _taskPending;

  /// The shown day is today or later.
  bool get _showUpcoming => !_date.isBefore(_dayOf(DateTime.now()));

  Future<List<ScheduleTask>> _loadUpcoming() => !_showUpcoming
      ? Future.value(const <ScheduleTask>[])
      : widget.repository
            .getUpcomingTasks(_date.add(const Duration(days: 1)))
            .catchError((Object _) => const <ScheduleTask>[]);

  ScheduleTask _withLocalDone(ScheduleTask task) =>
      _taskDone.containsKey(task.id)
      ? task.withStatus(_taskDone[task.id]!, comment: _taskReason[task.id])
      : task;

  /// Turns a task down: asks why, and the report goes to the HOD.
  Future<void> _rejectTask(ScheduleTask task) async {
    if (_taskPending != null || task.cancelled || task.done || task.rejected) {
      return;
    }
    final l = AppLocalizations.of(context);
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => _RejectTaskDialog(title: task.title),
    );
    if (reason == null || !mounted) return;
    setState(() => _taskPending = task.id);
    try {
      await widget.repository.rejectTask(task.id, reason);
      _taskDone[task.id] = 'rejected';
      _taskReason[task.id] = reason;
      if (mounted) showToast(context, l.taskRejectedToast);
    } catch (_) {
      if (mounted) {
        showToast(context, l.taskUpdateFailed, kind: ToastKind.error);
      }
    }
    if (mounted) setState(() => _taskPending = null);
  }

  Future<void> _toggleTask(ScheduleTask task) async {
    if (_taskPending != null || task.cancelled) return;
    final l = AppLocalizations.of(context);
    // A confirmed copy stays done; only whoever gave the task can change it.
    if (task.done) {
      showToast(context, l.taskAlreadyConfirmed);
      return;
    }
    final finish = !task.waiting;
    setState(() => _taskPending = task.id);
    try {
      await widget.repository.setTaskDone(task.id, finish);
      _taskDone[task.id] = finish ? 'pending' : 'todo';
      if (mounted) {
        showToast(
          context,
          finish ? l.taskSentForConfirmation : l.taskTakenBack,
          kind: finish ? ToastKind.success : ToastKind.info,
        );
      }
    } catch (_) {
      if (mounted) {
        showToast(context, l.taskUpdateFailed, kind: ToastKind.error);
      }
    }
    if (mounted) setState(() => _taskPending = null);
  }

  static DateTime _dayOf(DateTime time) =>
      DateTime(time.year, time.month, time.day);

  bool get _isToday => _date == _dayOf(DateTime.now());

  @override
  void initState() {
    super.initState();
    unawaited(_loadOfflinePack());
    _loadPeriods();
    // Keeps the "Now" highlight moving while the page stays open.
    _clock = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted && _isToday) setState(() {});
    });
    widget.outbox.addListener(_outboxChanged);
    // Done marks come from the server once a lesson's saves have reached it.
    _uploaded = widget.outbox.uploaded.listen((id) {
      if (mounted && widget.outbox.waitingFor(id).isEmpty) _refresh();
    });
  }

  void _outboxChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _clock?.cancel();
    _uploaded.cancel();
    widget.outbox.removeListener(_outboxChanged);
    super.dispose();
  }

  Future<void> _loadPeriods() async {
    final date = _date;
    int? yearId;
    try {
      final years = await widget.loadAcademicYears();
      if (years.isNotEmpty) {
        yearId = years
            .firstWhere((entry) => entry.isActive, orElse: () => years.first)
            .id;
      }
    } catch (_) {
      // Offline: the bell schedule kept on the phone is used.
    }
    try {
      final periods = await widget.repository.getPeriods(
        academicYearId: yearId,
        date: date,
      );
      if (mounted && date == _date) {
        setState(() {
          _periods = periods;
          _academicYearId = yearId;
        });
      }
    } catch (_) {
      // The standard school day stands in for an unreadable bell schedule.
    }
    unawaited(_prepareOfflinePack(academicYearId: yearId));
  }

  Future<void> _loadOfflinePack() async {
    final repository = widget.repository;
    if (repository is! OfflineLessonsPreparer) return;
    final preparer = repository as OfflineLessonsPreparer;
    final info = await preparer.readOfflinePack();
    if (mounted && !_preparingOffline) setState(() => _offlinePack = info);
  }

  Future<void> _prepareOfflinePack({
    int? academicYearId,
    bool force = false,
  }) async {
    final repository = widget.repository;
    if (repository is! OfflineLessonsPreparer) return;
    final preparer = repository as OfflineLessonsPreparer;
    if (mounted) setState(() => _preparingOffline = true);
    try {
      final info = await preparer.prepareOffline(
        academicYearId: academicYearId ?? _academicYearId,
        force: force,
      );
      if (mounted) setState(() => _offlinePack = info);
    } catch (_) {
      // Offline preparation must never block the lesson list.
    } finally {
      if (mounted) setState(() => _preparingOffline = false);
    }
  }

  void _goTo(DateTime date) {
    setState(() {
      _date = _dayOf(date);
      _day = widget.repository.getDay(_date);
      _upcoming = _loadUpcoming();
    });
    _loadPeriods();
  }

  Future<void> _refresh() {
    final next = widget.repository.getDay(_date);
    setState(() {
      _day = next;
      _upcoming = _loadUpcoming();
      _taskDone.clear();
      _taskReason.clear();
    });
    return next.then((_) {}, onError: (_) {});
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(_date.year - 2),
      lastDate: DateTime(_date.year + 2),
    );
    if (picked != null) _goTo(picked);
  }

  Future<void> _open(TeacherLesson lesson) async {
    // Lunch duty is on the schedule but has nothing to mark.
    if (lesson.isLunchDuty) return;
    final instanceId = lesson.instanceId;
    if (instanceId == null) {
      showToast(
        context,
        AppLocalizations.of(context).noLessonRecord,
        kind: ToastKind.warning,
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GradingSheetPage(
          repository: widget.repository,
          outbox: widget.outbox,
          lessonId: instanceId,
          fallbackTitle: lesson.fullClassLabel ?? lesson.classLabel,
          fallbackSubject: lesson.subject,
        ),
      ),
    );
    // The done marks on the row come from what was just saved.
    if (mounted) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final dateLabel = DateFormat.MMMEd(locale).format(_date);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 6, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l.mySchedule,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (!_isToday)
                TextButton(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  onPressed: () => _goTo(DateTime.now()),
                  child: Text(l.today),
                ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: () =>
                    _goTo(DateTime(_date.year, _date.month, _date.day - 1)),
              ),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 2,
                    vertical: 6,
                  ),
                  child: Text(
                    dateLabel,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: () =>
                    _goTo(DateTime(_date.year, _date.month, _date.day + 1)),
              ),
              IconButton(
                tooltip: l.offlinePrepareLessons,
                visualDensity: VisualDensity.compact,
                onPressed: _preparingOffline
                    ? null
                    : () => _prepareOfflinePack(
                        academicYearId: _academicYearId,
                        force: true,
                      ),
                icon: _preparingOffline
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.download_for_offline_outlined),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
          child: Text(
            _preparingOffline
                ? l.offlinePreparingLessons
                : _offlinePack == null
                ? l.offlinePackMissing
                : l.offlinePackReady(
                    _offlinePack!.lessonCount,
                    DateFormat.MMMd(locale).format(_offlinePack!.through),
                    DateFormat.Hm(locale).format(_offlinePack!.preparedAt),
                  ),
            style: TextStyle(
              fontSize: 11,
              color: appColorsOf(context).mutedText,
            ),
          ),
        ),
        Expanded(
          child: FutureBuilder<LessonDay>(
            key: ValueKey(_date),
            future: _day,
            builder: (context, snapshot) {
              // A reload of the same day keeps its lessons on screen.
              if (snapshot.connectionState != ConnectionState.done &&
                  !snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.connectionState == ConnectionState.done &&
                  snapshot.hasError) {
                return _Message(
                  text: l.loadLessonsFailed,
                  action: OutlinedButton(
                    onPressed: _refresh,
                    child: Text(l.retry),
                  ),
                );
              }
              final day = snapshot.data!;
              final layout = layoutDay(_periods, day);
              final dayTasks = placeTasks(layout, [
                for (final task in day.tasks) _withLocalDone(task),
              ]);
              final isEmptyDay = day.lessons.isEmpty && day.meetings.isEmpty;
              final now = DateTime.now();
              final nowMinutes = _isToday ? now.hour * 60 + now.minute : null;
              // Opening today mid-day lands on the current time, not period 1.
              if (nowMinutes != null && _scrolledFor != _date) {
                _scrolledFor = _date;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  final target = _nowKey.currentContext;
                  if (target != null && target.mounted) {
                    Scrollable.ensureVisible(target, alignment: 0.4);
                  }
                });
              }
              return RefreshIndicator(
                onRefresh: _refresh,
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    8,
                    2,
                    10,
                    widget.bottomInset + 8,
                  ),
                  children: [
                    if (_showUpcoming)
                      FutureBuilder<List<ScheduleTask>>(
                        future: _upcoming,
                        builder: (context, upcoming) {
                          final tasks = [
                            for (final task in upcoming.data ?? const [])
                              _withLocalDone(task),
                          ];
                          if (tasks.isEmpty) return const SizedBox.shrink();
                          return _TaskList(
                            title: l.tasksUpcoming,
                            tasks: tasks,
                            pending: _taskPending,
                            onToggle: _toggleTask,
                            onReject: _rejectTask,
                            showDate: true,
                          );
                        },
                      ),
                    if (isEmptyDay)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 4, 0, 8),
                        child: Text(
                          l.noLessonsOn(dateLabel),
                          style: TextStyle(
                            fontSize: 13,
                            color: appColorsOf(context).mutedText,
                          ),
                        ),
                      ),
                    _DayTimeline(
                      layout: layout,
                      nowMinutes: nowMinutes,
                      nowKey: _nowKey,
                      onOpen: _open,
                      outbox: widget.outbox,
                      branchOf: _branchLabel(layout),
                      taskRows: dayTasks.rows,
                      taskPending: _taskPending,
                      onToggleTask: _toggleTask,
                      onRejectTask: _rejectTask,
                    ),
                    if (dayTasks.later.isNotEmpty)
                      _TaskList(
                        title: _isToday ? l.tasksDueToday : l.tasksDueThisDay,
                        tasks: dayTasks.later,
                        pending: _taskPending,
                        onToggle: _toggleTask,
                        onReject: _rejectTask,
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

extension on _LessonsPageState {
  /// A teacher at two branches sees which one each lesson is at: on every
  /// lesson once the day spans branches, else only on another branch's.
  String? Function(TeacherLesson) _branchLabel(DayLayout layout) {
    final ids = {
      for (final placed in layout.items) ?placed.item.lesson?.branchId,
    };
    final active = widget.activeBranchId;
    final away = active != null && ids.any((id) => id != active);
    if (!away && ids.length < 2) return (_) => null;
    return (lesson) =>
        lesson.branchId == null ? null : widget.branchNames[lesson.branchId];
  }
}

String _clock24(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
    '${(minutes % 60).toString().padLeft(2, '0')}';

/// Vertical scale of the day, as on the web: a 45-minute period is ~52 px,
/// or ~86 px when lessons carry the weekly graded count.
const _pxPerMinute = 1.15;
const _pxPerMinuteWithCounts = 1.9;
const _gutter = 56.0;
const _nowRed = Color(0xFFEF4444);
const _violet = Color(0xFF7C3AED);
const _meetingAmber = Color(0xFFD97706);

/// The day on one time scale, like the web's `DaySchedule`: every bell period
/// drawn whether or not you teach it, your lessons laid over theirs, and a
/// red line at the current time.
class _DayTimeline extends StatelessWidget {
  const _DayTimeline({
    required this.layout,
    required this.nowMinutes,
    required this.nowKey,
    required this.onOpen,
    required this.outbox,
    required this.branchOf,
    this.taskRows = const [],
    this.taskPending,
    this.onToggleTask,
    this.onRejectTask,
  });

  final String? Function(TeacherLesson) branchOf;
  final List<TaskRow> taskRows;
  final int? taskPending;
  final ValueChanged<ScheduleTask>? onToggleTask;
  final ValueChanged<ScheduleTask>? onRejectTask;
  final DayLayout layout;
  final int? nowMinutes;
  final Key nowKey;
  final ValueChanged<TeacherLesson> onOpen;
  final LessonsOutbox outbox;

  double get _scale =>
      layout.items.any(
        (placed) => placed.item.lesson?.showsWeeklyCount ?? false,
      )
      ? _pxPerMinuteWithCounts
      : _pxPerMinute;

  double _base(int minutes) =>
      (minutes.clamp(layout.start, layout.end) - layout.start) * _scale;

  /// Each task row gets its own band at its minute, pushing what comes after
  /// it down: [_y] is where something starting at [minutes] goes (below a
  /// band there), [_yEnd] where something ending there stops (above it).
  double _y(int minutes) =>
      _base(minutes) +
      _taskBand * taskRows.where((row) => row.at <= minutes).length;

  double _yEnd(int minutes) =>
      _base(minutes) +
      _taskBand * taskRows.where((row) => row.at < minutes).length;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final now = nowMinutes;
    final showNow = now != null && now >= layout.start && now <= layout.end;
    const tabular = [FontFeature.tabularFigures()];

    return LayoutBuilder(
      builder: (context, constraints) {
        final laneWidth = constraints.maxWidth - _gutter;
        return SizedBox(
          height: _y(layout.end) + 2,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (final period in layout.periods)
                () {
                  final past = now != null && period.end <= now;
                  final taught = layout.taught(period);
                  // A task band inside it: labels go to its top, clear of the band.
                  final split = taskRows.any(
                    (row) => row.at > period.start && row.at < period.end,
                  );
                  final labelTop = taught || split;
                  final timeColor = past
                      ? colors.mutedText.withValues(alpha: 0.55)
                      : colors.mutedText;
                  final top = _y(period.start);
                  return Positioned(
                    top: top,
                    height: _yEnd(period.end) - top,
                    left: 0,
                    right: 0,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: _gutter,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8),
                            // Shrinks rather than overflow with large fonts.
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: labelTop
                                  ? Alignment.topRight
                                  : Alignment.centerRight,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisAlignment: labelTop
                                    ? MainAxisAlignment.start
                                    : MainAxisAlignment.center,
                                children: [
                                  Text(
                                    _clock24(period.start),
                                    style: TextStyle(
                                      fontSize: taught ? 12 : 11,
                                      fontWeight: taught
                                          ? FontWeight.w700
                                          : FontWeight.w400,
                                      color: timeColor,
                                      fontFeatures: tabular,
                                    ),
                                  ),
                                  if (taught) ...[
                                    Text(
                                      _clock24(period.end),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: timeColor,
                                        fontFeatures: tabular,
                                      ),
                                    ),
                                    Text(
                                      l.periodShort(period.number),
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: colors.mutedText.withValues(
                                          alpha: 0.7,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            alignment: split
                                ? Alignment.topLeft
                                : Alignment.centerLeft,
                            padding: split
                                ? const EdgeInsets.fromLTRB(8, 2, 8, 0)
                                : const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: colors.line.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: taught
                                ? null
                                : Text(
                                    l.periodShort(period.number),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: timeColor,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  );
                }(),
              for (final placed in layout.items)
                () {
                  final item = placed.item;
                  final width = laneWidth / placed.columns;
                  final gap = placed.column > 0 ? 2.0 : 0.0;
                  final height = _yEnd(item.end) - _y(item.start) - 2;
                  final card = item.meeting != null
                      ? _MeetingCard(meeting: item.meeting!)
                      : _LessonCard(
                          item: item,
                          nowMinutes: now,
                          waiting: outbox
                              .waitingFor(item.lesson!.instanceId ?? -1)
                              .map((entry) => entry.kind)
                              .toSet(),
                          branch: branchOf(item.lesson!),
                          onTap: () => onOpen(item.lesson!),
                        );
                  return Positioned(
                    top: _y(item.start) + 1,
                    height: height,
                    left: _gutter + width * placed.column + gap,
                    width: width - gap,
                    // A short slot shows the top of its card, like the web.
                    child: height >= _cardMinHeight
                        ? card
                        : ClipRect(
                            child: OverflowBox(
                              alignment: Alignment.topCenter,
                              minHeight: _cardMinHeight,
                              maxHeight: _cardMinHeight,
                              child: card,
                            ),
                          ),
                  );
                }(),
              // Department tasks at their deadline, between the lessons.
              for (final row in taskRows)
                Positioned(
                  top: _yEnd(row.at) + (_taskBand - 22) / 2,
                  height: 22,
                  left: _gutter,
                  right: 0,
                  child: Row(
                    children: [
                      for (final task in row.tasks)
                        Flexible(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: _TaskChip(
                              task: task,
                              pending: taskPending == task.id,
                              onTap: onToggleTask == null
                                  ? null
                                  : () => onToggleTask!(task),
                              onLongPress: onRejectTask == null
                                  ? null
                                  : () => onRejectTask!(task),
                            ),
                          ),
                        ),
                      Expanded(
                        child: Container(
                          height: 1,
                          color: _taskRose.withValues(alpha: 0.35),
                        ),
                      ),
                    ],
                  ),
                ),
              if (showNow)
                Positioned(
                  key: nowKey,
                  top: _y(now) - 9,
                  height: 18,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    child: Row(
                      children: [
                        SizedBox(
                          width: _gutter - 4,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _nowRed,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                _clock24(now),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  fontFeatures: tabular,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: _nowRed,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Expanded(child: Container(height: 2, color: _nowRed)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// The height a lesson card needs for its two lines.
const _cardMinHeight = 46.0;

String _duration(AppLocalizations l, int minutes) {
  if (minutes < 60) return l.durationMinutes(minutes);
  final rest = minutes % 60;
  return rest == 0
      ? l.durationHours(minutes ~/ 60)
      : l.durationHoursMinutes(minutes ~/ 60, rest);
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({
    required this.item,
    required this.nowMinutes,
    required this.waiting,
    required this.onTap,
    this.branch,
  });

  /// The branch's name when the day spans branches.
  final String? branch;
  final DayItem item;
  final int? nowMinutes;

  /// What of this lesson is still on the phone.
  final Set<UploadKind> waiting;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final lesson = item.lesson!;
    final cancelled = lesson.isCancelled;
    if (lesson.isLunchDuty) {
      // On the schedule but nothing to mark, so no arrow, in the web's violet.
      final past = nowMinutes != null && item.end <= nowMinutes!;
      return Opacity(
        opacity: past ? 0.62 : 1,
        child: Container(
          alignment: Alignment.topLeft,
          padding: const EdgeInsets.fromLTRB(10, 6, 8, 6),
          decoration: BoxDecoration(
            color: _violet.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _violet.withValues(alpha: 0.3)),
          ),
          child: Text(
            l.lunchDuty,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _violet,
            ),
          ),
        ),
      );
    }
    final now = nowMinutes;
    final isNow =
        now != null && !cancelled && item.start <= now && now < item.end;
    final past = now != null && item.end <= now;
    final scorable = lesson.instanceId != null;
    final attendanceDone =
        lesson.attendanceTaken || waiting.contains(UploadKind.attendance);
    final gradesDone =
        lesson.gradesEntered > 0 || waiting.contains(UploadKind.grades);
    final showMarks =
        scorable &&
        !cancelled &&
        (past || isNow || attendanceDone || gradesDone);
    final muted = colors.mutedText;

    final chips = <Widget>[
      if (branch != null)
        Row(
          key: const ValueKey('lesson-branch'),
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.apartment_rounded, size: 12, color: muted),
            const SizedBox(width: 2),
            Text(branch!, style: TextStyle(fontSize: 12, color: muted)),
          ],
        ),
      if (lesson.room != null)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.place_outlined, size: 12, color: muted),
            const SizedBox(width: 1),
            Text(lesson.room!, style: TextStyle(fontSize: 12, color: muted)),
          ],
        ),
      // The server often names a subject's subgroup after the subject itself.
      if (lesson.subgroup != null &&
          lesson.subgroup!.toLowerCase() != lesson.subject.toLowerCase())
        Text(lesson.subgroup!, style: TextStyle(fontSize: 12, color: muted)),
      if (lesson.tags.isNotEmpty)
        LessonTags(tags: lesson.tags, labWeek: lesson.labWeek),
      if (lesson.isTest)
        Tooltip(
          message: lesson.testName ?? l.openTestGrades,
          child: _Tag(text: l.testLabel, color: const Color(0xFF6D28D9)),
        ),
      if (lesson.isSubstitution) _Tag(text: l.substitution, color: _amber),
      if (cancelled) _Tag(text: l.cancelled, color: muted),
    ];

    final lab = cancelled ? null : labTint(lesson.tags);
    return Opacity(
      opacity: past || cancelled ? 0.62 : 1,
      child: Material(
        color: isNow
            ? colors.softBg
            : lab != null
            ? Color.alphaBlend(lab.withValues(alpha: 0.08), colors.card)
            : colors.card,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isNow
                    ? colors.accent.solid
                    : lab?.withValues(alpha: 0.45) ?? colors.border,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 3,
                  height: double.infinity,
                  constraints: const BoxConstraints(minHeight: 46),
                  decoration: BoxDecoration(
                    color: isNow ? colors.accent.solid : lab ?? colors.ring,
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(8),
                    ),
                  ),
                ),
                Expanded(
                  // A slot shorter than its text (large fonts) is clipped,
                  // not overflowed.
                  child: ClipRect(
                    child: OverflowBox(
                      alignment: Alignment.centerLeft,
                      maxHeight: double.infinity,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(8, 5, 6, 5),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Text(
                                  lesson.classLabel,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    decoration: cancelled
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          lesson.isLunchDuty
                                              ? l.lunchDuty
                                              : lesson.subject.isEmpty
                                              ? l.untitled
                                              : lesson.subject,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                      if (lesson.planWeek case final week?
                                          when (week.topic ?? '')
                                              .isNotEmpty) ...[
                                        const SizedBox(width: 6),
                                        Flexible(
                                          flex: 2,
                                          child: PlanWeekBadge(week: week),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                if (isNow)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.accent.solid,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      l.nowFor(_duration(l, item.end - now)),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            if (lesson.showsWeeklyCount)
                              Text(
                                l.gradedTimesThisWeek(lesson.gradedThisWeek!),
                                style: TextStyle(fontSize: 12, color: muted),
                              ),
                            if (chips.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Wrap(
                                spacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: chips,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (waiting.isNotEmpty)
                  const Padding(
                    padding: EdgeInsets.only(right: 3),
                    child: Icon(
                      Icons.cloud_upload_outlined,
                      size: 15,
                      color: _amber,
                    ),
                  ),
                if (showMarks) ...[
                  Icon(
                    Icons.how_to_reg_rounded,
                    size: 15,
                    color: attendanceDone ? _emerald : colors.line,
                  ),
                  if (lesson.isGraded && lesson.gradesDraft) ...[
                    const SizedBox(width: 3),
                    Tooltip(
                      message: l.draftHint,
                      child: const Icon(
                        Icons.edit_note_rounded,
                        size: 16,
                        color: _amber,
                      ),
                    ),
                  ] else if (!lesson.showsWeeklyCount && lesson.isGraded) ...[
                    const SizedBox(width: 3),
                    Icon(
                      Icons.assignment_turned_in_outlined,
                      size: 15,
                      color: gradesDone ? _emerald : colors.line,
                    ),
                  ],
                ],
                Padding(
                  padding: const EdgeInsets.only(left: 2, right: 4),
                  child: Icon(
                    scorable
                        ? Icons.chevron_right_rounded
                        : Icons.edit_off_outlined,
                    size: scorable ? 18 : 14,
                    color: colors.line,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MeetingCard extends StatelessWidget {
  const _MeetingCard({required this.meeting});

  final TeacherMeeting meeting;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: _meetingAmber.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _meetingAmber.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            meeting.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          Text(
            meeting.room == null ? l.meeting : '${l.meeting} · ${meeting.room}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: colors.mutedText),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 10), action!],
          ],
        ),
      ),
    );
  }
}

const _taskRose = Color(0xFFE11D48);
const _taskAmber = Color(0xFFD97706);

/// Height of the band a row of tasks gets between the lessons.
const _taskBand = 30.0;

/// A department task on the timeline, at its deadline: tap to mark your own
/// copy done (or reopen it).
class _TaskChip extends StatelessWidget {
  const _TaskChip({
    required this.task,
    required this.pending,
    required this.onTap,
    this.onLongPress,
  });

  final ScheduleTask task;
  final bool pending;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final quiet = task.done || task.cancelled;
    final tint = quiet
        ? colors.mutedText
        : task.waiting
        ? _taskAmber
        : task.rejected
        ? _taskRejected
        : _taskRose;
    return Material(
      color: quiet ? colors.card : tint.withValues(alpha: 0.10),
      shape: StadiumBorder(
        side: BorderSide(color: tint.withValues(alpha: 0.35)),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: task.cancelled ? null : onTap,
        onLongPress: task.cancelled ? null : onLongPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              pending
                  ? SizedBox(
                      width: 13,
                      height: 13,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.6,
                        color: tint,
                      ),
                    )
                  : Icon(
                      task.done
                          ? Icons.check_box_rounded
                          : task.waiting
                          ? Icons.schedule_rounded
                          : task.rejected
                          ? Icons.cancel_outlined
                          : Icons.check_box_outline_blank_rounded,
                      size: 14,
                      color: task.done ? const Color(0xFF10B981) : tint,
                    ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  task.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: tint,
                    decoration: quiet ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
              if (task.dueTime != null) ...[
                const SizedBox(width: 4),
                Text(
                  task.dueTime!,
                  style: TextStyle(
                    fontSize: 11,
                    color: tint.withValues(alpha: 0.75),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
              if (task.waiting) ...[
                const SizedBox(width: 4),
                Text(
                  l.taskWaiting,
                  style: TextStyle(fontSize: 11, color: tint),
                ),
              ],
              if (task.high && !quiet && !task.waiting && !task.rejected) ...[
                const SizedBox(width: 4),
                Text(
                  l.taskHigh,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFB91C1C),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Tasks listed under the day: the day's ones that don't sit between the
/// lessons, or (today) the ones due later, with their date.
class _TaskList extends StatelessWidget {
  const _TaskList({
    required this.title,
    required this.tasks,
    required this.pending,
    required this.onToggle,
    this.onReject,
    this.showDate = false,
  });

  final String title;
  final List<ScheduleTask> tasks;
  final int? pending;
  final ValueChanged<ScheduleTask> onToggle;

  /// Long-press: turn the task down with a report.
  final ValueChanged<ScheduleTask>? onReject;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    String when(ScheduleTask task) {
      if (task.cancelled) return l.taskCancelled;
      if (task.rejected) return l.taskRejected(task.comment ?? '');
      if (!task.done && !task.waiting && task.returnNote != null) {
        return l.taskSentBack(task.returnNote!);
      }
      final date = showDate && task.dueDate != null
          ? DateFormat('EEE d MMM').format(DateTime.parse(task.dueDate!))
          : null;
      return [?date, ?task.dueTime, ?task.department].join(' · ');
    }

    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
            child: Row(
              children: [
                const Icon(Icons.checklist_rounded, size: 14, color: _taskRose),
                const SizedBox(width: 6),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: colors.mutedText,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${tasks.length}',
                  style: TextStyle(fontSize: 12, color: colors.mutedText),
                ),
              ],
            ),
          ),
          for (final task in tasks)
            InkWell(
              onTap: task.cancelled ? null : () => onToggle(task),
              onLongPress: task.cancelled || onReject == null
                  ? null
                  : () => onReject!(task),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                child: Row(
                  children: [
                    pending == task.id
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 1.8),
                          )
                        : Icon(
                            task.done
                                ? Icons.check_box_rounded
                                : task.waiting
                                ? Icons.schedule_rounded
                                : task.rejected
                                ? Icons.cancel_outlined
                                : Icons.check_box_outline_blank_rounded,
                            size: 18,
                            color: task.done
                                ? const Color(0xFF10B981)
                                : task.waiting
                                ? _taskAmber
                                : task.rejected
                                ? _taskRejected
                                : colors.mutedText,
                          ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        task.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: task.done || task.cancelled
                              ? FontWeight.w400
                              : FontWeight.w600,
                          color: task.done || task.cancelled
                              ? colors.mutedText
                              : null,
                          decoration: task.done || task.cancelled
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                    if (task.waiting) ...[
                      Text(
                        l.taskWaiting,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _taskAmber,
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    if (task.done && task.points != null) ...[
                      Text(
                        '${task.points! > 0 ? '+' : ''}${task.points}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF10B981),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    if (task.high &&
                        !task.done &&
                        !task.waiting &&
                        !task.rejected &&
                        !task.cancelled) ...[
                      Text(
                        l.taskHigh,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFB91C1C),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Text(
                      when(task),
                      style: TextStyle(fontSize: 12, color: colors.mutedText),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

const _taskRejected = Color(0xFFDC2626);

/// Asks why a task is turned down; answers the trimmed reason.
class _RejectTaskDialog extends StatefulWidget {
  const _RejectTaskDialog({required this.title});

  final String title;

  @override
  State<_RejectTaskDialog> createState() => _RejectTaskDialogState();
}

class _RejectTaskDialogState extends State<_RejectTaskDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final reason = _reason.text.trim();
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: const ValueKey('task-reject-reason'),
        controller: _reason,
        autofocus: true,
        minLines: 3,
        maxLines: 5,
        maxLength: 2000,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: l.taskRejectHint,
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(
          key: const ValueKey('task-reject-send'),
          style: FilledButton.styleFrom(backgroundColor: _taskRejected),
          onPressed: reason.isEmpty
              ? null
              : () => Navigator.pop(context, reason),
          child: Text(l.taskRejectSend),
        ),
      ],
    );
  }
}
