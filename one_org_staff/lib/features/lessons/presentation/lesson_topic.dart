import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/grading_sheet_controller.dart';
import '../domain/lessons_repository.dart';
import 'package:one_org_staff/shared/app_toast.dart';

/// The lesson's topic (class register). Optional. Tap to pick any topic of
/// the annual plan (the list opens at this week) or type one. Until one is
/// picked, this week's plan topic shows as the suggestion.
class LessonTopic extends StatefulWidget {
  const LessonTopic({super.key, required this.sheet, required this.canEdit});

  final GradingSheetController sheet;
  final bool canEdit;

  @override
  State<LessonTopic> createState() => _LessonTopicState();
}

class _LessonTopicState extends State<LessonTopic> {
  bool _saving = false;

  Future<void> _save(String? topic) async {
    final l = AppLocalizations.of(context);
    setState(() => _saving = true);
    try {
      await widget.sheet.setTopic(topic);
    } catch (error) {
      if (mounted) {
        showToast(
          context,
          error is UploadRefused ? error.message : l.lessonTopicFailed,
          kind: ToastKind.error,
        );
      }
    }
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _pick() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) =>
          _TopicPicker(plan: widget.sheet.plan, current: widget.sheet.topic),
    );
    if (picked != null && mounted) await _save(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final topic = widget.sheet.topic;
    final week = widget.sheet.lesson?.planWeek;
    final suggestion = (week?.topic ?? '').isEmpty ? null : week!.topic;
    if (topic == null && suggestion == null && !widget.canEdit) {
      return const SizedBox.shrink();
    }
    final shown = topic ?? suggestion;
    final accent = colors.accent.solid;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: topic != null ? colors.softBg : Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: topic != null ? accent : colors.line),
              ),
              child: InkWell(
                key: const Key('lesson-topic'),
                borderRadius: BorderRadius.circular(8),
                onTap: widget.canEdit && !_saving ? _pick : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      if (topic != null)
                        Icon(Icons.check_rounded, size: 16, color: accent)
                      else if (week != null && suggestion != null)
                        _WeekChip(weekNo: week.weekNo, current: false),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: shown ?? l.lessonTopic,
                            style: TextStyle(
                              fontWeight: shown == null
                                  ? null
                                  : FontWeight.w500,
                              color: shown == null ? colors.mutedText : null,
                            ),
                            children: [
                              if (topic == null &&
                                  (week?.unit ?? '').isNotEmpty)
                                TextSpan(
                                  text: ' · ${week!.unit}',
                                  style: TextStyle(
                                    color: colors.mutedText,
                                    fontWeight: FontWeight.normal,
                                  ),
                                ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                      if (_saving)
                        const SizedBox.square(
                          dimension: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else if (widget.canEdit)
                        Icon(
                          Icons.expand_more_rounded,
                          size: 18,
                          color: colors.mutedText,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (topic != null && widget.canEdit)
            IconButton(
              key: const Key('lesson-topic-clear'),
              tooltip: l.lessonTopicClear,
              visualDensity: VisualDensity.compact,
              onPressed: _saving ? null : () => _save(null),
              icon: Icon(
                Icons.close_rounded,
                size: 18,
                color: colors.mutedText,
              ),
            ),
        ],
      ),
    );
  }
}

class _WeekChip extends StatelessWidget {
  const _WeekChip({required this.weekNo, required this.current});

  final int weekNo;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: current ? colors.accent.solid : colors.softBg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        'W$weekNo',
        style: TextStyle(
          fontSize: 11,
          height: 1.4,
          fontWeight: FontWeight.w700,
          color: current ? Colors.white : colors.accent.solid,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

/// Every topic of the plan, opened at this week, and a custom one.
class _TopicPicker extends StatefulWidget {
  const _TopicPicker({required this.plan, required this.current});

  final LessonPlanObjectives? plan;
  final String? current;

  @override
  State<_TopicPicker> createState() => _TopicPickerState();
}

class _TopicPickerState extends State<_TopicPicker> {
  final _custom = TextEditingController();
  final _currentKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final row = _currentKey.currentContext;
      if (row != null && row.mounted) {
        Scrollable.ensureVisible(row, alignment: 0.4);
      }
    });
  }

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  void _submitCustom() {
    final text = _custom.text.trim();
    if (text.isNotEmpty) Navigator.pop(context, text);
  }

  String? _day(String? iso) {
    final date = iso == null ? null : DateTime.tryParse(iso);
    if (date == null) return null;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return DateFormat.MMMd(locale).format(date);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final weeks = [
      for (final w in widget.plan?.weeks ?? const <PlanObjectiveWeek>[])
        if ((w.topic ?? '').trim().isNotEmpty) w,
    ];
    final currentId = widget.plan?.currentWeekId;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.75,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                l.lessonTopic,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (weeks.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  l.lessonTopicNoPlan,
                  style: TextStyle(color: colors.mutedText),
                ),
              )
            else
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      for (final w in weeks)
                        ListTile(
                          key: w.id == currentId
                              ? _currentKey
                              : ValueKey('topic-week-${w.id}'),
                          dense: true,
                          selected: widget.current == w.topic!.trim(),
                          tileColor: w.id == currentId ? colors.softBg : null,
                          leading: _WeekChip(
                            weekNo: w.weekNo,
                            current: w.id == currentId,
                          ),
                          minLeadingWidth: 0,
                          title: Text(w.topic!.trim()),
                          subtitle: Text(
                            [
                              ?_day(w.startDate),
                              if ((w.unit ?? '').isNotEmpty &&
                                  w.unit != w.topic)
                                w.unit!,
                            ].join(' · '),
                          ),
                          trailing: widget.current == w.topic!.trim()
                              ? Icon(
                                  Icons.check_rounded,
                                  color: colors.accent.solid,
                                )
                              : null,
                          onTap: () => Navigator.pop(context, w.topic!.trim()),
                        ),
                    ],
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('lesson-topic-custom'),
                      controller: _custom,
                      maxLength: 255,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submitCustom(),
                      decoration: InputDecoration(
                        hintText: l.lessonTopicCustom,
                        isDense: true,
                        counterText: '',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  IconButton(
                    key: const Key('lesson-topic-save'),
                    tooltip: l.lessonTopicSave,
                    onPressed: _submitCustom,
                    icon: const Icon(Icons.check_rounded),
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
