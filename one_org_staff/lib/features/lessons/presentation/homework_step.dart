import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/grading_sheet_controller.dart';
import '../domain/lessons_repository.dart';

/// Step 3: one tap on this week's plan homework, none, or custom text; and a
/// lesson note. Taps save at once, typing after a pause.
class HomeworkStepView extends StatefulWidget {
  const HomeworkStepView({super.key, required this.sheet});

  final GradingSheetController sheet;

  @override
  State<HomeworkStepView> createState() => _HomeworkStepViewState();
}

class _HomeworkStepViewState extends State<HomeworkStepView> {
  late final _custom = TextEditingController(text: _customText);
  late final _note = TextEditingController(text: widget.sheet.homework.note);
  final _customFocus = FocusNode();
  late bool _noteOpen = (widget.sheet.homework.note ?? '').trim().isNotEmpty;

  String get _customText {
    final hw = widget.sheet.homework;
    return hw.choice == HomeworkStep.choiceCustom ? hw.text ?? '' : '';
  }

  @override
  void dispose() {
    widget.sheet.flushHomework();
    _custom.dispose();
    _note.dispose();
    _customFocus.dispose();
    super.dispose();
  }

  void _change(HomeworkStep next, {bool typing = false}) =>
      widget.sheet.changeHomework(next, typing: typing);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final sheet = widget.sheet;
    final hw = sheet.homework;
    final readOnly = sheet.homeworkReadOnly;
    final weekNo = sheet.lesson?.planWeek?.weekNo;
    // Nothing chosen yet: this week's first plan homework is the suggestion.
    final suggestion = hw.choice == null && hw.planItems.isNotEmpty
        ? hw.planItems.first
        : null;
    final hasNote = (hw.note ?? '').trim().isNotEmpty;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l.homeworkTitle,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        Text(
          l.homeworkHint,
          style: TextStyle(fontSize: 12, color: colors.mutedText),
        ),
        const SizedBox(height: 10),
        if (hw.planItems.isNotEmpty) ...[
          Row(
            children: [
              Icon(Icons.menu_book_rounded, size: 14, color: colors.mutedText),
              const SizedBox(width: 5),
              Text(
                weekNo == null ? l.homeworkPlan : 'W$weekNo',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: colors.mutedText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final item in hw.planItems)
            _Option(
              icon: Icons.menu_book_rounded,
              selected: hw.choice == HomeworkStep.choicePlan && hw.text == item,
              suggested: suggestion == item,
              onTap: readOnly
                  ? null
                  : () => _change(
                      hw.copyWith(choice: HomeworkStep.choicePlan, text: item),
                    ),
              label: item,
            ),
        ],
        Row(
          children: [
            Expanded(
              child: _Option(
                icon: Icons.block_rounded,
                selected: hw.choice == HomeworkStep.choiceNone,
                onTap: readOnly
                    ? null
                    : () =>
                          _change(hw.copyWith(choice: HomeworkStep.choiceNone)),
                label: l.homeworkNone,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Option(
                icon: Icons.edit_rounded,
                selected: hw.choice == HomeworkStep.choiceCustom,
                onTap: readOnly
                    ? null
                    : () {
                        _custom.text = _customText;
                        _change(
                          hw.copyWith(
                            choice: HomeworkStep.choiceCustom,
                            text: _custom.text,
                          ),
                        );
                        _customFocus.requestFocus();
                      },
                label: l.homeworkCustom,
              ),
            ),
          ],
        ),
        if (hw.choice == HomeworkStep.choiceCustom)
          Focus(
            onFocusChange: (focused) {
              if (!focused) sheet.flushHomework();
            },
            child: TextField(
              key: const ValueKey('custom-homework'),
              controller: _custom,
              focusNode: _customFocus,
              enabled: !readOnly,
              minLines: 2,
              maxLines: 6,
              maxLength: 5000,
              decoration: InputDecoration(
                hintText: l.homeworkTitle,
                counterText: '',
                border: const OutlineInputBorder(),
              ),
              onChanged: (text) => _change(
                sheet.homework.copyWith(
                  choice: HomeworkStep.choiceCustom,
                  text: text,
                ),
                typing: true,
              ),
            ),
          ),
        const SizedBox(height: 12),
        Divider(color: colors.line),
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() => _noteOpen = !_noteOpen),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              border: Border.all(color: colors.line),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.sticky_note_2_outlined,
                  size: 18,
                  color: colors.mutedText,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.lessonNote,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        l.lessonNoteHint,
                        style: TextStyle(fontSize: 12, color: colors.mutedText),
                      ),
                    ],
                  ),
                ),
                if (hasNote)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: colors.softBg,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      l.lessonNoteAdded,
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                Icon(
                  _noteOpen
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                  color: colors.mutedText,
                ),
              ],
            ),
          ),
        ),
        if (_noteOpen) ...[
          const SizedBox(height: 8),
          Focus(
            onFocusChange: (focused) {
              if (!focused) sheet.flushHomework();
            },
            child: TextField(
              key: const ValueKey('lesson-note'),
              controller: _note,
              enabled: !readOnly,
              minLines: 2,
              maxLines: 5,
              maxLength: 5000,
              decoration: InputDecoration(
                hintText: l.lessonNotePlaceholder,
                counterText: '',
                border: const OutlineInputBorder(),
              ),
              onChanged: (text) =>
                  _change(sheet.homework.copyWith(note: text), typing: true),
            ),
          ),
        ],
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.icon,
    required this.selected,
    required this.label,
    required this.onTap,
    this.suggested = false,
  });

  final IconData icon;
  final bool selected;
  final bool suggested;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final accent = colors.accent.solid;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? colors.softBg : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected || suggested ? accent : colors.line,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  icon,
                  size: 17,
                  color: selected || suggested ? accent : colors.mutedText,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(label, style: const TextStyle(fontSize: 14)),
                ),
                const SizedBox(width: 8),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 20,
                  color: selected ? accent : colors.line,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
