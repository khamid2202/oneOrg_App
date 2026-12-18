import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../MyLessons/lesson_points_repository.dart';
import 'class_insights.dart';
import 'class_turnstile.dart';

const _tabular = [FontFeature.tabularFigures()];

const _absentColor = Color(0xFFE11D48);
const _lateColor = Color(0xFFD97706);
const _excusedColor = Color(0xFF0284C7);

double? _num(Object? v) => v is num ? v.toDouble() : double.tryParse('$v');
int _int(Object? v) => _num(v)?.toInt() ?? 0;

String _fmt(double? v) => v == null
    ? '—'
    : v >= 99.95
    ? v.toStringAsFixed(0)
    : v.toStringAsFixed(1);

/// "Abdurashidov Muhammadali" → "Abdurashidov M."
String _shortName(String full) {
  final parts = full.trim().split(RegExp(r'\s+'));
  if (parts.length < 2 || parts[1].isEmpty) return parts.first;
  return '${parts[0]} ${parts[1][0]}.';
}

String _iso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Attendance rate colour: 95+ green, 85+ amber, below red.
Color _rateColor(BuildContext context, double? rate) => rate == null
    ? appColorsOf(context).mutedText
    : rate >= 95
    ? const Color(0xFF047857)
    : rate >= 85
    ? _lateColor
    : _absentColor;

/// Exam and grade bands (0–100), as on the Grades tab.
Color? _bandColor(double? v) => v == null
    ? null
    : v >= 85
    ? const Color(0xFF10B981)
    : v >= 70
    ? const Color(0xFF0EA5E9)
    : v >= 50
    ? const Color(0xFFF59E0B)
    : const Color(0xFFF43F5E);

Widget _loading() => const Padding(
  padding: EdgeInsets.symmetric(vertical: 40),
  child: Center(child: CircularProgressIndicator()),
);

Widget _message(BuildContext context, String text, {VoidCallback? onRetry}) =>
    Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text, style: TextStyle(color: appColorsOf(context).mutedText)),
            if (onRetry != null)
              TextButton(
                onPressed: onRetry,
                child: Text(AppLocalizations.of(context).retry),
              ),
          ],
        ),
      ),
    );

Widget _rangeChip(
  BuildContext context, {
  required String label,
  required bool selected,
  required VoidCallback onTap,
  Key? key,
}) {
  final colors = appColorsOf(context);
  return Padding(
    padding: const EdgeInsets.only(right: 4),
    child: InkWell(
      key: key,
      borderRadius: BorderRadius.circular(6),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? colors.accent.solid : null,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : colors.mutedText,
          ),
        ),
      ),
    ),
  );
}

/// Homeroom attendance: who is absent or late today, the class rate over the
/// last 7/30/90 days with a bar per day, and every student's absences and
/// lates, worst first — the web's class Attendance tab.
class ClassAttendanceView extends StatefulWidget {
  const ClassAttendanceView({
    super.key,
    required this.insights,
    required this.groupId,
    required this.students,
    this.today,
  });

  final ClassInsightsRepository insights;
  final int groupId;
  final List<StudentEntry> students;

  /// Tests pin the day.
  final DateTime? today;

  @override
  State<ClassAttendanceView> createState() => _ClassAttendanceViewState();
}

class _ClassAttendanceViewState extends State<ClassAttendanceView> {
  int _days = 30;
  late Future<Map<String, dynamic>> _future = _load();

  /// Today's turnstile passes; null without a turnstile (optional).
  Map<String, dynamic>? _gate;

  @override
  void initState() {
    super.initState();
    widget.insights
        .turnstile(widget.groupId)
        .then((gate) {
          if (mounted && gate != null) setState(() => _gate = gate);
        })
        .catchError((_) {});
  }

  Future<Map<String, dynamic>> _load() {
    final end = widget.today ?? DateTime.now();
    final start = DateTime(end.year, end.month, end.day - (_days - 1));
    return widget.insights.attendance(
      widget.groupId,
      start: _iso(start),
      end: _iso(end),
    );
  }

  void _pick(int days) => setState(() {
    _days = days;
    _future = _load();
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    return FutureBuilder<Map<String, dynamic>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _message(
            context,
            l.classAttendanceFailed,
            onRetry: () => setState(() => _future = _load()),
          );
        }
        final data = snapshot.data;
        if (data == null) return _loading();
        final summary = (data['summary'] as Map?) ?? const {};
        final today = (data['today'] as Map?) ?? const {};
        final todayStudents = [
          for (final s in (today['students'] as List?) ?? const [])
            if (s is Map) s,
        ];
        final trend = [
          for (final d in (data['trend'] as List?) ?? const [])
            if (d is Map) d,
        ];
        final byPerson = {
          for (final r in (data['students'] as List?) ?? const [])
            if (r is Map) '${r['person_id']}': r,
        };
        final gate = _gate;
        final passes = {
          for (final s in (gate?['students'] as List?) ?? const [])
            if (s is Map) '${s['person_id']}': GatePass.fromJson(s),
        };
        final rows = [
          for (final s in widget.students)
            (
              name: s.fullName,
              row: byPerson['${s.personId}'],
              pass: passes['${s.personId}'],
            ),
        ];
        int count(Map? r, String key) => _int(r?[key]);
        rows.sort((a, b) {
          // With a turnstile: at school first, then left, then no pass.
          if (gate != null) {
            final g = gateState(a.pass).index - gateState(b.pass).index;
            if (g != 0) return g;
          }
          final abs = count(b.row, 'absent') - count(a.row, 'absent');
          if (abs != 0) return abs;
          final late = count(b.row, 'late') - count(a.row, 'late');
          return late != 0 ? late : a.name.compareTo(b.name);
        });
        final rate = _int(summary['total']) > 0
            ? _num(summary['attendance_rate'])
            : null;
        final statuses = [
          ('absent', Icons.person_off_outlined, _absentColor, l.absent),
          ('late', Icons.schedule_rounded, _lateColor, l.late),
          ('excused', Icons.verified_user_outlined, _excusedColor, l.excused),
        ];

        return Column(
          key: const ValueKey('class-attendance'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (gate != null) ...[
              GateSummary(
                students: [
                  for (final r in rows)
                    (name: _shortName(r.name), pass: r.pass),
                ],
              ),
              const SizedBox(height: 12),
            ],
            // Today
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(color: colors.line),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.today_rounded,
                        size: 15,
                        color: colors.mutedText,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        l.classAttendanceToday,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.how_to_reg_outlined,
                        size: 14,
                        color: colors.mutedText,
                      ),
                      Text(
                        ' ${_int(today['marked'])}/${widget.students.length}',
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.mutedText,
                          fontFeatures: _tabular,
                        ),
                      ),
                      for (final (key, icon, color, title) in statuses) ...[
                        const SizedBox(width: 8),
                        Tooltip(
                          message: title,
                          child: Row(
                            children: [
                              Icon(icon, size: 14, color: color),
                              Text(
                                ' ${todayStudents.where((s) => s['status'] == key).length}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: color,
                                  fontFeatures: _tabular,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (todayStudents.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        for (final s in todayStudents)
                          for (final (key, icon, color, _) in statuses)
                            if (s['status'] == key)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(icon, size: 12, color: color),
                                    const SizedBox(width: 3),
                                    Text(
                                      _shortName('${s['full_name'] ?? ''}'),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: color,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ],
                    ),
                  ],
                  if (gate != null)
                    GateLog(
                      events: [
                        for (final e in (gate['events'] as List?) ?? const [])
                          if (e is Map) e,
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // The range: class rate and counts
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.softBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    rate == null ? '—' : '${_fmt(rate)}%',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: _rateColor(context, rate),
                      fontFeatures: _tabular,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                for (final (key, icon, color, title) in statuses)
                  Expanded(
                    child: Tooltip(
                      message: title,
                      child: Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            Icon(icon, size: 15, color: color),
                            Text(
                              '${_int(summary[key])}',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: color,
                                fontFeatures: _tabular,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final d in const [7, 30, 90])
                  _rangeChip(
                    context,
                    key: ValueKey('attendance-$d'),
                    label: l.daysShort(d),
                    selected: _days == d,
                    onTap: () => _pick(d),
                  ),
                if (snapshot.connectionState != ConnectionState.done)
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            if (trend.isNotEmpty) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 48,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final d in trend)
                      Expanded(
                        child: Tooltip(
                          message:
                              '${'${d['date']}'.substring(0, 10)} · ${_fmt(_num(d['attendance_rate']))}%',
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 0.5),
                            // 50–100% fills the height, so the dips show.
                            height:
                                48 *
                                (((_num(d['attendance_rate']) ?? 0) - 50) * 2)
                                    .clamp(6, 100) /
                                100,
                            decoration: BoxDecoration(
                              color: _rateColor(
                                context,
                                _num(d['attendance_rate']),
                              ),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(2),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            // Students, most absences first
            for (final r in rows)
              Container(
                margin: const EdgeInsets.only(bottom: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  border: Border.all(color: colors.line),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _shortName(r.name),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (r.pass case final pass?)
                      Tooltip(
                        message: pass.out
                            ? l.gateLeft
                            : pass.stayedSince != null && pass.firstIn == null
                            ? l.gateStayed
                            : l.gateIn,
                        child: Row(
                          children: [
                            Icon(
                              pass.out
                                  ? Icons.logout_rounded
                                  : pass.stayedSince != null &&
                                        pass.firstIn == null
                                  ? Icons.dark_mode_outlined
                                  : Icons.login_rounded,
                              size: 13,
                              color: pass.out
                                  ? colors.mutedText
                                  : const Color(0xFF047857),
                            ),
                            Text(
                              ' ${gatePassTime(pass)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: pass.out
                                    ? colors.mutedText
                                    : const Color(0xFF047857),
                                fontFeatures: _tabular,
                              ),
                            ),
                          ],
                        ),
                      ),
                    for (final (key, icon, color, _) in statuses)
                      if (count(r.row, key) > 0)
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Row(
                            children: [
                              Icon(icon, size: 13, color: color),
                              Text(
                                ' ${count(r.row, key)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: color,
                                  fontFeatures: _tabular,
                                ),
                              ),
                            ],
                          ),
                        ),
                    SizedBox(
                      width: 46,
                      child: Builder(
                        builder: (context) {
                          final rowRate = _int(r.row?['total']) > 0
                              ? _num(r.row?['attendance_rate'])
                              : null;
                          return Text(
                            rowRate == null ? '—' : '${rowRate.round()}%',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: _rateColor(context, rowRate),
                              fontFeatures: _tabular,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// The class's exam results, read-only: one exam period at a time, each
/// subject's class average and every student's average with their score per
/// exam — the web's class Exams tab.
class ClassExamsView extends StatefulWidget {
  const ClassExamsView({
    super.key,
    required this.insights,
    required this.groupId,
  });

  final ClassInsightsRepository insights;
  final int groupId;

  @override
  State<ClassExamsView> createState() => _ClassExamsViewState();
}

class _ClassExamsViewState extends State<ClassExamsView> {
  int? _periodId;
  late Future<Map<String, dynamic>> _future = _load();

  Future<Map<String, dynamic>> _load() async {
    final body = await widget.insights.exams(
      widget.groupId,
      examPeriodId: _periodId,
    );
    final meta = body['meta'];
    if (_periodId == null && meta is Map && meta['exam_period_id'] != null) {
      _periodId = _int(meta['exam_period_id']);
    }
    return body;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    return FutureBuilder<Map<String, dynamic>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _message(
            context,
            l.classExamsFailed,
            onRetry: () => setState(() => _future = _load()),
          );
        }
        final body = snapshot.data;
        if (body == null) return _loading();
        final data = (body['result'] as Map?) ?? const {};
        final periods = [
          for (final p in (data['periods'] as List?) ?? const [])
            if (p is Map) p,
        ];
        if (periods.isEmpty) return _message(context, l.classNoExams);
        final exams = [
          for (final e in (data['exams'] as List?) ?? const [])
            if (e is Map) e,
        ];
        final students =
            [
              for (final s in (data['students'] as List?) ?? const [])
                if (s is Map) s,
            ]..sort((a, b) {
              final diff = (_num(b['average']) ?? -1).compareTo(
                _num(a['average']) ?? -1,
              );
              return diff != 0
                  ? diff
                  : '${a['full_name']}'.compareTo('${b['full_name']}');
            });
        final scored = students.where((s) => _num(s['average']) != null);
        final classAvg = scored.isEmpty
            ? null
            : scored.fold<double>(0, (a, s) => a + _num(s['average'])!) /
                  scored.length;

        Widget chip(String text, double? value, {double? width}) => Container(
          width: width,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            color: _bandColor(value)?.withValues(alpha: 0.14) ?? colors.softBg,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            text,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _bandColor(value) ?? colors.mutedText,
              fontFeatures: _tabular,
            ),
          ),
        );

        return Column(
          key: const ValueKey('class-exams'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final p in periods)
                    _rangeChip(
                      context,
                      label: '${p['name'] ?? ''}',
                      selected: _periodId == _int(p['id']),
                      onTap: () => setState(() {
                        _periodId = _int(p['id']);
                        _future = _load();
                      }),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color:
                        _bandColor(classAvg)?.withValues(alpha: 0.14) ??
                        colors.softBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    _fmt(classAvg),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: _bandColor(classAvg) ?? colors.mutedText,
                      fontFeatures: _tabular,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Icon(Icons.groups_outlined, size: 16, color: colors.mutedText),
                Text(
                  ' ${scored.length}/${students.length}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: colors.mutedText,
                    fontFeatures: _tabular,
                  ),
                ),
              ],
            ),
            if (exams.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  for (final e in exams)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color:
                            _bandColor(
                              _num(e['average']),
                            )?.withValues(alpha: 0.14) ??
                            colors.softBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${e['subject'] ?? ''} ${_fmt(_num(e['average']))}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color:
                              _bandColor(_num(e['average'])) ??
                              colors.mutedText,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              // Students × exams, best average first
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const SizedBox(width: 130),
                        const SizedBox(
                          width: 52,
                          child: Text(
                            '%',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        for (final e in exams)
                          SizedBox(
                            width: 52,
                            child: Tooltip(
                              message:
                                  '${e['subject'] ?? ''} /${e['max_score'] ?? ''}',
                              child: Text(
                                '${e['subject'] ?? ''}'.length > 6
                                    ? '${e['subject']}'.substring(0, 6)
                                    : '${e['subject'] ?? ''}',
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: colors.mutedText,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    for (final s in students)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 130,
                              child: Text(
                                _shortName('${s['full_name'] ?? ''}'),
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            chip(
                              _fmt(_num(s['average'])),
                              _num(s['average']),
                              width: 52,
                            ),
                            for (final e in exams)
                              Builder(
                                builder: (context) {
                                  final scores = s['scores'];
                                  final v = scores is Map
                                      ? _num(scores['${e['id']}'])
                                      : null;
                                  final max = _num(e['max_score']) ?? 0;
                                  return SizedBox(
                                    width: 52,
                                    child: Text(
                                      v == null
                                          ? '·'
                                          : (v == v.roundToDouble()
                                                ? '${v.toInt()}'
                                                : '$v'),
                                      textAlign: TextAlign.right,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: v == null || max == 0
                                            ? colors.mutedText
                                            : _bandColor(v / max * 100),
                                        fontFeatures: _tabular,
                                      ),
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
