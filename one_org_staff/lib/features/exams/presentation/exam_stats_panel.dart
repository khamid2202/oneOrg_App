import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:one_org_staff/app/theme.dart';
import 'package:one_org_staff/l10n/generated/app_localizations.dart';

import 'exam_common.dart';

/// Score bands, low to high, coloured like the % next to each score.
const examBands = [
  (label: '<60', min: 0, color: Color(0xFFDC2626)),
  (label: '60–74', min: 60, color: Color(0xFFEA580C)),
  (label: '75–89', min: 75, color: Color(0xFFD97706)),
  (label: '90+', min: 90, color: Color(0xFF059669)),
];

/// The colour of a percentage: 90+ green, 75+ amber, 60+ orange, below red.
Color examPctColor(double pct) => examBands
    .lastWhere((b) => pct >= b.min, orElse: () => examBands.first)
    .color;

double _r1(double v) => (v * 10).round() / 10;

String _num(double v) => v == v.roundToDouble() ? '${v.toInt()}' : '$v';

/// One class of the same grade in this exam period and subject, from
/// `GET /exam-results/statistics/by-group`.
class ExamClassStat {
  const ExamClassStat({
    required this.groupId,
    required this.name,
    required this.avgPct,
    required this.results,
  });

  final int groupId;
  final String name;
  final double avgPct;
  final int results;
}

/// Bottom of the exam score sheet: this class's live numbers from the scores
/// typed so far, and every class of the grade (saved results) with the grade
/// average.
class ExamStatsPanel extends StatelessWidget {
  const ExamStatsPanel({
    super.key,
    required this.maxScore,
    required this.scores,
    required this.classes,
    required this.myGroupIds,
  });

  final int maxScore;

  /// One entry per student who can be scored; null is not scored yet.
  final List<double?> scores;
  final List<ExamClassStat> classes;
  final Set<int> myGroupIds;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final given = scores.whereType<double>().toList();
    final pcts = maxScore > 0
        ? given.map((v) => v / maxScore * 100).toList()
        : <double>[];
    final avg = pcts.isEmpty
        ? null
        : _r1(pcts.reduce((a, b) => a + b) / pcts.length);
    final bandCounts = [
      for (var i = 0; i < examBands.length; i++)
        pcts
            .where(
              (p) =>
                  p >= examBands[i].min &&
                  (i == examBands.length - 1 || p < examBands[i + 1].min),
            )
            .length,
    ];
    final results = classes.fold<int>(0, (s, c) => s + c.results);
    final gradeAvg = results == 0
        ? null
        : _r1(
            classes.fold<double>(0, (s, c) => s + c.avgPct * c.results) /
                results,
          );

    Widget tile(IconData icon, String label, String value, [Color? tone]) =>
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: colors.line),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 13, color: colors.mutedText),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11, color: colors.mutedText),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: tone,
                  ),
                ),
              ],
            ),
          ),
        );

    return ExamCard(
      key: const ValueKey('exam-stats'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              tile(
                Icons.bar_chart_rounded,
                l.examStatsAvg,
                avg == null ? '—' : '${_num(avg)}%',
                avg == null ? null : examPctColor(avg),
              ),
              const SizedBox(width: 6),
              tile(
                Icons.trending_up_rounded,
                l.examStatsMax,
                given.isEmpty
                    ? '—'
                    : '${_num(given.reduce(math.max))}/$maxScore',
              ),
              const SizedBox(width: 6),
              tile(
                Icons.trending_down_rounded,
                l.examStatsMin,
                given.isEmpty
                    ? '—'
                    : '${_num(given.reduce(math.min))}/$maxScore',
              ),
              const SizedBox(width: 6),
              tile(
                Icons.groups_rounded,
                l.examStatsGraded,
                '${given.length}/${scores.length}',
              ),
            ],
          ),
          if (given.isNotEmpty) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: SizedBox(
                height: 10,
                child: Row(
                  children: [
                    for (var i = 0; i < examBands.length; i++)
                      if (bandCounts[i] > 0)
                        Expanded(
                          flex: bandCounts[i],
                          child: ColoredBox(color: examBands[i].color),
                        ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 10,
              children: [
                for (var i = 0; i < examBands.length; i++)
                  Text(
                    '${examBands[i].label}: ${bandCounts[i]}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: examBands[i].color,
                    ),
                  ),
              ],
            ),
          ],
          if (classes.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              gradeAvg == null
                  ? l.examStatsClasses
                  : l.examStatsGradeAvg('${_num(gradeAvg)}%'),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            for (final c in classes)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    SizedBox(
                      width: 56,
                      child: Text(
                        c.name,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: myGroupIds.contains(c.groupId)
                              ? FontWeight.w800
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: (c.avgPct / 100).clamp(0, 1),
                          minHeight: myGroupIds.contains(c.groupId) ? 12 : 8,
                          backgroundColor: colors.softBg,
                          color: examPctColor(c.avgPct),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 52,
                      child: Text(
                        '${_num(_r1(c.avgPct))}%',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
