import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/api_client.dart';
import '../../shared/sub_page.dart';
import 'annual_plans.dart';

// The web's `PlanEditor` (LessonPlans.jsx) on the phone: a plan's subject and
// classes from the teacher's timetable, its title, sharing, and its weeks,
// typed or read from a .docx. docs/staff/lesson-plans.md.

/// What the editor did, for the page that opened it.
enum PlanEditResult { saved, deleted }

const _docxMime =
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document';

String _iso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

int _rowKey = 0;

/// One week being edited.
class PlanWeekDraft {
  PlanWeekDraft({
    required this.weekNo,
    required this.start,
    required this.end,
    this.unit = '',
    this.topic = '',
    this.objectives = '',
    this.homework = '',
  }) : key = ++_rowKey;

  factory PlanWeekDraft.fromRow(PlanWeekRow w) => PlanWeekDraft(
    weekNo: w.weekNo,
    start: w.start == null ? '' : _iso(w.start!),
    end: w.end == null ? '' : _iso(w.end!),
    unit: w.unit ?? '',
    topic: w.topic ?? '',
    objectives: w.objectives.join('\n'),
    homework: w.homework.join('\n'),
  );

  /// A week of the `parse` result.
  factory PlanWeekDraft.fromJson(Map<String, dynamic> json) => PlanWeekDraft(
    weekNo: asInt(json['week_no']) ?? 0,
    start: asStr(json['start_date']) ?? '',
    end: asStr(json['end_date']) ?? '',
    unit: asStr(json['unit']) ?? '',
    topic: asStr(json['topic']) ?? '',
    objectives: asStr(json['objectives']) ?? '',
    homework: asStr(json['homework']) ?? '',
  );

  final int key;
  int weekNo;

  /// "YYYY-MM-DD".
  String start;
  String end;
  String unit;
  String topic;
  String objectives;
  String homework;

  String? _blank(String s) => s.trim().isEmpty ? null : s.trim();

  Map<String, dynamic> toJson() => {
    'week_no': weekNo,
    'start_date': start,
    'end_date': end,
    'unit': _blank(unit),
    'topic': _blank(topic),
    'objectives': _blank(objectives),
    'homework': _blank(homework),
  };

  /// The next week: dates a week on, the same unit.
  PlanWeekDraft next() {
    DateTime? shift(String iso) =>
        DateTime.tryParse(iso)?.add(const Duration(days: 7));
    final today = DateTime.now();
    return PlanWeekDraft(
      weekNo: weekNo + 1,
      start: _iso(shift(start) ?? today),
      end: _iso(shift(end) ?? today.add(const Duration(days: 4))),
      unit: unit,
    );
  }
}

/// Opens the editor: a new plan, [plan] to edit, or a copy of a colleague's
/// shared [plan] when [copy].
Future<PlanEditResult?> openPlanEditor(
  BuildContext context, {
  required LessonPlansApi api,
  LessonPlan? plan,
  bool copy = false,
}) => SubPage.push<PlanEditResult>(
  context,
  PlanEditorPage(api: api, plan: plan, copy: copy),
);

class PlanEditorPage extends StatefulWidget {
  const PlanEditorPage({
    super.key,
    required this.api,
    this.plan,
    this.copy = false,
  });

  final LessonPlansApi api;

  /// The plan with its weeks; null for a new one.
  final LessonPlan? plan;
  final bool copy;

  @override
  State<PlanEditorPage> createState() => _PlanEditorPageState();
}

class _PlanEditorPageState extends State<PlanEditorPage> {
  late final LessonPlan? _source = widget.plan;
  late final int? _id = widget.copy ? null : _source?.id;
  int? _yearId;
  late int? _subjectId = _source?.subjectId;
  late List<int> _grades = widget.copy ? [] : [...?_source?.grades];
  late List<int> _groupIds = widget.copy ? [] : [...?_source?.groupIds];
  late final _title = TextEditingController(text: _source?.rawTitle ?? '');
  late bool _shared = !widget.copy && (_source?.shared ?? false);
  late final List<PlanWeekDraft> _weeks = [
    for (final w in _source?.weeks ?? const <PlanWeekRow>[])
      PlanWeekDraft.fromRow(w),
  ];

  /// Null while loading.
  List<TaughtSubject>? _taught;
  bool _dirty = false;
  bool _saving = false;
  bool _parsing = false;
  bool _downloading = false;

  /// Bumped when the weeks are replaced, so their fields start afresh.
  int _weeksEpoch = 0;

  @override
  void initState() {
    super.initState();
    _title.addListener(_touch);
    _loadTaught();
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  /// Marks unsaved changes; rebuilds once so leaving asks first.
  void _touch() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _loadTaught() async {
    final year =
        _source?.academicYearId ?? await widget.api.academicYearId?.call();
    if (!mounted) return;
    setState(() => _yearId = year);
    List<TaughtSubject> taught;
    try {
      taught = year == null ? const [] : await widget.api.teaching!(year);
    } catch (_) {
      taught = const [];
    }
    if (!mounted) return;
    setState(() {
      _taught = taught;
      // A new plan or a copy starts on its subject, else the first taught.
      if (_grades.isEmpty && taught.isNotEmpty) {
        _pickSubject(
          taught.firstWhere(
            (t) => t.subjectId == _subjectId,
            orElse: () => taught.first,
          ),
          touch: false,
        );
      }
    });
  }

  TaughtSubject? get _mine {
    for (final t in _taught ?? const <TaughtSubject>[]) {
      if (t.subjectId == _subjectId) return t;
    }
    return null;
  }

  /// Picking a subject selects all of its classes.
  void _pickSubject(TaughtSubject t, {bool touch = true}) {
    _subjectId = t.subjectId;
    _grades = {for (final g in t.groups) g.grade}.toList()..sort();
    _groupIds = [];
    if (touch) _dirty = true;
  }

  /// Empty group ids means every class of the chosen grades.
  List<int> get _selectedClasses {
    final mine = _mine;
    if (mine == null) return const [];
    if (_groupIds.isNotEmpty) return _groupIds;
    return [
      for (final g in mine.groups)
        if (_grades.contains(g.grade)) g.id,
    ];
  }

  void _toggleClass(int id) {
    final mine = _mine;
    if (mine == null) return;
    final selected = _selectedClasses;
    final next = selected.contains(id)
        ? selected.where((x) => x != id).toList()
        : [...selected, id];
    if (next.isEmpty) return;
    final chosen = mine.groups.where((g) => next.contains(g.id));
    final grades = {for (final g in chosen) g.grade}.toList()..sort();
    final all =
        mine.groups.where((g) => grades.contains(g.grade)).length ==
        next.length;
    setState(() {
      _grades = grades;
      _groupIds = all ? [] : next;
      _dirty = true;
    });
  }

  void _addWeek() => setState(() {
    final today = DateTime.now();
    _weeks.add(
      _weeks.isEmpty
          ? PlanWeekDraft(
              weekNo: 1,
              start: _iso(today),
              end: _iso(today.add(const Duration(days: 4))),
            )
          : _weeks.last.next(),
    );
    _dirty = true;
  });

  String _error(Object e) => e is Exception ? e.toString() : '$e';

  Future<void> _upload() async {
    final l = AppLocalizations.of(context);
    final year = _yearId;
    final parse = widget.api.parse;
    if (year == null || parse == null) return;
    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['docx'],
      withData: true,
    );
    final file = picked?.files.single;
    final bytes = file?.bytes;
    if (file == null || bytes == null || !mounted) return;
    if (_weeks.isNotEmpty &&
        !await confirmDialog(
          context,
          title: l.planUpload,
          message: l.planUploadReplaces(_weeks.length),
          confirmLabel: l.planUpload,
        )) {
      return;
    }
    setState(() => _parsing = true);
    try {
      final rows = await parse(year, bytes, file.name);
      if (!mounted) return;
      setState(() {
        _weeks
          ..clear()
          ..addAll(rows.map(PlanWeekDraft.fromJson));
        _weeksEpoch++;
        _dirty = true;
      });
      toast(context, l.planWeeksRead(rows.length));
    } catch (e) {
      if (mounted) toast(context, _error(e));
    } finally {
      if (mounted) setState(() => _parsing = false);
    }
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    if (_subjectId == null) return toast(context, l.planPickSubject);
    if (_grades.isEmpty) return toast(context, l.planPickClass);
    final year = _yearId;
    if (year == null) return;
    setState(() => _saving = true);
    final title = _title.text.trim();
    try {
      await widget.api.save!(_id, {
        'academic_year_id': year,
        'subject_id': _subjectId,
        'grades': _grades,
        'group_ids': _groupIds,
        'title': title.isEmpty ? null : title,
        'shared': _shared,
        'weeks': [for (final w in _weeks) w.toJson()],
      });
      if (!mounted) return;
      toast(context, l.saved);
      _dirty = false;
      Navigator.of(context).pop(PlanEditResult.saved);
    } catch (e) {
      if (mounted) {
        toast(context, _error(e));
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final id = _id;
    if (id == null) return;
    if (!await confirmDialog(
      context,
      title: l.planDelete,
      message: l.planDeleteConfirm,
      confirmLabel: l.delete,
      destructive: true,
    )) {
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.api.remove!(id);
      if (!mounted) return;
      toast(context, l.planDeleted);
      _dirty = false;
      Navigator.of(context).pop(PlanEditResult.deleted);
    } catch (e) {
      if (mounted) {
        toast(context, _error(e));
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final taught = _taught;
    final mine = _mine;
    final selected = _selectedClasses;

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await confirmDialog(
          context,
          title: l.planNotSaved,
          confirmLabel: l.discard,
          destructive: true,
        );
        if (leave && context.mounted) {
          _dirty = false;
          Navigator.of(context).pop();
        }
      },
      child: SubPage(
        title: _id == null ? l.planNew : l.planEdit,
        actions: [
          IconButton(
            key: const ValueKey('plan-share'),
            tooltip: l.planShare,
            isSelected: _shared,
            selectedIcon: Icon(Icons.group_rounded, color: colors.accent.solid),
            icon: const Icon(Icons.group_outlined),
            onPressed: () => setState(() {
              _shared = !_shared;
              _dirty = true;
            }),
          ),
          if (_id != null && widget.api.canDelete && widget.api.remove != null)
            IconButton(
              key: const ValueKey('plan-delete'),
              tooltip: l.planDelete,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _saving ? null : _delete,
            ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton(
              key: const ValueKey('plan-save'),
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l.save),
            ),
          ),
        ],
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            TextField(
              key: const ValueKey('plan-title'),
              controller: _title,
              maxLength: 255,
              decoration: InputDecoration(
                hintText: l.planTitleHint,
                counterText: '',
              ),
            ),
            if (_shared)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    Icon(
                      Icons.group_rounded,
                      size: 14,
                      color: colors.accent.solid,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      l.annualPlanShared,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.accent.solid,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 14),
            _Label(l.planSubject),
            if (taught == null)
              const Padding(
                padding: EdgeInsets.all(8),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (taught.isEmpty)
              Text(l.planNoLessons, style: TextStyle(color: colors.mutedText))
            else
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final t in taught)
                    ChoiceChip(
                      key: ValueKey('plan-subject-${t.subjectId}'),
                      label: Text(t.subject),
                      selected: t.subjectId == _subjectId,
                      onSelected: (_) => setState(() => _pickSubject(t)),
                    ),
                ],
              ),
            if (mine != null) ...[
              const SizedBox(height: 12),
              _Label(l.planClasses),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final g in mine.groups)
                    FilterChip(
                      key: ValueKey('plan-class-${g.id}'),
                      label: Text(g.label),
                      selected: selected.contains(g.id),
                      onSelected: (_) => _toggleClass(g.id),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            Row(
              children: [
                Icon(
                  Icons.date_range_rounded,
                  size: 18,
                  color: colors.mutedText,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l.annualPlanWeeks(_weeks.length),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                if (widget.api.template != null)
                  IconButton(
                    tooltip: l.planSample,
                    onPressed: _yearId == null || _downloading
                        ? null
                        : () async {
                            setState(() => _downloading = true);
                            await shareSamplePlan(
                              context,
                              widget.api,
                              _yearId!,
                            );
                            if (mounted) setState(() => _downloading = false);
                          },
                    icon: const Icon(Icons.download_rounded),
                  ),
                if (widget.api.parse != null)
                  OutlinedButton.icon(
                    key: const ValueKey('plan-upload'),
                    onPressed: _parsing || _yearId == null ? null : _upload,
                    icon: _parsing
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.upload_file_rounded, size: 18),
                    label: Text(l.planUpload),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < _weeks.length; i++)
              _WeekEditor(
                key: ValueKey('week-$_weeksEpoch-${_weeks[i].key}'),
                week: _weeks[i],
                onChanged: _touch,
                onDates: () => setState(() => _dirty = true),
                onRemove: () => setState(() {
                  _weeks.removeAt(i);
                  _dirty = true;
                }),
              ),
            const SizedBox(height: 4),
            OutlinedButton.icon(
              key: const ValueKey('plan-add-week'),
              onPressed: _addWeek,
              icon: const Icon(Icons.add_rounded),
              label: Text(l.planAddWeek),
            ),
          ],
        ),
      ),
    );
  }
}

/// Downloads the year's sample annual plan and hands it to the share sheet,
/// where it can be saved or opened in Word.
Future<void> shareSamplePlan(
  BuildContext context,
  LessonPlansApi api,
  int yearId,
) async {
  try {
    final file = await api.template!(yearId);
    final name = file.filename ?? 'annual-plan.docx';
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            Uint8List.fromList(file.bytes),
            mimeType: _docxMime,
            name: name,
          ),
        ],
        fileNameOverrides: [name],
        subject: name,
      ),
    );
  } catch (e) {
    if (context.mounted) toast(context, e.toString());
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: appColorsOf(context).mutedText,
      ),
    ),
  );
}

/// One week: number, dates, topic, unit, objectives and homework.
class _WeekEditor extends StatefulWidget {
  const _WeekEditor({
    super.key,
    required this.week,
    required this.onChanged,
    required this.onDates,
    required this.onRemove,
  });

  final PlanWeekDraft week;
  final VoidCallback onChanged;
  final VoidCallback onDates;
  final VoidCallback onRemove;

  @override
  State<_WeekEditor> createState() => _WeekEditorState();
}

class _WeekEditorState extends State<_WeekEditor> {
  PlanWeekDraft get w => widget.week;
  late final _no = TextEditingController(text: '${w.weekNo}');
  late final _topic = TextEditingController(text: w.topic);
  late final _unit = TextEditingController(text: w.unit);
  late final _objectives = TextEditingController(text: w.objectives);
  late final _homework = TextEditingController(text: w.homework);

  @override
  void dispose() {
    for (final c in [_no, _topic, _unit, _objectives, _homework]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _current {
    final s = DateTime.tryParse(w.start), e = DateTime.tryParse(w.end);
    if (s == null || e == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return !today.isBefore(s) && !today.isAfter(e);
  }

  Future<void> _pickDates() async {
    final start = DateTime.tryParse(w.start) ?? DateTime.now();
    final end = DateTime.tryParse(w.end) ?? start;
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(start.year - 2),
      lastDate: DateTime(start.year + 3),
      initialDateRange: DateTimeRange(
        start: start,
        end: end.isBefore(start) ? start : end,
      ),
    );
    if (range == null) return;
    setState(() {
      w
        ..start = _iso(range.start)
        ..end = _iso(range.end);
    });
    widget.onDates();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final locale = Localizations.localeOf(context).toString();
    final fmt = DateFormat('d MMM', locale);
    String day(String iso) {
      final d = DateTime.tryParse(iso);
      return d == null ? '—' : fmt.format(d);
    }

    final current = _current;
    InputDecoration field(String label, {String? hint}) => InputDecoration(
      labelText: label,
      hintText: hint,
      isDense: true,
      counterText: '',
      border: const OutlineInputBorder(),
      filled: false,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 12),
      decoration: BoxDecoration(
        color: current ? colors.softBg : colors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: current ? colors.accent.solid : colors.line,
          width: current ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'W',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: colors.accent.solid,
                ),
              ),
              SizedBox(
                width: 40,
                child: TextField(
                  controller: _no,
                  keyboardType: TextInputType.number,
                  maxLength: 2,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: colors.accent.solid,
                  ),
                  decoration: const InputDecoration(
                    isDense: true,
                    counterText: '',
                    filled: false,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 2),
                  ),
                  onChanged: (v) {
                    w.weekNo = int.tryParse(v.trim()) ?? w.weekNo;
                    widget.onChanged();
                  },
                ),
              ),
              Expanded(
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    alignment: Alignment.centerLeft,
                    foregroundColor: colors.mutedText,
                  ),
                  onPressed: _pickDates,
                  icon: const Icon(Icons.event_rounded, size: 16),
                  label: Text(
                    '${day(w.start)} – ${day(w.end)}',
                    semanticsLabel: l.planWeekDates,
                  ),
                ),
              ),
              if (current)
                Text(
                  l.annualPlanThisWeek,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: colors.accent.solid,
                  ),
                ),
              IconButton(
                tooltip: l.planRemoveWeek,
                onPressed: widget.onRemove,
                icon: const Icon(Icons.close_rounded, size: 18),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 4),
                TextField(
                  controller: _topic,
                  maxLength: 255,
                  decoration: field(l.planTopic),
                  onChanged: (v) {
                    w.topic = v;
                    widget.onChanged();
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _unit,
                  maxLength: 255,
                  decoration: field(l.planUnit),
                  onChanged: (v) {
                    w.unit = v;
                    widget.onChanged();
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _objectives,
                  minLines: 1,
                  maxLines: 6,
                  maxLength: 5000,
                  decoration: field(
                    l.annualPlanObjectives,
                    hint: l.planOnePerLine,
                  ),
                  onChanged: (v) {
                    w.objectives = v;
                    widget.onChanged();
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _homework,
                  minLines: 1,
                  maxLines: 6,
                  maxLength: 5000,
                  decoration: field(
                    l.annualPlanHomework,
                    hint: l.planOnePerLine,
                  ),
                  onChanged: (v) {
                    w.homework = v;
                    widget.onChanged();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
