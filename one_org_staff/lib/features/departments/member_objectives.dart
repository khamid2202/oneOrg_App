import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/api_client.dart';
import '../../shared/staff_context.dart';
import '../../shared/sub_page.dart';

/// A member's lesson-plan objectives in the statistics period, latest week
/// first, with the ticks their lessons gave each line — the web's
/// `MemberObjectives` (`GET /departments/:id/members/:userId/objectives`).
class MemberObjectivesPage extends StatefulWidget {
  const MemberObjectivesPage({
    super.key,
    required this.ctx,
    required this.departmentId,
    required this.memberId,
    required this.memberName,
    this.start,
    this.end,
  });

  final StaffContext ctx;
  final int departmentId;
  final int memberId;
  final String memberName;

  /// The statistics period (`YYYY-MM-DD`); the server defaults to the year.
  final String? start;
  final String? end;

  @override
  State<MemberObjectivesPage> createState() => _MemberObjectivesPageState();
}

class _MemberObjectivesPageState extends State<MemberObjectivesPage> {
  List<Map<String, dynamic>>? _weeks;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final body = await widget.ctx.api.get(
        '/departments/${widget.departmentId}/members/${widget.memberId}/objectives',
        {
          if (widget.start != null && widget.end != null) ...{
            'start_date': widget.start,
            'end_date': widget.end,
          },
        },
      );
      final weeks = ApiClient.one(body)['weeks'];
      if (!mounted) return;
      setState(
        () => _weeks = weeks is List
            ? weeks.whereType<Map>().map(Map<String, dynamic>.from).toList()
            : const [],
      );
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  static List<Map<String, dynamic>> _objectives(Map<String, dynamic> week) =>
      (week['objectives'] as List? ?? const [])
          .whereType<Map>()
          .map(Map<String, dynamic>.from)
          .toList();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final weeks = _weeks;
    final locale = Localizations.localeOf(context).toString();
    String day(Object? v) {
      final d = DateTime.tryParse('${v ?? ''}');
      return d == null ? '' : DateFormat.MMMd(locale).format(d);
    }

    Widget body;
    if (_error != null) {
      body = ErrorState(error: _error!, onRetry: _load);
    } else if (weeks == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (weeks.isEmpty) {
      body = EmptyState(
        icon: Icons.track_changes_rounded,
        message: l.deptObjectivesNone,
      );
    } else {
      final all = [for (final w in weeks) ..._objectives(w)];
      body = RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Text(
              '${l.deptObjectives} · ${l.deptObjectivesSummary(weeks.length, all.where((o) => o['checked'] == true).length, all.length)}',
              style: TextStyle(color: colors.mutedText, fontSize: 12),
            ),
            for (final w in weeks)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${day(w['start_date'])}–${day(w['end_date'])}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        [
                          asStr(w['subject']),
                          if ((w['grades'] as List? ?? const []).isNotEmpty)
                            l.deptGradesShort((w['grades'] as List).join(', ')),
                          asStr(w['topic']),
                        ].whereType<String>().join(' · '),
                        style: TextStyle(fontSize: 12, color: colors.mutedText),
                      ),
                      const SizedBox(height: 4),
                      for (final o in _objectives(w)) _objective(l, o),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
    }
    return SubPage(title: widget.memberName, body: body);
  }

  Widget _objective(AppLocalizations l, Map<String, dynamic> o) {
    final colors = appColorsOf(context);
    final checked = o['checked'] == true;
    final lessons = asInt(o['lessons']) ?? 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Tooltip(
            message: checked
                ? l.deptObjectiveTicked(lessons)
                : l.deptObjectiveNotTicked,
            child: Icon(
              checked
                  ? Icons.check_box_rounded
                  : Icons.check_box_outline_blank_rounded,
              size: 18,
              color: checked ? colors.accent.solid : colors.mutedText,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(asStr(o['text']) ?? '')),
          if (lessons > 1)
            Text(
              '×$lessons',
              style: TextStyle(fontSize: 12, color: colors.mutedText),
            ),
        ],
      ),
    );
  }
}
