import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';

/// Where a student is by today's turnstile passes.
enum GateState { inSchool, left, noPass }

/// One student's passes today (`GET /my-class/:id/turnstile` → `students`).
class GatePass {
  const GatePass({
    required this.out,
    this.firstIn,
    this.lastOut,
    this.stayedSince,
  });

  final bool out;
  final DateTime? firstIn;
  final DateTime? lastOut;

  /// In since an earlier day: no pass today, never left.
  final DateTime? stayedSince;

  static GatePass fromJson(Map json) => GatePass(
    out: json['status'] == 'out',
    firstIn: DateTime.tryParse('${json['first_in']}'),
    lastOut: DateTime.tryParse('${json['last_out']}'),
    stayedSince: DateTime.tryParse('${json['stayed_since']}'),
  );
}

GateState gateState(GatePass? pass) => pass == null
    ? GateState.noPass
    : pass.out
    ? GateState.left
    : GateState.inSchool;

/// Turnstile times are school time (Tashkent, UTC+5), whatever the phone's
/// zone.
String gateClock(DateTime? time) {
  if (time == null) return '';
  final school = time.toUtc().add(const Duration(hours: 5));
  return '${school.hour.toString().padLeft(2, '0')}:'
      '${school.minute.toString().padLeft(2, '0')}';
}

/// The time to show for a pass: when they left, or when they came in.
String gatePassTime(GatePass pass) =>
    gateClock(pass.out ? pass.lastOut : pass.firstIn ?? pass.stayedSince);

const gateColors = {
  GateState.inSchool: Color(0xFF10B981),
  GateState.left: Color(0xFF94A3B8),
  GateState.noPass: Color(0xFFF43F5E),
};

const gateIcons = {
  GateState.inSchool: Icons.login_rounded,
  GateState.left: Icons.logout_rounded,
  GateState.noPass: Icons.door_front_door_outlined,
};

String gateTitle(AppLocalizations l, GateState state) => switch (state) {
  GateState.inSchool => l.gateAtSchool,
  GateState.left => l.gateLeft,
  GateState.noPass => l.gateNoPass,
};

/// Who is at school right now: a ring with "in / total", a count per state
/// and a tile per student.
class GateSummary extends StatelessWidget {
  const GateSummary({super.key, required this.students});

  /// Every current student, at school first.
  final List<({String name, GatePass? pass})> students;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final counts = {for (final s in GateState.values) s: 0};
    for (final s in students) {
      counts[gateState(s.pass)] = counts[gateState(s.pass)]! + 1;
    }
    return Container(
      key: const ValueKey('class-gate'),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: colors.line),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox.square(
                dimension: 96,
                child: CustomPaint(
                  painter: _RingPainter(
                    counts: counts,
                    total: students.length,
                    track: colors.line,
                  ),
                  child: Center(
                    child: Text.rich(
                      TextSpan(
                        text: '${counts[GateState.inSchool]}',
                        children: [
                          TextSpan(
                            text: '/${students.length}',
                            style: TextStyle(
                              fontSize: 13,
                              color: colors.mutedText,
                            ),
                          ),
                        ],
                      ),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              for (final state in GateState.values)
                Expanded(
                  child: Tooltip(
                    message: gateTitle(l, state),
                    child: Container(
                      margin: const EdgeInsets.only(left: 6),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: gateColors[state]!.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            gateIcons[state],
                            size: 18,
                            color: gateColors[state],
                          ),
                          Text(
                            '${counts[state]}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: gateColors[state],
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = 6.0;
              final perRow = math.max(3, (constraints.maxWidth / 110).floor());
              final width =
                  (constraints.maxWidth - gap * (perRow - 1)) / perRow;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final s in students)
                    Tooltip(
                      message: gateTitle(l, gateState(s.pass)),
                      child: Container(
                        width: width,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: gateColors[gateState(s.pass)],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              gateIcons[gateState(s.pass)],
                              size: 14,
                              color: Colors.white,
                            ),
                            Text(
                              s.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              s.pass == null ? '—' : gatePassTime(s.pass!),
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.white.withValues(alpha: 0.85),
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.counts,
    required this.total,
    required this.track,
  });

  final Map<GateState, int> counts;
  final int total;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 11.0;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(rect, 0, math.pi * 2, false, paint..color = track);
    if (total == 0) return;
    var start = -math.pi / 2;
    for (final state in GateState.values) {
      final sweep = counts[state]! / total * math.pi * 2;
      if (sweep > 0) {
        canvas.drawArc(
          rect,
          start,
          sweep,
          false,
          paint..color = gateColors[state]!,
        );
      }
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.total != total || old.counts.toString() != counts.toString();
}

/// Today's turnstile log, newest first as the server sends it; folded until
/// tapped.
class GateLog extends StatefulWidget {
  const GateLog({super.key, required this.events});

  final List<Map> events;

  @override
  State<GateLog> createState() => _GateLogState();
}

class _GateLogState extends State<GateLog> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    if (widget.events.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(height: 16, color: colors.line),
        InkWell(
          key: const ValueKey('gate-log'),
          borderRadius: BorderRadius.circular(6),
          onTap: () => setState(() => _open = !_open),
          child: Tooltip(
            message: l.gateLog,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.history_rounded,
                    size: 15,
                    color: colors.mutedText,
                  ),
                  Text(
                    ' ${widget.events.length}',
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.mutedText,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Icon(
                    _open
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    size: 16,
                    color: colors.mutedText,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_open)
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 240),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(top: 4),
              children: [
                for (final e in widget.events)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 1),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 44,
                          child: Text(
                            gateClock(DateTime.tryParse('${e['event_time']}')),
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.mutedText,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        Icon(
                          e['door'] == 'exit'
                              ? Icons.logout_rounded
                              : Icons.login_rounded,
                          size: 13,
                          color: e['door'] == 'exit'
                              ? colors.mutedText
                              : const Color(0xFF047857),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${e['name'] ?? ''}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
