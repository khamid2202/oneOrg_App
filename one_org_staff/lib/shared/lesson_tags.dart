import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';

const _emerald = Color(0xFF047857);
const _sky = Color(0xFF0369A1);
const _indigo = Color(0xFF4338CA);

/// The lab modes, strongest first: a lab room, a classroom with the lab kit
/// on request, a practical in the classroom.
const _labModes = {'lab': _emerald, 'lab_req': _sky, 'practical': _indigo};

/// The colour a lesson's card is tinted with for its lab mode, or null.
Color? labTint(List<String> tags) {
  for (final mode in _labModes.keys) {
    if (tags.contains(mode)) return _labModes[mode];
  }
  return null;
}

/// A timetable entry's tags as small tinted chips, like the web's
/// `LessonTags`: "Lab" with a flask, "+" for "+ after the lesson", any other
/// tag as plain text. [labWeek] ('A' / 'B') marks lab tags that apply only
/// in that week.
class LessonTags extends StatelessWidget {
  const LessonTags({
    super.key,
    required this.tags,
    this.onDark = false,
    this.labWeek,
  });

  final List<String> tags;

  /// On a filled (accent) row, where tints would vanish.
  final bool onDark;
  final String? labWeek;

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final tag in tags)
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Tooltip(
              message: [
                switch (tag) {
                  'lab' => l.tagLab,
                  'lab_req' => l.tagLabReq,
                  'practical' => l.tagPractical,
                  'after' => l.tagAfter,
                  _ => tag,
                },
                if (_week(tag) case final week?) l.tagWeek(week),
              ].join(' · '),
              child: _chip(tag),
            ),
          ),
      ],
    );
  }

  String? _week(String tag) =>
      _labModes.containsKey(tag) && labWeek != null ? labWeek : null;

  Widget _chip(String tag) {
    final (icon, label, color) = switch (tag) {
      'lab' => (Icons.science_outlined, 'Lab', _emerald),
      'lab_req' => (Icons.emergency_outlined, 'Lab', _sky),
      'practical' => (Icons.biotech_outlined, '', _indigo),
      'after' => (Icons.schedule_rounded, '+', const Color(0xFFB45309)),
      _ => (null, tag, const Color(0xFF475569)),
    };
    final week = _week(tag);
    final text = [if (label.isNotEmpty) label, ?week].join(' ');
    final fg = onDark ? Colors.white : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: onDark
            ? Colors.white.withValues(alpha: 0.2)
            : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 10, color: fg),
            if (text.isNotEmpty) const SizedBox(width: 2),
          ],
          if (text.isNotEmpty)
            Text(
              text,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
        ],
      ),
    );
  }
}
