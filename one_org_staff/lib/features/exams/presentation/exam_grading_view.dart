import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:one_org_staff/app/theme.dart';
import 'package:one_org_staff/features/MyLessons/lesson_points_repository.dart';
import 'package:one_org_staff/features/exams/domain/exams_repository.dart';

import 'exam_common.dart';
import 'exam_stats_panel.dart';
import 'exams_page.dart';
import 'package:one_org_staff/shared/app_toast.dart';

class ExamScoringTarget {
  const ExamScoringTarget({required this.exam, required this.groupId});

  final Exam exam;
  final int groupId;
}

/// The score sheet for one class sitting one exam — a port of the web's
/// `ExamGradingView`.
///
/// Everything is edited against a draft and written on Save, exactly like the
/// web: new scores go out as one bulk create, changed ones as individual
/// patches (`PATCH /exam-results/bulk` rejects the array payload), and cleared
/// ones as deletes. Missing scores start at 0 so an untouched student is still
/// included on the first save.
class ExamGradingView extends StatefulWidget {
  const ExamGradingView({
    super.key,
    required this.api,
    required this.exam,
    required this.groupId,
    required this.className,
    required this.subjectName,
    required this.onBack,
    required this.onDirtyChanged,
    this.allowedStudentIds,
    this.additionalTargets = const [],
  });

  final ExamsApi api;
  final Exam exam;
  final int groupId;
  final String className;
  final String subjectName;
  final VoidCallback onBack;

  /// Reports whether the sheet holds unsaved edits, so the screens above can
  /// warn before a back swipe throws them away.
  final ValueChanged<bool> onDirtyChanged;

  /// Enrollment ids the teacher may score — their timetable subgroup. Null is
  /// the whole class. The others stay listed, greyed, as on the web.
  final Set<int>? allowedStudentIds;

  /// Other parallel choice classes in the same score sheet.
  final List<ExamScoringTarget> additionalTargets;

  List<ExamScoringTarget> get scoringTargets => [
    ExamScoringTarget(exam: exam, groupId: groupId),
    ...additionalTargets,
  ];

  @override
  State<ExamGradingView> createState() => ExamGradingViewState();
}

class ExamGradingViewState extends State<ExamGradingView> {
  late Future<List<StudentEntry>> _loadFuture;

  /// Scores already in the database, keyed by person id (`/exam-results`
  /// keys results by person).
  Map<int, ExamResult> _saved = const {};

  /// The edited values. A `null` entry is a score the teacher cleared.
  Map<int, double?> _drafts = {};

  /// Classes of the same grade in this exam period and subject.
  List<ExamClassStat> _gradeClasses = const [];

  Future<void> _loadGradeStats() async {
    final load = widget.api.loadGradeStats;
    final grade = int.tryParse(
      RegExp(r'\d+').firstMatch(widget.className)?.group(0) ?? '',
    );
    if (load == null || grade == null) return;
    try {
      final rows = await load(
        examPeriodId: widget.exam.examPeriodId,
        subjectId: widget.exam.subjectId,
        grade: grade,
      );
      int? asInt(Object? v) => v is num ? v.toInt() : int.tryParse('$v');
      final classes = [
        for (final r in rows)
          if (asInt(r['grade']) == grade &&
              (asInt(r['total_results']) ?? 0) > 0)
            ExamClassStat(
              groupId: asInt(r['group_id']) ?? 0,
              name: '${r['group_name'] ?? '${r['grade']}${r['class'] ?? ''}'}',
              avgPct: double.tryParse('${r['avg_percentage']}') ?? 0,
              results: asInt(r['total_results']) ?? 0,
            ),
      ];
      if (mounted) setState(() => _gradeClasses = classes);
    } catch (_) {
      // Best effort: the sheet works without the comparison.
    }
  }

  List<StudentEntry> _students = const [];
  Map<int, int> _personExamIds = const {};
  bool _saving = false;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _loadFuture = _load();
    _loadGradeStats();
  }

  @override
  void dispose() {
    // The sheet is going away, so nothing above it should still be guarding
    // against its unsaved edits.
    widget.onDirtyChanged(false);
    super.dispose();
  }

  Future<List<StudentEntry>> _load() async {
    final targets = widget.scoringTargets;
    final examIds = targets.map((target) => target.exam.id).toSet().toList();
    final results = await Future.wait<Object>([
      Future.wait([
        for (final target in targets)
          widget.api.loadStudentsForGroup(target.groupId),
      ]),
      Future.wait([
        for (final examId in examIds) widget.api.loadExamResults(examId),
      ]),
    ]);
    final studentLists = results[0] as List<List<StudentEntry>>;
    final resultLists = results[1] as List<List<ExamResult>>;

    final students =
        studentLists.expand((list) => list).where(_isEnrolled).toList()..sort(
          (a, b) =>
              a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
        );
    _personExamIds = {
      for (var index = 0; index < studentLists.length; index++)
        for (final student in studentLists[index])
          student.personId: targets[index].exam.id,
    };

    _applyResults(students, resultLists.expand((list) => list).toList());
    return students;
  }

  bool _scoreable(StudentEntry student) =>
      widget.allowedStudentIds?.contains(student.id) ?? true;

  /// The students this teacher may score.
  Iterable<StudentEntry> get _scoreableStudents => _students.where(_scoreable);

  /// Rebuilds the saved map and the drafts from a fresh read of the results.
  void _applyResults(List<StudentEntry> students, List<ExamResult> results) {
    final saved = <int, ExamResult>{};
    final drafts = <int, double?>{};
    final allowedPersons = {
      for (final student in students)
        if (_scoreable(student)) student.personId,
    };

    for (final result in results) {
      if (!allowedPersons.contains(result.personId)) continue;
      if (_personExamIds[result.personId] != result.examId) continue;
      saved[result.personId] = result;
      drafts[result.personId] = result.score;
    }

    // Default the rest to 0 so an untouched student is saved as a zero rather
    // than silently skipped — the same default the web writes.
    for (final personId in allowedPersons) {
      drafts.putIfAbsent(personId, () => 0);
    }

    _students = students;
    _saved = saved;
    _drafts = drafts;
    _setDirty(false);
  }

  static bool _isEnrolled(StudentEntry student) {
    final status = student.status?.trim().toLowerCase();
    if (status == null || status.isEmpty) {
      return true;
    }
    return status != 'left' && status != 'inactive' && status != 'deactivated';
  }

  void _setDirty(bool dirty) {
    if (_dirty == dirty) {
      return;
    }
    _dirty = dirty;
    widget.onDirtyChanged(dirty);
  }

  /// True when any draft differs from what the database holds.
  void _recomputeDirty() {
    var dirty = false;
    for (final student in _scoreableStudents) {
      final saved = _saved[student.personId]?.score;
      final draft = _drafts[student.personId];
      if (draft != saved) {
        dirty = true;
        break;
      }
    }
    _setDirty(dirty);
  }

  void _onScoreChanged(int personId, double? score) {
    setState(() => _drafts[personId] = score);
    _recomputeDirty();
  }

  void _showMessage(String message, [ToastKind kind = ToastKind.info]) {
    if (!mounted) {
      return;
    }
    showToast(context, message, kind: kind);
  }

  /// Asks before losing edits. Returns true when it is safe to leave.
  Future<bool> confirmDiscard() async {
    if (!_dirty) {
      return true;
    }

    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text(
          'You have unsaved changes that will be lost. Are you sure you want '
          'to leave?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );

    return leave == true;
  }

  Future<void> _save() async {
    // Any field still holding a rejected entry reverts on blur, so the diff
    // below never sees a number the exam would not accept.
    FocusScope.of(context).unfocus();

    final toCreate = <ExamResultDraft>[];
    final toUpdate = <MapEntry<int, double>>[];
    final toDelete = <int>[];

    for (final student in _scoreableStudents) {
      final saved = _saved[student.personId];
      final draft = _drafts[student.personId];

      if (saved == null) {
        if (draft != null) {
          toCreate.add(
            ExamResultDraft(
              personId: student.personId,
              examId: _personExamIds[student.personId] ?? widget.exam.id,
              score: draft,
            ),
          );
        }
      } else if (draft == null) {
        toDelete.add(saved.id);
      } else if (saved.score != draft) {
        toUpdate.add(MapEntry(saved.id, draft));
      }
    }

    if (toCreate.isEmpty && toUpdate.isEmpty && toDelete.isEmpty) {
      _showMessage('No changes to save');
      return;
    }

    setState(() => _saving = true);
    try {
      await Future.wait([
        if (toCreate.isNotEmpty) widget.api.createExamResultsBulk(toCreate),
        for (final entry in toUpdate)
          widget.api.updateExamResult(resultId: entry.key, score: entry.value),
        for (final id in toDelete) widget.api.deleteExamResult(id),
      ]);

      // Re-read so the rows carry their real database ids and a second save in
      // a row patches instead of trying to create duplicates.
      final examIds = widget.scoringTargets
          .map((target) => target.exam.id)
          .toSet();
      final refreshedLists = await Future.wait([
        for (final examId in examIds) widget.api.loadExamResults(examId),
      ]);
      final refreshed = refreshedLists.expand((list) => list).toList();
      if (!mounted) {
        return;
      }
      setState(() => _applyResults(_students, refreshed));
      _showMessage('All grades saved successfully', ToastKind.success);
      unawaited(_loadGradeStats());
    } catch (error) {
      _showMessage(
        examErrorMessage(error, 'Failed to save grades'),
        ToastKind.error,
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  int get _gradedCount => _scoreableStudents
      .where((student) => _drafts[student.personId] != null)
      .length;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<StudentEntry>>(
      future: _loadFuture,
      builder: (context, snapshot) {
        final loading = snapshot.connectionState != ConnectionState.done;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  // The view above asks before discarding edits.
                  onPressed: widget.onBack,
                  icon: const Icon(Icons.chevron_left_rounded),
                  tooltip: 'Back to exams',
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: loading || _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_rounded, size: 18),
                  label: Text(_saving ? 'Saving…' : 'Save changes'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoCard(),
            const SizedBox(height: 12),

            if (loading)
              const SizedBox(
                height: 220,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (snapshot.hasError)
              ExamErrorState(
                message: examErrorMessage(
                  snapshot.error,
                  'Failed to load data',
                ),
                onRetry: () => setState(() {
                  _loadFuture = _load();
                }),
              )
            else if (_students.isEmpty)
              const ExamNotice(
                icon: Icons.person_off_rounded,
                title: 'No active students',
                detail: 'No active students found for this class.',
              )
            else ...[
              _buildSheet(),
              if (_scoreableStudents.isNotEmpty) ...[
                const SizedBox(height: 12),
                ExamStatsPanel(
                  maxScore: widget.exam.maxScore,
                  scores: [
                    for (final s in _scoreableStudents) _drafts[s.personId],
                  ],
                  classes: _gradeClasses,
                  myGroupIds: {
                    for (final t in widget.scoringTargets) t.groupId,
                  },
                ),
              ],
            ],
          ],
        );
      },
    );
  }

  Widget _buildInfoCard() {
    final theme = Theme.of(context);
    final colors = appColorsOf(context);

    return ExamCard(
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colors.softBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.menu_book_rounded,
              color: colors.softText,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.className} — ${widget.subjectName}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ExamPill(
                      icon: Icons.emoji_events_rounded,
                      label: 'Max: ${widget.exam.maxScore}',
                    ),
                    ExamPill(
                      icon: Icons.groups_rounded,
                      muted: true,
                      label:
                          '$_gradedCount/${_scoreableStudents.length} graded',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSheet() {
    final colors = appColorsOf(context);

    return ExamCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _students.length,
        separatorBuilder: (context, index) =>
            Divider(height: 1, thickness: 1, color: colors.line),
        itemBuilder: (context, index) {
          final student = _students[index];
          final scoreable = _scoreable(student);
          return _ScoreRow(
            // Keyed by student so a rebuild keeps each field's own text.
            key: ValueKey(student.id),
            position: index + 1,
            name: student.fullName,
            note: !scoreable
                ? 'Not in your group'
                : widget.scoringTargets.length > 1
                ? student.classPair
                : null,
            value: scoreable ? _drafts[student.personId] : null,
            maxScore: widget.exam.maxScore,
            enabled: scoreable && !_saving,
            onChanged: (score) => _onScoreChanged(student.personId, score),
            onOutOfRange: () => _showMessage(
              'Score must be between 0 and ${widget.exam.maxScore}',
              ToastKind.warning,
            ),
          );
        },
      ),
    );
  }
}

/// One student's row: position, name and the score box.
class _ScoreRow extends StatefulWidget {
  const _ScoreRow({
    super.key,
    required this.position,
    required this.name,
    required this.value,
    required this.maxScore,
    required this.enabled,
    required this.onChanged,
    required this.onOutOfRange,
    this.note,
  });

  final int position;
  final String name;

  /// Why the row can't be scored, shown greyed after the name.
  final String? note;
  final double? value;
  final int maxScore;
  final bool enabled;
  final ValueChanged<double?> onChanged;
  final VoidCallback onOutOfRange;

  @override
  State<_ScoreRow> createState() => _ScoreRowState();
}

class _ScoreRowState extends State<_ScoreRow> {
  late final TextEditingController _controller = TextEditingController(
    text: _format(widget.value),
  );
  late final FocusNode _focusNode = FocusNode();

  /// The text currently typed is not a score this exam accepts.
  bool _invalid = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(_ScoreRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A save refreshes the values from the server; adopt them unless the field
    // is being typed in, where overwriting would fight the keyboard.
    if (widget.value != oldWidget.value && !_focusNode.hasFocus) {
      _controller.text = _format(widget.value);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// Whole numbers render without a trailing `.0`, since that is what a score
  /// out of 100 looks like on paper.
  static String _format(double? value) {
    if (value == null) {
      return '';
    }
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toString();
  }

  /// Commits as the teacher types, so a score typed and then saved straight
  /// away is not lost — tapping a button does not blur a Flutter text field,
  /// and the web's blur-only commit would drop that last edit here.
  ///
  /// A value outside `0..maxScore` is never committed; the field just marks
  /// itself invalid until it is corrected or blurred.
  void _onTextChanged(String raw) {
    final text = raw.trim();

    if (text.isEmpty) {
      setState(() => _invalid = false);
      if (widget.value != null) {
        widget.onChanged(null);
      }
      return;
    }

    final parsed = double.tryParse(text);
    if (parsed == null || parsed < 0 || parsed > widget.maxScore) {
      setState(() => _invalid = true);
      return;
    }

    setState(() => _invalid = false);
    if (parsed != widget.value) {
      widget.onChanged(parsed);
    }
  }

  /// Blur is where an uncommitted, out-of-range entry is rejected — the same
  /// moment the web validates. The field snaps back to the last accepted value.
  void _onFocusChanged() {
    if (_focusNode.hasFocus || !_invalid) {
      return;
    }

    widget.onOutOfRange();
    setState(() {
      _invalid = false;
      _controller.text = _format(widget.value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = appColorsOf(context);
    final filled = _controller.text.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.softBg,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(
              '${widget.position}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.softText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.name,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: widget.note == null ? null : colors.mutedText,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (widget.note != null)
                  Text(
                    widget.note!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.mutedText,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 72,
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              enabled: widget.enabled,
              textAlign: TextAlign.center,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              textInputAction: TextInputAction.next,
              onSubmitted: (_) => _focusNode.unfocus(),
              onChanged: _onTextChanged,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: filled ? colors.softText : null,
              ),
              decoration: InputDecoration(
                isDense: true,
                hintText: '--',
                filled: true,
                fillColor: filled ? colors.softBg : colors.card,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 12,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: _invalid ? Colors.red : colors.border,
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: _invalid ? Colors.red : colors.border,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 42,
            child: Builder(
              builder: (context) {
                final value = widget.value;
                if (value == null || widget.maxScore <= 0) {
                  return const SizedBox.shrink();
                }
                final pct = (value / widget.maxScore * 100).round();
                return Text(
                  '$pct%',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: examPctColor(pct.toDouble()),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
