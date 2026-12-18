import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/grading_sheet_controller.dart';
import '../domain/lessons_repository.dart';
import 'package:one_org_staff/features/parents/chat_photo.dart';
import 'package:one_org_staff/shared/app_toast.dart';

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
        if (hw.choice != HomeworkStep.choiceNone)
          _HomeworkPhotos(sheet: sheet, readOnly: readOnly),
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

/// Photos on the homework: camera or gallery, uploaded at once and saved
/// with the step. A tap opens one; ✕ takes it off.
class _HomeworkPhotos extends StatelessWidget {
  const _HomeworkPhotos({required this.sheet, required this.readOnly});

  final GradingSheetController sheet;
  final bool readOnly;

  Future<void> _add(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final List<List<int>> photos;
    try {
      photos = await chooseChatPhotos(
        context,
        cameraLabel: l.chatCamera,
        galleryLabel: l.chatGallery,
        sendLabel: l.homeworkPhotosAdd,
      );
    } catch (_) {
      if (context.mounted) {
        showToast(context, l.homeworkPhotoFailed, kind: ToastKind.error);
      }
      return;
    }
    if (photos.isEmpty) return;
    final room =
        GradingSheetController.maxHomeworkPhotos -
        sheet.homework.photos.length -
        sheet.uploadingPhotos;
    if (photos.length > room && context.mounted) {
      showToast(
        context,
        l.homeworkPhotosMax(GradingSheetController.maxHomeworkPhotos),
        kind: ToastKind.warning,
      );
    }
    final failed = await sheet.addHomeworkPhotos(photos);
    if (failed > 0 && photos.length <= room && context.mounted) {
      showToast(context, l.homeworkPhotoFailed, kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final photos = sheet.homework.photos;
    final uploading = sheet.uploadingPhotos;
    final full =
        photos.length + uploading >= GradingSheetController.maxHomeworkPhotos;
    if (readOnly && photos.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final photo in photos)
            Stack(
              key: ValueKey('homework-photo-${photo.url}'),
              clipBehavior: Clip.none,
              children: [
                GestureDetector(
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (_) => Dialog(
                      insetPadding: const EdgeInsets.all(12),
                      child: InteractiveViewer(child: Image.network(photo.url)),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      photo.url,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        width: 72,
                        height: 72,
                        color: colors.softBg,
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: colors.mutedText,
                        ),
                      ),
                    ),
                  ),
                ),
                if (!readOnly)
                  Positioned(
                    top: -6,
                    right: -6,
                    child: Material(
                      color: Colors.black87,
                      shape: const CircleBorder(),
                      child: InkWell(
                        key: ValueKey('remove-photo-${photo.url}'),
                        customBorder: const CircleBorder(),
                        onTap: () => sheet.removeHomeworkPhoto(photo.url),
                        child: Tooltip(
                          message: l.homeworkPhotoRemove,
                          child: const Padding(
                            padding: EdgeInsets.all(3),
                            child: Icon(
                              Icons.close_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          for (var i = 0; i < uploading; i++)
            Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.softBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          if (!readOnly && !full)
            InkWell(
              key: const ValueKey('add-homework-photo'),
              borderRadius: BorderRadius.circular(10),
              onTap: () => _add(context),
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  border: Border.all(color: colors.line),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_a_photo_outlined,
                      size: 22,
                      color: colors.mutedText,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l.homeworkPhotos,
                      style: TextStyle(fontSize: 11, color: colors.mutedText),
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
