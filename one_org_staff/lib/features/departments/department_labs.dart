import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/api_client.dart';
import '../../shared/app_toast.dart';
import '../../shared/staff_context.dart';
import '../../shared/sub_page.dart';

/// The lab modes a lesson can have, strongest first.
const labModes = ['lab', 'lab_req', 'practical'];

/// Whether a department's name reads like a science one, which is when the
/// web shows its Labs tile.
bool departmentHasLabs(String name) =>
    RegExp('scien|lab|bio|chem|phys', caseSensitive: false).hasMatch(name);

/// The timetable entries of one taught lesson: same teacher, subject, day,
/// period and lab settings (so a class without the lab stays its own row).
@visibleForTesting
class LabLesson {
  LabLesson._(this.key, Map<String, dynamic> e)
    : day = asInt(e['day']) ?? 0,
      timeId = asInt(e['time_id']) ?? 0,
      teacherId = asInt(e['teacher_id']),
      teacher = asStr(e['teacher']) ?? '—',
      subject = asStr(e['subject']) ?? '',
      mode = _modeOf(e),
      week = asStr(e['lab_week']),
      after = _tags(e).contains('after');

  final String key;
  final int day;
  final int timeId;
  final int? teacherId;
  final String teacher;
  final String subject;
  final String? mode;
  final String? week;
  final bool after;
  final List<Map<String, dynamic>> entries = [];

  String get classes => entries.map((e) => e['group'] ?? '').join('+');
  bool inWeek(String week) => this.week == null || this.week == week;

  static List<String> _tags(Map<String, dynamic> e) =>
      (e['tags'] as List? ?? const []).map((t) => '$t').toList();
  static String? _modeOf(Map<String, dynamic> e) {
    final tags = _tags(e);
    return labModes.where(tags.contains).firstOrNull;
  }

  static List<LabLesson> group(List<Map<String, dynamic>> entries) {
    final map = <String, LabLesson>{};
    for (final e in entries) {
      final key = [
        e['teacher_id'],
        e['subject_id'],
        e['day'],
        e['time_id'],
        _modeOf(e),
        e['lab_week'],
        _tags(e).contains('after'),
      ].join(':');
      map.putIfAbsent(key, () => LabLesson._(key, e)).entries.add(e);
    }
    return map.values.toList();
  }
}

const _short = {
  'Biology': 'Bio',
  'Chemistry': 'Chem',
  'Physics': 'Phys',
  'Science': 'Sci',
  'Physics/Biology': 'Phys/Bio',
};
String _shortSubject(String s) => _short[s] ?? s;
String _firstName(String name) => name.split(' ').first;
String _hhmm(Object? t) {
  final s = '${t ?? ''}';
  return s.length > 5 ? s.substring(0, 5) : s;
}

// One tint per teacher.
const _tints = <MaterialColor>[
  Colors.blue,
  Colors.teal,
  Colors.amber,
  Colors.pink,
  Colors.lightBlue,
  Colors.indigo,
  Colors.green,
  Colors.blueGrey,
];

/// Background, text and border for a teacher's tint in the current mode.
(Color, Color, Color) _tint(BuildContext context, MaterialColor? c) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  final base = c ?? Colors.grey;
  return dark
      ? (base.withValues(alpha: 0.2), base.shade200, base.shade700)
      : (base.shade50, base.shade800, base.shade200);
}

IconData _modeIcon(String mode) => switch (mode) {
  'lab' => Icons.science_outlined,
  'lab_req' => Icons.emergency_outlined,
  _ => Icons.biotech_outlined,
};

Color _modeColor(String mode) => switch (mode) {
  'lab' => const Color(0xFF047857),
  'lab_req' => const Color(0xFF0369A1),
  _ => const Color(0xFF4338CA),
};

String _modeTitle(AppLocalizations l, String mode) => switch (mode) {
  'lab' => l.deptLabRoom,
  'lab_req' => l.deptLabOnRequest,
  _ => l.deptLabPractical,
};

/// The science lab's week (Week A / B), the web's `DepartmentLabs`: the
/// department's lessons that use the lab room, borrow lab kit in their
/// classroom or hold a practical there, one row per day and one column per
/// period, tinted by teacher. Heads and deputies tap a period to set its
/// lessons' lab mode, week and "+ after" (`/departments/:id/labs`).
class DepartmentLabsPage extends StatefulWidget {
  const DepartmentLabsPage({
    super.key,
    required this.ctx,
    required this.departmentId,
  });

  final StaffContext ctx;
  final int departmentId;

  @override
  State<DepartmentLabsPage> createState() => _DepartmentLabsPageState();
}

class _DepartmentLabsPageState extends State<DepartmentLabsPage> {
  Map<String, dynamic>? _data;
  List<LabLesson> _lessons = const [];
  Object? _error;
  String? _week;
  int? _teacherId;

  String get _path => '/departments/${widget.departmentId}/labs';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final body = await widget.ctx.api.get(_path);
      final data = body is Map && body['result'] is Map
          ? ApiClient.one(body)
          : (body is Map ? Map<String, dynamic>.from(body) : null);
      if (!mounted || data == null) return;
      setState(() {
        _data = data;
        _lessons = LabLesson.group(_list(data, 'entries'));
        _week ??= asStr(data['current_week']) ?? 'A';
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  static List<Map<String, dynamic>> _list(Map<String, dynamic>? d, String k) =>
      (d?[k] as List? ?? const [])
          .whereType<Map>()
          .map(Map<String, dynamic>.from)
          .toList();

  /// Teachers with a lab lesson, by name, each with their tint.
  List<(int, String, MaterialColor)> get _teachers {
    final ids = <int, String>{};
    for (final l in _lessons) {
      if (l.mode != null && l.teacherId != null) ids[l.teacherId!] = l.teacher;
    }
    final sorted = ids.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    return [
      for (var i = 0; i < sorted.length; i++)
        (sorted[i].key, sorted[i].value, _tints[i % _tints.length]),
    ];
  }

  /// Saves one lesson's lab settings and returns that period's lessons
  /// after the reload.
  Future<List<LabLesson>> _save(
    LabLesson lesson,
    String? mode,
    String? week,
    bool after,
  ) async {
    try {
      await widget.ctx.api.patch(_path, {
        'entry_ids': [for (final e in lesson.entries) e['id']],
        'mode': mode,
        'week': mode == null ? null : week,
        'after': after,
      });
      await _load();
    } catch (e) {
      if (mounted) {
        final l = AppLocalizations.of(context);
        showToast(
          context,
          errorText(e, l.deptSaveFailed),
          kind: ToastKind.error,
        );
      }
    }
    return _slotLessons(lesson.day, lesson.timeId);
  }

  List<LabLesson> _slotLessons(int day, int timeId) =>
      _lessons.where((l) => l.day == day && l.timeId == timeId).toList();

  void _openSlot(int day, Map<String, dynamic> slot, String dayLabel) {
    final teachers = _teachers;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _SlotSheet(
        title:
            '$dayLabel · ${slot['name'] ?? ''}  ${_hhmm(slot['start_time'])}–${_hhmm(slot['end_time'])}',
        lessons: _slotLessons(day, asInt(slot['id']) ?? 0),
        tintOf: (id) => teachers.where((t) => t.$1 == id).firstOrNull?.$3,
        canEdit: _data?['can_edit'] == true,
        onSave: _save,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final data = _data;
    final slots = _list(data, 'slots');

    Widget body;
    if (_error != null && data == null) {
      body = ErrorState(error: _error!, onRetry: _load);
    } else if (data == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (slots.isEmpty) {
      body = EmptyState(
        icon: Icons.science_outlined,
        message: l.deptLabNoPeriods,
      );
    } else {
      final week = _week ?? 'A';
      final current = asStr(data['current_week']);
      final teachers = _teachers;
      MaterialColor? tintOf(int? id) =>
          teachers.where((t) => t.$1 == id).firstOrNull?.$3;

      final byCell = <String, List<LabLesson>>{};
      for (final lesson in _lessons) {
        if (lesson.mode == null || !lesson.inWeek(week)) continue;
        if (_teacherId != null && lesson.teacherId != _teacherId) continue;
        byCell
            .putIfAbsent('${lesson.day}:${lesson.timeId}', () => [])
            .add(lesson);
      }
      final counts = {for (final m in labModes) m: 0};
      for (final list in byCell.values) {
        for (final lesson in list) {
          counts[lesson.mode!] = counts[lesson.mode!]! + 1;
        }
      }
      final locale = Localizations.localeOf(context).toString();
      String dayLabel(int d) =>
          DateFormat.E(locale).format(DateTime(2024, 1, d));

      body = RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: [
                    for (final w in const ['A', 'B'])
                      ButtonSegment(
                        value: w,
                        tooltip: w == current
                            ? '${l.deptLabWeek(w)} · ${l.deptLabThisWeek}'
                            : l.deptLabWeek(w),
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(w),
                            if (w == current) ...[
                              const SizedBox(width: 4),
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: Colors.green.shade500,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                  ],
                  selected: {week},
                  onSelectionChanged: (s) => setState(() => _week = s.first),
                ),
                for (final m in labModes)
                  Tooltip(
                    message: _modeTitle(l, m),
                    child: Tag(
                      '${counts[m]}',
                      color: _modeColor(m),
                      icon: _modeIcon(m),
                    ),
                  ),
              ],
            ),
            if (teachers.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [for (final t in teachers) _teacherChip(t)],
              ),
            ],
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: colors.card,
                border: Border.all(color: colors.line),
                borderRadius: BorderRadius.circular(12),
              ),
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Table(
                  defaultColumnWidth: const FixedColumnWidth(108),
                  columnWidths: const {0: FixedColumnWidth(40)},
                  border: TableBorder(
                    horizontalInside: BorderSide(color: colors.line),
                    verticalInside: BorderSide(color: colors.line),
                  ),
                  children: [
                    TableRow(
                      children: [
                        const SizedBox(),
                        for (final s in slots)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Column(
                              children: [
                                Text(
                                  asStr(s['name']) ?? '',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  _hhmm(s['start_time']),
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: colors.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    for (var day = 1; day <= 5; day++)
                      TableRow(
                        children: [
                          TableCell(
                            verticalAlignment:
                                TableCellVerticalAlignment.middle,
                            child: Text(
                              dayLabel(day),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          for (final s in slots)
                            _cell(
                              l,
                              byCell['$day:${s['id']}'] ?? const [],
                              tintOf,
                              () => _openSlot(day, s, dayLabel(day)),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }
    return SubPage(title: l.deptLabs, body: body);
  }

  Widget _teacherChip((int, String, MaterialColor) t) {
    final (bg, fg, border) = _tint(context, t.$3);
    final dim = _teacherId != null && _teacherId != t.$1;
    return Tooltip(
      message: t.$2,
      child: Opacity(
        opacity: dim ? 0.4 : 1,
        child: InkWell(
          borderRadius: BorderRadius.circular(99),
          onTap: () =>
              setState(() => _teacherId = _teacherId == t.$1 ? null : t.$1),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: bg,
              border: Border.all(color: border),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: t.$3.shade500,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  _firstName(t.$2),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _cell(
    AppLocalizations l,
    List<LabLesson> list,
    MaterialColor? Function(int?) tintOf,
    VoidCallback onTap,
  ) {
    final clash = list.where((x) => x.mode == 'lab').length > 1;
    final cell = InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.all(2),
        decoration: clash
            ? BoxDecoration(
                border: Border.all(color: Colors.red.shade500, width: 2),
                borderRadius: BorderRadius.circular(6),
              )
            : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [for (final lesson in list) _lessonChip(lesson, tintOf)],
        ),
      ),
    );
    return clash ? Tooltip(message: l.deptLabClash, child: cell) : cell;
  }

  Widget _lessonChip(LabLesson x, MaterialColor? Function(int?) tintOf) {
    final (bg, fg, border) = _tint(context, tintOf(x.teacherId));
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: border, width: x.mode == 'lab' ? 2 : 1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_modeIcon(x.mode!), size: 11, color: fg),
              const SizedBox(width: 2),
              Expanded(
                child: Text(
                  x.classes,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
              ),
              if (x.week != null)
                Text('½', style: TextStyle(fontSize: 9, color: fg)),
              if (x.after) Icon(Icons.schedule_rounded, size: 9, color: fg),
            ],
          ),
          Text(
            '${_shortSubject(x.subject)} · ${_firstName(x.teacher)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10, color: fg.withValues(alpha: 0.8)),
          ),
        ],
      ),
    );
  }
}

/// A period's lessons, each with its lab settings.
class _SlotSheet extends StatefulWidget {
  const _SlotSheet({
    required this.title,
    required this.lessons,
    required this.tintOf,
    required this.canEdit,
    required this.onSave,
  });

  final String title;
  final List<LabLesson> lessons;
  final MaterialColor? Function(int?) tintOf;
  final bool canEdit;
  final Future<List<LabLesson>> Function(LabLesson, String?, String?, bool)
  onSave;

  @override
  State<_SlotSheet> createState() => _SlotSheetState();
}

class _SlotSheetState extends State<_SlotSheet> {
  late List<LabLesson> _lessons = widget.lessons;
  String? _saving;

  Future<void> _save(
    LabLesson x,
    String? mode,
    String? week,
    bool after,
  ) async {
    setState(() => _saving = x.key);
    final next = await widget.onSave(x, mode, week, after);
    if (mounted) {
      setState(() {
        _lessons = next;
        _saving = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            const SizedBox(height: 8),
            if (_lessons.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(l.deptLabNoLessons, textAlign: TextAlign.center),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final x in _lessons)
                      _LessonRow(
                        key: ValueKey(
                          '${x.key}:${x.mode}:${x.week}:${x.after}',
                        ),
                        lesson: x,
                        tint: widget.tintOf(x.teacherId),
                        canEdit: widget.canEdit,
                        busy: _saving == x.key,
                        onSave: _save,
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

/// One lesson's lab settings inside the period sheet.
class _LessonRow extends StatefulWidget {
  const _LessonRow({
    super.key,
    required this.lesson,
    required this.tint,
    required this.canEdit,
    required this.busy,
    required this.onSave,
  });

  final LabLesson lesson;
  final MaterialColor? tint;
  final bool canEdit;
  final bool busy;
  final Future<void> Function(LabLesson, String?, String?, bool) onSave;

  @override
  State<_LessonRow> createState() => _LessonRowState();
}

class _LessonRowState extends State<_LessonRow> {
  late String? _mode = widget.lesson.mode;
  late String? _week = widget.lesson.week;
  late bool _after = widget.lesson.after;

  bool get _dirty {
    final x = widget.lesson;
    return _mode != x.mode ||
        (_mode != null && _week != x.week) ||
        _after != x.after;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final x = widget.lesson;
    final (bg, fg, border) = _tint(context, widget.tint);
    final enabled = widget.canEdit && !widget.busy;
    const compact = ButtonStyle(
      visualDensity: VisualDensity.compact,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: colors.line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: bg,
                  border: Border.all(color: border),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  x.classes,
                  style: TextStyle(fontWeight: FontWeight.w700, color: fg),
                ),
              ),
              const SizedBox(width: 8),
              Text(_shortSubject(x.subject)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  x.teacher,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: colors.mutedText),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SegmentedButton<String>(
                showSelectedIcon: false,
                style: compact,
                segments: [
                  ButtonSegment(
                    value: '',
                    tooltip: l.deptLabNone,
                    icon: const Icon(Icons.close, size: 16),
                  ),
                  for (final m in labModes)
                    ButtonSegment(
                      value: m,
                      tooltip: _modeTitle(l, m),
                      icon: Icon(_modeIcon(m), size: 16),
                    ),
                ],
                selected: {_mode ?? ''},
                onSelectionChanged: enabled
                    ? (s) => setState(
                        () => _mode = s.first.isEmpty ? null : s.first,
                      )
                    : null,
              ),
              if (_mode != null)
                SegmentedButton<String>(
                  showSelectedIcon: false,
                  style: compact,
                  segments: [
                    ButtonSegment(
                      value: '',
                      tooltip: l.deptLabEveryWeek,
                      label: const Text('1/1'),
                    ),
                    for (final w in const ['A', 'B'])
                      ButtonSegment(
                        value: w,
                        tooltip: l.deptLabWeekOnly(w),
                        label: Text(w),
                      ),
                  ],
                  selected: {_week ?? ''},
                  onSelectionChanged: enabled
                      ? (s) => setState(
                          () => _week = s.first.isEmpty ? null : s.first,
                        )
                      : null,
                ),
              Tooltip(
                message: l.tagAfter,
                child: FilterChip(
                  avatar: const Icon(Icons.schedule_rounded, size: 15),
                  label: const Text('+'),
                  selected: _after,
                  showCheckmark: false,
                  visualDensity: VisualDensity.compact,
                  onSelected: enabled
                      ? (v) => setState(() => _after = v)
                      : null,
                ),
              ),
              if (widget.canEdit && _dirty)
                FilledButton(
                  style: compact,
                  onPressed: widget.busy
                      ? null
                      : () => widget.onSave(
                          x,
                          _mode,
                          _mode == null ? null : _week,
                          _after,
                        ),
                  child: widget.busy
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l.save),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
