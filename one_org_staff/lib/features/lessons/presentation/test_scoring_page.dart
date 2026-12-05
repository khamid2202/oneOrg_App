import 'package:flutter/material.dart';
import '../../../app/pack_backdrop.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/app_toast.dart';
import '../application/grading_sheet_controller.dart';
import '../application/lessons_outbox.dart';
import '../domain/lesson_grading.dart';
import '../domain/lessons_repository.dart';

/// Asks [question] with Cancel / OK.
Future<bool> confirmTestSwitch(BuildContext context, String question) async {
  final l = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      content: Text(question),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(l.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(l.ok),
        ),
      ],
    ),
  );
  return ok == true;
}

/// Test day on / off, a new max or name. A lesson holds categories or test
/// scores, never both: when the server says scores exist, the teacher
/// confirms clearing them. False when it didn't happen (a toast says why).
Future<bool> sendTestSwitch(
  BuildContext context,
  Map<String, dynamic> change,
  Future<void> Function(Map<String, dynamic> change, bool discard) send,
) async {
  final l = AppLocalizations.of(context);
  try {
    try {
      await send(change, false);
    } on TestDayConflict catch (conflict) {
      if (!context.mounted) return false;
      final turningOn = change['is_test'] == true;
      final first = conflict.message.split(';').first;
      final ok = await confirmTestSwitch(
        context,
        '$first. ${turningOn ? l.clearForTest : l.clearForDailyScores}',
      );
      if (!ok) return false;
      await send(change, true);
    }
    return true;
  } on UploadRefused catch (refused) {
    if (context.mounted) {
      showToast(context, refused.message, kind: ToastKind.error);
    }
  } catch (_) {
    if (context.mounted) {
      showToast(context, l.needsConnection, kind: ToastKind.error);
    }
  }
  return false;
}

/// [sendTestSwitch] for an open sheet, which reloads after it.
Future<bool> switchTestDay(
  BuildContext context,
  GradingSheetController sheet,
  Map<String, dynamic> change,
) => sendTestSwitch(
  context,
  change,
  (change, discard) => sheet.switchTest(change, discard: discard),
);

/// One test: its name and what it is out of, each student's points, or undo.
class TestScoringPage extends StatefulWidget {
  const TestScoringPage({
    super.key,
    required this.repository,
    required this.outbox,
    required this.lessonId,
  });

  final LessonsRepository repository;
  final LessonsOutbox outbox;
  final int lessonId;

  @override
  State<TestScoringPage> createState() => _TestScoringPageState();
}

class _TestScoringPageState extends State<TestScoringPage> {
  late final GradingSheetController _sheet = GradingSheetController(
    repository: widget.repository,
    outbox: widget.outbox,
    lessonId: widget.lessonId,
  )..load();
  final _name = TextEditingController();
  final _max = TextEditingController();
  bool _switching = false;
  String? _shownName;
  int? _shownMax;

  @override
  void dispose() {
    _sheet.dispose();
    _name.dispose();
    _max.dispose();
    super.dispose();
  }

  /// Keeps the fields on what the server holds, unless being edited.
  void _syncFields() {
    final lesson = _sheet.lesson;
    if (lesson == null) return;
    if (_shownName != (lesson.testName ?? '')) {
      _shownName = lesson.testName ?? '';
      _name.text = _shownName!;
    }
    if (_shownMax != lesson.testMaxScore) {
      _shownMax = lesson.testMaxScore;
      _max.text = '$_shownMax';
    }
  }

  Future<bool> _change(Map<String, dynamic> change) async {
    final l = AppLocalizations.of(context);
    final dirty = _sheet.dirtyCount;
    if (dirty > 0 &&
        !await confirmTestSwitch(context, l.unsavedTestChanges(dirty))) {
      return false;
    }
    if (!mounted) return false;
    setState(() => _switching = true);
    final ok = await switchTestDay(context, _sheet, change);
    if (mounted) setState(() => _switching = false);
    return ok;
  }

  Future<void> _commitName() async {
    final next = _name.text.trim();
    if (next == (_shownName ?? '')) return;
    if (!await _change({
      'is_test': true,
      'test_name': next.isEmpty ? null : next,
    })) {
      _name.text = _shownName ?? '';
    }
  }

  Future<void> _commitMax() async {
    final l = AppLocalizations.of(context);
    final n = int.tryParse(_max.text);
    if (n == null || n < 1 || n > 1000) {
      showToast(context, l.testMaxRange, kind: ToastKind.warning);
      _max.text = '${_sheet.testMax}';
      return;
    }
    if (n == _sheet.testMax) return;
    if (!await _change({'is_test': true, 'max_score': n})) {
      _max.text = '${_sheet.testMax}';
    }
  }

  Future<void> _undo() async {
    final l = AppLocalizations.of(context);
    if (!await confirmTestSwitch(context, l.undoTestConfirm)) return;
    if (await _change({'is_test': false}) && mounted) {
      showToast(context, l.testUndone, kind: ToastKind.success);
      Navigator.pop(context);
    }
  }

  void _save() {
    final l = AppLocalizations.of(context);
    if (_sheet.problems.isNotEmpty) {
      showToast(context, l.fixHighlightedRows, kind: ToastKind.warning);
      return;
    }
    _sheet.save();
    showToast(context, l.scoresSaved, kind: ToastKind.success);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: _sheet,
      builder: (context, _) {
        _syncFields();
        final lesson = _sheet.lesson;
        final busy = _sheet.readOnly || _switching;
        return PackBackdrop(
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                [
                  lesson?.classLabel ?? l.testLabel,
                  ?lesson?.subject,
                ].join(' · '),
              ),
              actions: [
                if (lesson != null)
                  IconButton(
                    tooltip: l.undoTest,
                    onPressed: busy ? null : _undo,
                    icon: _switching
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.undo_rounded),
                  ),
              ],
            ),
            body: _sheet.loading
                ? const Center(child: CircularProgressIndicator())
                : _sheet.loadError != null
                ? Center(
                    child: OutlinedButton(
                      onPressed: _sheet.load,
                      child: Text(l.retry),
                    ),
                  )
                : _body(context, busy),
            bottomNavigationBar: lesson == null || _sheet.readOnly
                ? null
                : _footer(context),
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, bool busy) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final max = _sheet.testMax;
    final present = _sheet.students
        .where((s) => isGradable(_sheet.draftOf(s.studentId)?.status))
        .toList();
    final points = [
      for (final s in present) ?_sheet.draftOf(s.studentId)?.testPoints,
    ].where((p) => !p.isNaN).toList();
    final average = points.isEmpty
        ? null
        : (points.map((p) => testPercent(p, max)).reduce((a, b) => a + b) /
                  points.length)
              .round();
    final noAttendance =
        _sheet.students.isNotEmpty &&
        _sheet.students.every(
          (s) => _sheet.draftOf(s.studentId)?.status == null,
        );
    final date = _sheet.lesson?.date;
    final locale = Localizations.localeOf(context).toString();

    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        if (date != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              [
                DateFormat.MMMEd(locale).format(date),
                if ((_sheet.lesson?.startTime ?? '').length >= 5)
                  _sheet.lesson!.startTime!.substring(0, 5),
              ].join(' · '),
              style: TextStyle(color: colors.mutedText, fontSize: 13),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Focus(
            onFocusChange: (focused) {
              if (!focused) _commitName();
            },
            child: TextField(
              controller: _name,
              enabled: !busy,
              maxLength: 100,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _commitName(),
              decoration: InputDecoration(
                hintText: l.testNameHint,
                counterText: '',
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: _StatBox(
                  label: l.testOutOfLabel,
                  accent: true,
                  child: Focus(
                    onFocusChange: (focused) {
                      if (!focused) _commitMax();
                    },
                    child: TextField(
                      key: const ValueKey('test-max'),
                      controller: _max,
                      enabled: !busy,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                      onSubmitted: (_) => _commitMax(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: const InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatBox(
                  label: l.testScored,
                  child: _statText('${points.length}/${present.length}'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatBox(
                  label: l.testAverage,
                  child: _statText(average == null ? '–' : '$average'),
                ),
              ),
            ],
          ),
        ),
        if (noAttendance && !_sheet.readOnly)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              l.takeAttendanceFirst,
              style: const TextStyle(fontSize: 12, color: Color(0xFFB45309)),
            ),
          ),
        const SizedBox(height: 8),
        Divider(height: 1, color: colors.line),
        for (final student in _sheet.students) _row(context, student, busy),
      ],
    );
  }

  Widget _statText(String text) => Text(
    text,
    textAlign: TextAlign.center,
    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
  );

  Widget _row(BuildContext context, SheetStudent student, bool busy) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final draft = _sheet.draftOf(student.studentId);
    final status = draft?.status;
    final away = status != null && !isGradable(status);
    final value = draft?.testPoints;
    final bad = _sheet.problems[student.studentId] == SheetProblem.testPoints;
    final max = _sheet.testMax;
    final pct = value == null || value.isNaN ? null : testPercent(value, max);
    return Container(
      color: bad ? const Color(0x14DC2626) : null,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              student.fullName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                color: away ? colors.mutedText : null,
              ),
            ),
          ),
          if (away)
            SizedBox(
              width: 136,
              child: Text(
                '${status == statusExcused ? l.excusedShort : l.absentShort} · 0',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: colors.mutedText,
                ),
              ),
            )
          else ...[
            SizedBox(
              width: 64,
              child: TextFormField(
                key: ValueKey('test-${student.studentId}'),
                initialValue:
                    draft?.testInput ??
                    (value == null || value.isNaN ? '' : formatScore(value)),
                enabled: !busy && status != null,
                textAlign: TextAlign.center,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [LengthLimitingTextInputFormatter(6)],
                onChanged: (text) =>
                    _sheet.setTestPoints(student.studentId, text),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: '–',
                  border: const OutlineInputBorder(),
                  errorText: bad ? '' : null,
                  errorStyle: const TextStyle(height: 0, fontSize: 0),
                ),
              ),
            ),
            SizedBox(
              width: 40,
              child: Text(
                ' /$max',
                style: TextStyle(fontSize: 12, color: colors.mutedText),
              ),
            ),
            SizedBox(
              width: 32,
              child: Text(
                max != 100 && pct != null ? pct.round().toString() : '',
                textAlign: TextAlign.end,
                style: TextStyle(fontSize: 12, color: colors.mutedText),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _footer(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final dirty = _sheet.dirtyCount;
    final problems = _sheet.problems.length;
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.line)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                dirty == 0
                    ? l.saved
                    : problems > 0
                    ? l.needFixing(problems)
                    : l.toSave(dirty),
                style: TextStyle(
                  color: problems > 0 ? const Color(0xFFDC2626) : null,
                ),
              ),
            ),
            FilledButton.icon(
              onPressed: dirty == 0 || _switching ? null : _save,
              icon: const Icon(Icons.save_rounded, size: 18),
              label: Text(l.save),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({
    required this.label,
    required this.child,
    this.accent = false,
  });

  final String label;
  final Widget child;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: accent ? colors.softBg : colors.line.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: accent ? colors.softText : colors.mutedText,
            ),
          ),
          child,
        ],
      ),
    );
  }
}
