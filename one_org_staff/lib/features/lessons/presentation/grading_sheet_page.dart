import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/domain/auth_repository.dart';
import '../application/grading_sheet_controller.dart';
import '../application/lessons_outbox.dart';
import '../domain/lesson_grading.dart';
import '../domain/lessons_repository.dart';
import 'attendance_step.dart';
import 'homework_step.dart';
import 'plan_week_badge.dart';
import 'scores_step.dart';
import 'test_scoring_page.dart';
import 'uploads_sheet.dart';
import 'package:one_org_staff/shared/app_toast.dart';

enum _Step { attendance, scores, homework }

String _shortTime(String? time) =>
    time == null || time.length < 5 ? '' : time.substring(0, 5);

/// A lesson's steps: attendance first, then scores for those who came, then
/// homework and a note.
class GradingSheetPage extends StatefulWidget {
  const GradingSheetPage({
    super.key,
    required this.repository,
    required this.outbox,
    required this.lessonId,
    this.fallbackTitle,
    this.fallbackSubject,
    this.teams = const {},
  });

  final LessonsRepository repository;
  final LessonsOutbox outbox;
  final int lessonId;
  final String? fallbackTitle;
  final String? fallbackSubject;

  /// Student id → team, when opened from Team Shuffle: rows are grouped and
  /// edged in the team's colour.
  final Map<int, TeamMark> teams;

  @override
  State<GradingSheetPage> createState() => _GradingSheetPageState();
}

class _GradingSheetPageState extends State<GradingSheetPage> {
  late final GradingSheetController _sheet = GradingSheetController(
    repository: widget.repository,
    outbox: widget.outbox,
    lessonId: widget.lessonId,
  )..load();

  _Step _step = _Step.attendance;
  final _requestReason = TextEditingController();
  bool _requesting = false;
  bool _subjectSaving = false;
  bool _expandAll = false;

  @override
  void dispose() {
    _requestReason.dispose();
    _sheet.dispose();
    super.dispose();
  }

  void _toast(String message, ToastKind kind) =>
      showToast(context, message, kind: kind);

  String _errorText(Object error) => error is AuthFailure
      ? error.message
      : AppLocalizations.of(context).loadLessonsFailed;

  /// Step 1 saves attendance by itself, so it is stored even when a teacher
  /// never grades. Leaving it (button or tab) always goes through here.
  void _goNext([_Step? next]) {
    if (!_sheet.readOnly && _sheet.attendanceDirty) {
      _sheet.saveAttendance();
      _toast(AppLocalizations.of(context).attendanceSaved, ToastKind.success);
    }
    setState(
      () => _step = next ?? (_sheet.isGraded ? _Step.scores : _Step.homework),
    );
  }

  void _save() {
    final l = AppLocalizations.of(context);
    if (_sheet.problems.isNotEmpty) {
      _toast(l.fixHighlightedRows, ToastKind.warning);
      return;
    }
    _sheet.save();
    _toast(_sheet.isDraft ? l.draftSaved : l.scoresSaved, ToastKind.success);
    setState(() => _step = _Step.homework);
  }

  /// After the grading window: the changed scores go for approval.
  Future<void> _request() async {
    final l = AppLocalizations.of(context);
    if (_sheet.problems.isNotEmpty) {
      _toast(l.fixHighlightedRows, ToastKind.warning);
      return;
    }
    setState(() => _requesting = true);
    try {
      final count = await _sheet.requestChanges(reason: _requestReason.text);
      if (!mounted) return;
      _requestReason.clear();
      _toast(l.gradeChangeSent(count), ToastKind.success);
    } catch (error) {
      if (mounted) {
        _toast(
          error is UploadRefused ? error.message : l.gradeChangeFailed,
          ToastKind.error,
        );
      }
    } finally {
      if (mounted) setState(() => _requesting = false);
    }
  }

  Future<void> _withdraw(int requestId) async {
    final l = AppLocalizations.of(context);
    try {
      await _sheet.withdrawChange(requestId);
    } catch (error) {
      if (mounted) {
        _toast(
          error is UploadRefused ? error.message : l.gradeChangeWithdrawFailed,
          ToastKind.error,
        );
      }
    }
  }

  /// The closed-window banner in request mode, with a reason box once
  /// something changed, and the lesson's pending requests.
  List<Widget> _requestBanners(AppLocalizations l) {
    final colors = appColorsOf(context);
    const amber = Color(0xFFB45309);
    final pending = _sheet.pendingChanges;
    String value(Object? v) => v == null ? '–' : '$v';
    String fieldName(String field) => switch (field) {
      'test_points' => l.testLabel,
      'comment' => l.commentHint,
      _ => categoryLabel(l, field),
    };
    return [
      _Banner(text: l.gradeChangeBanner),
      if (_sheet.dirtyCount > 0)
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
          child: TextField(
            key: const ValueKey('grade-change-reason'),
            controller: _requestReason,
            maxLength: 500,
            decoration: InputDecoration(
              isDense: true,
              counterText: '',
              hintText: l.gradeChangeReasonHint,
              border: const OutlineInputBorder(),
            ),
          ),
        ),
      if (pending.isNotEmpty)
        Container(
          margin: const EdgeInsets.fromLTRB(12, 4, 12, 4),
          decoration: BoxDecoration(
            color: const Color(0x1AF59E0B),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0x66F59E0B)),
          ),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              key: const ValueKey('grade-change-pending'),
              dense: true,
              tilePadding: const EdgeInsets.symmetric(horizontal: 10),
              leading: const Icon(
                Icons.hourglass_top_rounded,
                size: 18,
                color: amber,
              ),
              title: Text(
                l.gradeChangePending(pending.length),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: amber,
                ),
              ),
              children: [
                for (final r in pending)
                  ListTile(
                    dense: true,
                    title: Text(r.studentName),
                    subtitle: Text(
                      [
                        for (final e in r.changes.entries)
                          e.key == 'comment'
                              ? '${fieldName(e.key)}: ${value(e.value.to)}'
                              : '${fieldName(e.key)} ${value(e.value.from)} → ${value(e.value.to)}',
                      ].join(' · '),
                      style: TextStyle(color: colors.mutedText),
                    ),
                    trailing: IconButton(
                      tooltip: l.gradeChangeWithdraw,
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () => _withdraw(r.id),
                    ),
                  ),
              ],
            ),
          ),
        ),
    ];
  }

  /// Done on step 3: an untouched step takes the plan's suggestion.
  void _finishHomework() {
    final hw = _sheet.homework;
    if (!_sheet.homeworkReadOnly &&
        hw.choice == null &&
        hw.planItems.isNotEmpty) {
      _sheet.changeHomework(
        hw.copyWith(choice: HomeworkStep.choicePlan, text: hw.planItems.first),
      );
    } else {
      _sheet.flushHomework();
    }
    _leave();
  }

  _Step get _previousStep => switch (_step) {
    _Step.homework when _sheet.isGraded => _Step.scores,
    _ => _Step.attendance,
  };

  void _openTest() {
    Navigator.of(context)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => TestScoringPage(
              repository: widget.repository,
              outbox: widget.outbox,
              lessonId: widget.lessonId,
            ),
          ),
        )
        .then((_) {
          if (mounted) _sheet.load();
        });
  }

  Future<void> _undoTest() async {
    final l = AppLocalizations.of(context);
    final ok = await confirmTestSwitch(context, l.undoTestConfirm);
    if (!ok || !mounted) return;
    final done = await switchTestDay(context, _sheet, {'is_test': false});
    if (done && mounted) _toast(l.testUndone, ToastKind.success);
  }

  void _leave() {
    if (_sheet.hasUnsavedEdits) {
      _confirmLeave();
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _confirmLeave() async {
    final l = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.unsavedTitle),
        content: Text(l.unsavedBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l.stay),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l.leave),
          ),
        ],
      ),
    );
    if (leave == true && mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _sheet,
      builder: (context, _) {
        return PopScope(
          canPop: _step == _Step.attendance && !_sheet.hasUnsavedEdits,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            // The system back undoes Next first; the arrow always leaves.
            _step != _Step.attendance
                ? setState(() => _step = _previousStep)
                : _confirmLeave();
          },
          child: Scaffold(
            body: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(context),
                  if (_sheet.lesson?.planWeek case final week?
                      when (week.topic ?? '').isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: PlanWeekBadge(
                          week: week,
                          showUnit: true,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  if (_sheet.isTest) _testRow(context),
                  if (_sheet.hasPlan)
                    _Objectives(
                      sheet: _sheet,
                      canEdit: !(_sheet.lesson?.isCancelled ?? true),
                    ),
                  _tabs(context),
                  ..._columnHeader(),
                  ..._banners(context),
                  Expanded(child: _body(context)),
                  if (_hasRoster ||
                      (_step == _Step.homework &&
                          !_sheet.loading &&
                          _sheet.loadError == null))
                    _bottomBar(context),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Economics ↔ Business: which subject this lesson is.
  Widget _subjectPicker(BuildContext context) {
    final lesson = _sheet.lesson!;
    final l = AppLocalizations.of(context);
    return PopupMenuButton<int>(
      key: const ValueKey('lesson-subject'),
      tooltip: l.lessonSubject,
      enabled: !_subjectSaving,
      initialValue: lesson.subjectId,
      onSelected: (id) async {
        setState(() => _subjectSaving = true);
        try {
          await _sheet.pickSubject(id);
        } catch (error) {
          if (mounted) {
            _toast(
              error is UploadRefused ? error.message : l.lessonSubjectFailed,
              ToastKind.error,
            );
          }
        } finally {
          if (mounted) setState(() => _subjectSaving = false);
        }
      },
      itemBuilder: (_) => [
        for (final o in lesson.subjectOptions)
          PopupMenuItem(value: o.id, child: Text(o.name)),
      ],
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            lesson.subject ?? '',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          _subjectSaving
              ? const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : const Icon(Icons.arrow_drop_down_rounded),
        ],
      ),
    );
  }

  bool get _hasRoster =>
      !_sheet.loading && _sheet.loadError == null && _sheet.students.isNotEmpty;

  Widget _header(BuildContext context) {
    final lesson = _sheet.lesson;
    final colors = appColorsOf(context);
    final title = lesson?.classLabel ?? widget.fallbackTitle ?? '';
    final subject = lesson?.subject ?? widget.fallbackSubject;
    final locale = Localizations.localeOf(context).toString();
    final dateLine = [
      if (lesson?.date != null) DateFormat.MMMEd(locale).format(lesson!.date!),
      if (lesson?.room != null) lesson!.room!,
    ].join(' · ');
    final hasTime = lesson?.startTime != null;

    return SizedBox(
      height: 48,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: _leave,
          ),
          Expanded(
            child: _sheet.canPickSubject
                ? Row(
                    children: [
                      Flexible(
                        child: Text(
                          '$title · ',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      _subjectPicker(context),
                    ],
                  )
                : Text(
                    subject == null || subject.isEmpty
                        ? title
                        : '$title · $subject',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
          if (_sheet.isDraft)
            Tooltip(
              message: AppLocalizations.of(context).draftHint,
              child: Container(
                margin: const EdgeInsets.only(left: 6),
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0x1FF59E0B),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.edit_note_rounded,
                      size: 14,
                      color: Color(0xFFB45309),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      AppLocalizations.of(context).draftBadge,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFB45309),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(left: 8, right: 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (hasTime)
                  Text(
                    '${_shortTime(lesson!.startTime)}–${_shortTime(lesson.endTime)}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                if (dateLine.isNotEmpty)
                  Text(
                    dateLine,
                    style: TextStyle(fontSize: 12, color: colors.mutedText),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Test day: a chip to its grades, what it is out of, and Undo.
  Widget _testRow(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      child: Row(
        children: [
          ActionChip(
            avatar: const Icon(Icons.fact_check_outlined, size: 16),
            label: Text(_sheet.lesson?.testName ?? l.testLabel),
            onPressed: _openTest,
            visualDensity: VisualDensity.compact,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l.testOutOf(_sheet.testMax),
              style: TextStyle(fontSize: 12, color: colors.mutedText),
            ),
          ),
          TextButton.icon(
            onPressed: _sheet.readOnly ? null : _undoTest,
            icon: const Icon(Icons.undo_rounded, size: 16),
            label: Text(l.undoTest),
          ),
        ],
      ),
    );
  }

  Widget _tabs(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);

    Widget tab(_Step step, String number, String label) {
      final active = _step == step;
      final blocked =
          step != _Step.attendance &&
          _step == _Step.attendance &&
          _sheet.lateMissingCount > 0;
      return Expanded(
        child: InkWell(
          onTap: blocked
              ? null
              : () {
                  if (step != _Step.attendance && _step == _Step.attendance) {
                    _goNext(step);
                  } else {
                    setState(() => _step = step);
                  }
                },
          child: Opacity(
            opacity: blocked ? 0.4 : 1,
            child: Container(
              height: 38,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    width: 2.5,
                    color: active ? colors.accent.solid : Colors.transparent,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 10,
                    backgroundColor: active ? colors.accent.solid : colors.line,
                    child: Text(
                      number,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: active ? Colors.white : colors.mutedText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: active ? colors.softText : colors.mutedText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.line)),
      ),
      child: Row(
        children: [
          tab(_Step.attendance, '1', l.attendance),
          if (_sheet.isGraded)
            tab(_Step.scores, '2', _sheet.isTest ? l.testLabel : l.scores),
          tab(_Step.homework, _sheet.isGraded ? '3' : '2', l.homeworkTitle),
        ],
      ),
    );
  }

  List<Widget> _columnHeader() {
    if (!_hasRoster || _step == _Step.homework) return const [];
    if (_step == _Step.scores && _sheet.isTest) return const [];
    return [
      _step == _Step.attendance
          ? AttendanceHeader(sheet: _sheet)
          : ScoresLegend(sheet: _sheet),
    ];
  }

  List<Widget> _banners(BuildContext context) {
    final lesson = _sheet.lesson;
    if (lesson == null) return const [];
    final l = AppLocalizations.of(context);
    if (lesson.isCancelled) {
      return [
        _Banner(
          text: lesson.cancelReason == null
              ? l.lessonCancelledBanner
              : l.lessonCancelledReasonBanner(lesson.cancelReason!),
        ),
      ];
    }
    if (_sheet.notStarted) {
      final opens = _sheet.opensAt!.add(const Duration(minutes: 10));
      final locale = Localizations.localeOf(context).toString();
      final now = DateTime.now();
      final sameDay =
          opens.year == now.year &&
          opens.month == now.month &&
          opens.day == now.day;
      final time = DateFormat.Hm(locale).format(opens);
      return [
        _Banner(
          text: l.opensAt(
            sameDay ? time : '$time, ${DateFormat.MMMEd(locale).format(opens)}',
          ),
          icon: Icons.schedule_rounded,
        ),
      ];
    }
    if (_sheet.requestMode && _step == _Step.scores) {
      return _requestBanners(l);
    }
    if (_sheet.windowClosed) return [_Banner(text: l.windowClosedBanner)];
    return const [];
  }

  Widget _body(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (_sheet.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = _sheet.loadError;
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_errorText(error), textAlign: TextAlign.center),
              const SizedBox(height: 10),
              OutlinedButton(onPressed: _sheet.load, child: Text(l.retry)),
            ],
          ),
        ),
      );
    }
    if (_step == _Step.homework) return HomeworkStepView(sheet: _sheet);
    if (_sheet.students.isEmpty) {
      return Center(child: Text(l.noStudents, textAlign: TextAlign.center));
    }
    if (_step == _Step.scores && _sheet.isTest) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l.testScoresElsewhere, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _openTest,
                icon: const Icon(Icons.fact_check_outlined, size: 18),
                label: Text(l.openTestGrades),
              ),
            ],
          ),
        ),
      );
    }
    return _step == _Step.attendance
        ? AttendanceStep(sheet: _sheet, teams: widget.teams)
        : ScoresStep(sheet: _sheet, expandAll: _expandAll, teams: widget.teams);
  }

  Widget _bottomBar(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    const red = Color(0xFFDC2626);

    Widget primary(String label, VoidCallback? onPressed, IconData icon) {
      return FilledButton.icon(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: colors.accent.solid,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 18),
        ),
        icon: Icon(icon, size: 18),
        label: Text(label),
      );
    }

    Widget round(IconData icon, String tooltip, VoidCallback onPressed) {
      return IconButton.outlined(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
      );
    }

    final upload = _uploadStatus(l);
    final List<Widget> children;
    if (_step == _Step.homework) {
      children = [
        round(
          Icons.arrow_back_rounded,
          l.back,
          () => setState(() => _step = _previousStep),
        ),
        const SizedBox(width: 8),
        Expanded(
          child:
              upload ??
              (_sheet.homeworkSaved
                  ? _status('✓ ${l.saved}', color: const Color(0xFF047857))
                  : const SizedBox.shrink()),
        ),
        primary(l.done, _finishHomework, Icons.check_rounded),
      ];
    } else if (_step == _Step.attendance) {
      final lateMissing = _sheet.lateMissingCount;
      children = [
        Expanded(
          child: lateMissing > 0
              ? _status(l.addMinutesForLate(lateMissing), color: red)
              : upload ??
                    (!_sheet.attendanceDirty && _sheet.attendanceStored
                        ? _status(
                            '✓ ${l.attendanceSaved}',
                            color: const Color(0xFF047857),
                          )
                        : _status(l.studentsCount(_sheet.students.length))),
        ),
        primary(
          _sheet.attendanceDirty && !_sheet.readOnly ? l.saveAndNext : l.next,
          lateMissing > 0 ? null : _goNext,
          Icons.arrow_forward_rounded,
        ),
      ];
    } else if (_sheet.isTest) {
      children = [
        round(
          Icons.arrow_back_rounded,
          l.attendance,
          () => setState(() => _step = _Step.attendance),
        ),
        const Spacer(),
        primary(
          l.next,
          () => setState(() => _step = _Step.homework),
          Icons.arrow_forward_rounded,
        ),
      ];
    } else {
      final problemCount = _sheet.problems.length;
      final dirty = _sheet.dirtyCount;
      children = [
        round(
          Icons.arrow_back_rounded,
          l.attendance,
          () => setState(() => _step = _Step.attendance),
        ),
        round(
          _expandAll ? Icons.unfold_less_rounded : Icons.unfold_more_rounded,
          _expandAll ? l.foldAll : l.unfoldAll,
          () => setState(() => _expandAll = !_expandAll),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: dirty == 0
              ? upload ??
                    (_sheet.readOnly
                        ? const SizedBox.shrink()
                        : _status(l.saved))
              : !_sheet.scoresTouched && !_sheet.scoresReadOnly
              ? const SizedBox.shrink()
              : problemCount > 0
              ? _status(l.needFixing(problemCount), color: red)
              : _sheet.requestMode
              ? _status('⏳ $dirty', color: const Color(0xFFB45309))
              : _status(l.toSave(dirty)),
        ),
        if (_sheet.requestMode)
          FilledButton.icon(
            key: const ValueKey('grade-change-request'),
            onPressed: dirty == 0 || _requesting ? null : _request,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFF59E0B),
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 18),
            ),
            icon: _requesting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.send_rounded, size: 18),
            label: Text(l.gradeChangeRequest),
          ),
        if (!_sheet.readOnly) ...[
          if (!_sheet.scoresTouched)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                onPressed: () => setState(() => _step = _Step.homework),
                child: Text(l.skip),
              ),
            ),
          primary(l.save, dirty == 0 ? null : _save, Icons.save_rounded),
        ],
      ];
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.line)),
      ),
      child: Row(children: children),
    );
  }

  /// Saves of this lesson still on the phone, or refused: tap for the list.
  Widget? _uploadStatus(AppLocalizations l) {
    final refused = _sheet.rejectedCount;
    final waiting = _sheet.waitingCount;
    if (refused == 0 && waiting == 0) return null;
    final color = refused > 0
        ? const Color(0xFFDC2626)
        : const Color(0xFFB45309);
    return InkWell(
      onTap: () => showUploadsSheet(context, widget.outbox),
      child: Row(
        children: [
          Icon(
            refused > 0
                ? Icons.warning_amber_rounded
                : Icons.cloud_upload_outlined,
            size: 15,
            color: color,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: _status(
              refused > 0
                  ? l.notAcceptedCount(refused)
                  : l.waitingToUpload(waiting),
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _status(String text, {Color? color}) {
    return Text(
      text,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 13,
        height: 1.15,
        fontWeight: color == null ? FontWeight.w400 : FontWeight.w600,
        color: color ?? appColorsOf(context).mutedText,
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text, this.icon = Icons.lock_outline_rounded});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: colors.softBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: colors.mutedText),
          const SizedBox(width: 7),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}

/// The colour of a score: green from 80, amber from 40, red below.
Color scoreColor(double score) {
  if (score >= 80) return const Color(0xFF047857);
  if (score >= lowScoreThreshold) return const Color(0xFFB45309);
  return const Color(0xFFB91C1C);
}

/// The lesson's agenda folded into one line: "Objectives 1/2 done", or the
/// next objective, with the class's pace. Opened, it lists the agenda (tick
/// = done, × = take off), then "Up next" from the plan (+ = plan for this
/// lesson, tick = done straight away), or the whole plan.
class _Objectives extends StatefulWidget {
  const _Objectives({required this.sheet, required this.canEdit});

  final GradingSheetController sheet;
  final bool canEdit;

  @override
  State<_Objectives> createState() => _ObjectivesState();
}

class _ObjectivesState extends State<_Objectives> {
  bool _open = false;
  bool _wholePlan = false;

  static const _behind = Color(0xFFB45309);
  static const _ahead = Color(0xFF0369A1);
  static const _onTrack = Color(0xFF047857);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final sheet = widget.sheet;
    final agenda = sheet.agenda;
    final plan = sheet.plan;
    final upNext = sheet.upNext;
    final done = agenda.where((o) => o.done).length;
    final onAgenda = {for (final a in agenda) a.key};

    Widget chip(String text, Color color) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );

    Widget weekTag(int weekNo) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: colors.softBg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        'W$weekNo',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: colors.mutedText,
        ),
      ),
    );

    Widget row({
      required int weekId,
      required int weekNo,
      required String text,
      required bool isOnAgenda,
      required bool isDone,
      String? doneOn,
    }) {
      final item = AgendaItem(weekId: weekId, weekNo: weekNo, text: text);
      return Row(
        children: [
          SizedBox(
            width: 32,
            height: 32,
            child: Checkbox(
              value: isDone,
              visualDensity: VisualDensity.compact,
              onChanged: widget.canEdit
                  ? (value) => value == true
                        ? sheet.setObjective(item.withDone(true))
                        : isOnAgenda
                        ? sheet.setObjective(item)
                        : sheet.removeObjective(item.key)
                  : null,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: isDone || doneOn != null ? colors.mutedText : null,
              ),
            ),
          ),
          if (doneOn != null) ...[
            Text(
              DateFormat('d MMM').format(DateTime.parse(doneOn)),
              style: TextStyle(fontSize: 11, color: colors.mutedText),
            ),
            const SizedBox(width: 6),
          ],
          weekTag(weekNo),
          if (widget.canEdit)
            SizedBox(
              width: 32,
              height: 32,
              child: isOnAgenda
                  ? IconButton(
                      tooltip: l.agendaRemove,
                      padding: EdgeInsets.zero,
                      iconSize: 16,
                      color: colors.mutedText,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => sheet.removeObjective(item.key),
                    )
                  : IconButton(
                      tooltip: l.agendaPlan,
                      padding: EdgeInsets.zero,
                      iconSize: 18,
                      color: colors.accent.solid,
                      icon: const Icon(Icons.add_rounded),
                      onPressed: () => sheet.setObjective(item),
                    ),
            ),
        ],
      );
    }

    Widget label(String text, {Color? color}) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color ?? colors.mutedText,
        ),
      ),
    );

    final pace = switch (plan?.pace) {
      'behind' => chip(l.paceBehind(plan!.behind), _behind),
      'ahead' => chip(l.paceAhead(plan!.ahead), _ahead),
      'on_track' => chip(l.paceOnTrack, _onTrack),
      _ => null,
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(
                children: [
                  Icon(
                    Icons.track_changes_rounded,
                    size: 15,
                    color: colors.mutedText,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    l.annualPlanObjectives,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 6),
                  if (agenda.isNotEmpty)
                    chip(
                      l.agendaDone(done, agenda.length),
                      done == agenda.length ? _onTrack : colors.mutedText,
                    )
                  else if (upNext.isNotEmpty)
                    Flexible(
                      child: Text(
                        l.agendaNext(upNext.first.text),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: colors.mutedText),
                      ),
                    ),
                  if (pace != null) ...[const SizedBox(width: 6), pace],
                  Icon(
                    _open
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    size: 18,
                    color: colors.mutedText,
                  ),
                ],
              ),
            ),
          ),
          if (_open)
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 280),
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final o in agenda)
                    row(
                      weekId: o.weekId,
                      weekNo: o.weekNo,
                      text: o.text,
                      isOnAgenda: true,
                      isDone: o.done,
                    ),
                  if (!_wholePlan && upNext.isNotEmpty) ...[
                    label(l.agendaUpNext.toUpperCase()),
                    for (final o in upNext)
                      row(
                        weekId: o.weekId,
                        weekNo: o.weekNo,
                        text: o.text,
                        isOnAgenda: false,
                        isDone: false,
                      ),
                  ],
                  if (_wholePlan)
                    for (final w in plan?.weeks ?? const <PlanObjectiveWeek>[])
                      if (w.items.any((o) => !onAgenda.contains(o.key))) ...[
                        label(
                          [
                            'W${w.weekNo}',
                            if (w.startDate != null)
                              DateFormat(
                                'd MMM',
                              ).format(DateTime.parse(w.startDate!)),
                            ?w.topic,
                          ].join(' · '),
                          color: w.id == plan!.currentWeekId
                              ? colors.accent.solid
                              : null,
                        ),
                        for (final o in w.items)
                          if (!onAgenda.contains(o.key))
                            row(
                              weekId: o.weekId,
                              weekNo: o.weekNo,
                              text: o.text,
                              isOnAgenda: false,
                              isDone: false,
                              doneOn: o.doneOn,
                            ),
                      ],
                  if (plan != null && plan.all.isNotEmpty)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                        ),
                        onPressed: () =>
                            setState(() => _wholePlan = !_wholePlan),
                        child: Text(
                          _wholePlan ? l.agendaUpNextOnly : l.agendaWholePlan,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
