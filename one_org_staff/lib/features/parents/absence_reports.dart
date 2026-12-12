import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/api_client.dart';
import '../../shared/sub_page.dart';
import 'parent_chats.dart';

typedef _Json = Map<String, dynamic>;

/// The absences parents reported, from today on (`GET /absence-reports`).
/// The class teacher marks each as seen; the parent's app shows it.
class AbsenceReportsPage extends StatefulWidget {
  const AbsenceReportsPage({super.key, required this.api});
  final ApiClient api;

  @override
  State<AbsenceReportsPage> createState() => _AbsenceReportsPageState();
}

class _AbsenceReportsPageState extends State<AbsenceReportsPage> {
  List<_Json>? _rows;
  Object? _error;
  final _busy = <int>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final rows = ApiClient.rows(await widget.api.get('/absence-reports'));
      if (mounted) setState(() => _rows = rows);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _confirm(int id) async {
    setState(() => _busy.add(id));
    try {
      await widget.api.post('/absence-reports/$id/confirm');
      final rows = ApiClient.rows(await widget.api.get('/absence-reports'));
      if (mounted) setState(() => _rows = rows);
    } catch (e) {
      if (mounted) {
        toast(context, errorText(e, AppLocalizations.of(context).loadFailed));
      }
    }
    if (mounted) setState(() => _busy.remove(id));
  }

  Future<void> _open(_Json r) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (sheet) => _AbsenceSheet(
      api: widget.api,
      report: r,
      onConfirm: () {
        Navigator.pop(sheet);
        _confirm(asInt(r['id'])!);
      },
      onChat: () {
        Navigator.pop(sheet);
        SubPage.push(
          context,
          ParentChatPage(api: widget.api, personId: asInt(r['person_id'])!),
        );
      },
    ),
  );

  static String _day(Object? iso) {
    final d = DateTime.tryParse('$iso');
    return d == null ? '' : DateFormat('dd.MM').format(d);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final rows = _rows;
    return SubPage(
      title: l.absenceReports,
      body: rows == null
          ? _error != null
                ? ErrorState(error: _error!, onRetry: _load)
                : const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                children: [
                  if (rows.isEmpty)
                    EmptyState(
                      icon: Icons.event_available_outlined,
                      message: l.absenceNone,
                    ),
                  for (final r in rows)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _card(context, r),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _card(BuildContext context, _Json r) {
    final l = AppLocalizations.of(context);
    final muted = TextStyle(
      fontSize: 12,
      color: appColorsOf(context).mutedText,
    );
    final id = asInt(r['id'])!;
    final from = _day(r['start_date']), to = _day(r['end_date']);
    final seen = r['seen_at'] != null;
    final note = asStr(r['note']);
    final today = isoDay(DateTime.now());
    final now =
        '${r['start_date']}'.compareTo(today) <= 0 &&
        '${r['end_date']}'.compareTo(today) >= 0;
    return AppCard(
      onTap: () => _open(r),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ParentsAvatar(name: personName(r), url: asStr(r['picture'])),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  personName(r),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(from == to ? from : '$from – $to'),
                    Tag(_reason(l, r), color: const Color(0xFF2563EB)),
                    if (now) Tag(l.today, color: const Color(0xFFD97706)),
                  ],
                ),
                if (note != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      note,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                const SizedBox(height: 6),
                Text(
                  [
                    ?asStr(r['reporter_name']),
                    ?asStr(r['class_name']),
                  ].join(' · '),
                  style: muted,
                ),
                if (seen)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      l.absenceSeenBy(asStr(r['seen_by_name']) ?? '—'),
                      style: muted,
                    ),
                  )
                else if (r['can_confirm'] == true)
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.tonalIcon(
                      onPressed: _busy.contains(id) ? null : () => _confirm(id),
                      icon: const Icon(Icons.done_rounded, size: 18),
                      label: Text(l.absenceConfirm),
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

String _reason(AppLocalizations l, _Json r) => switch (r['reason']) {
  'sick' => l.absenceSick,
  'family' => l.absenceFamily,
  'travel' => l.absenceTravel,
  _ => l.absenceOther,
};

/// Everything about one reported absence, with the ways to reach the parents.
class _AbsenceSheet extends StatefulWidget {
  const _AbsenceSheet({
    required this.api,
    required this.report,
    required this.onConfirm,
    required this.onChat,
  });

  final ApiClient api;
  final _Json report;
  final VoidCallback onConfirm;
  final VoidCallback onChat;

  @override
  State<_AbsenceSheet> createState() => _AbsenceSheetState();
}

class _AbsenceSheetState extends State<_AbsenceSheet> {
  List<_Json> _guardians = const [];

  @override
  void initState() {
    super.initState();
    _loadGuardians();
  }

  /// The numbers are an extra: without access to them the sheet does without.
  Future<void> _loadGuardians() async {
    final personId = asInt(widget.report['person_id']);
    if (personId == null) return;
    try {
      final rows = ApiClient.rows(
        await widget.api.get('/guardians', {'person_id': personId}),
      );
      if (mounted) {
        setState(
          () => _guardians = [
            for (final g in rows)
              if (asStr(g['phone']) != null) g,
          ],
        );
      }
    } catch (_) {}
  }

  Future<void> _call(String phone) async {
    var ok = false;
    try {
      ok = await launchUrl(
        Uri.parse('tel:${phone.replaceAll(RegExp(r'[^\d+]'), '')}'),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {}
    if (!ok && mounted) {
      // Over the sheet, which would cover a snack bar.
      final l = AppLocalizations.of(context);
      await showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(l.colleaguesCantCall),
          content: SelectableText(phone),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final r = widget.report;
    final day = DateFormat('EEE, d MMM', locale);
    final time = DateFormat('d MMM, HH:mm', locale);
    String at(Object? iso) {
      final d = DateTime.tryParse('$iso');
      return d == null ? '—' : time.format(d.toLocal());
    }

    final from = DateTime.tryParse('${r['start_date']}');
    final to = DateTime.tryParse('${r['end_date']}');
    final dates = from == null || to == null
        ? '—'
        : from == to
        ? day.format(from)
        : '${day.format(from)} – ${day.format(to)} '
              // Rounded, so a clock change doesn't lose a day.
              '(${l.absenceDays((to.difference(from).inHours / 24).round() + 1)})';
    final seen = r['seen_at'] != null;
    final mine = r['can_confirm'] == true;
    final note = asStr(r['note']);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ParentsAvatar(name: personName(r), url: asStr(r['picture'])),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  personName(r),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (asStr(r['class_name']) case final name?) Text(name),
            ],
          ),
          const SizedBox(height: 12),
          _field(context, l.absenceDates, dates),
          _field(context, l.absenceReason, _reason(l, r)),
          if (note != null) _field(context, l.absenceNote, note),
          if (asStr(r['reporter_name']) case final name?)
            _field(
              context,
              l.absenceReportedBy,
              '$name · ${parentRelation(l, r['reporter_relation'])}',
            ),
          if (r['created_at'] != null)
            _field(context, l.absenceReportedAt, at(r['created_at'])),
          _field(
            context,
            l.absenceStatus,
            seen
                ? '${l.absenceSeenBy(asStr(r['seen_by_name']) ?? '—')} · ${at(r['seen_at'])}'
                : l.absenceNotSeen,
          ),
          if (_guardians.isNotEmpty) ...[
            const Divider(height: 24),
            _label(context, l.absencePhones),
            for (final g in _guardians)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text(
                  '${asStr(g['full_name']) ?? ''} · '
                  '${parentRelation(l, g['relation'])}',
                ),
                subtitle: Text(asStr(g['phone'])!),
                trailing: const Icon(Icons.call_outlined),
                onTap: () => _call(asStr(g['phone'])!),
              ),
          ],
          // Only the class teachers can do these.
          if (mine) ...[
            const SizedBox(height: 12),
            if (!seen)
              FilledButton.icon(
                onPressed: widget.onConfirm,
                icon: const Icon(Icons.done_rounded, size: 18),
                label: Text(l.absenceConfirm),
              ),
            if (asInt(r['person_id']) != null)
              OutlinedButton.icon(
                onPressed: widget.onChat,
                icon: const Icon(Icons.forum_outlined, size: 18),
                label: Text(l.absenceChat),
              ),
          ],
        ],
      ),
    );
  }

  Widget _label(BuildContext context, String text) => Text(
    text,
    style: TextStyle(fontSize: 12, color: appColorsOf(context).mutedText),
  );

  Widget _field(BuildContext context, String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(context, label),
        const SizedBox(height: 2),
        Text(value),
      ],
    ),
  );
}
