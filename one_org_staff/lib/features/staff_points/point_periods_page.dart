import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/api_client.dart';
import '../../shared/staff_context.dart';
import '../../shared/sub_page.dart';
import '../me/domain/my_records.dart';
import '../me/presentation/period_bar.dart'
    show signedNumber, tabularFigures, toneOf;

/// "1 Dec 2026 – 28 Feb 2027".
String periodRange(BuildContext context, PointPeriod p) {
  final f = DateFormat(
    'd MMM yyyy',
    Localizations.localeOf(context).toString(),
  );
  String day(String iso) {
    final d = DateTime.tryParse(iso);
    return d == null ? iso : f.format(d);
  }

  return '${day(p.dateFrom)} – ${day(p.dateTo)}';
}

/// Every point period, newest first (docs/staff/point-periods.md).
Future<List<PointPeriod>> loadPointPeriods(ApiClient api) async =>
    ApiClient.rows(
      await api.get('/point-periods'),
    ).map(PointPeriod.fromJson).toList();

/// Points start over each period. Everyone can open a period's leaderboard;
/// `point_periods.*` adds, edits, closes, reopens and deletes them.
class PointPeriodsPage extends StatefulWidget {
  const PointPeriodsPage({super.key, required this.ctx});
  final StaffContext ctx;

  @override
  State<PointPeriodsPage> createState() => _PointPeriodsPageState();
}

enum _Action { edit, close, reopen, delete }

class _PointPeriodsPageState extends State<PointPeriodsPage> {
  List<PointPeriod>? _periods;
  Object? _error;

  StaffContext get ctx => widget.ctx;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final periods = await loadPointPeriods(ctx.api);
      if (mounted) setState(() => _periods = periods);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  /// Runs a change; the server's reason (an overlap, "already closed") shows
  /// as a toast.
  Future<bool> _run(Future<void> Function() change) async {
    final l = AppLocalizations.of(context);
    try {
      await change();
      if (mounted) toast(context, l.ppDone);
      await _load();
      return true;
    } catch (e) {
      if (mounted) toast(context, errorText(e, l.loadFailed));
      return false;
    }
  }

  Future<void> _edit([PointPeriod? period]) async {
    final body = await showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _PeriodForm(initial: period),
    );
    if (body == null) return;
    await _run(
      () => period == null
          ? ctx.api.post('/point-periods', body)
          : ctx.api.patch('/point-periods/${period.id}', body),
    );
  }

  Future<void> _act(PointPeriod period, _Action action) async {
    final l = AppLocalizations.of(context);
    if (action == _Action.edit) return _edit(period);
    final (label, body) = switch (action) {
      _Action.close => (l.ppClose, l.ppCloseBody),
      _Action.reopen => (l.ppReopen, l.ppReopenBody),
      _ => (l.delete, l.ppDeleteBody),
    };
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$label · ${period.name}'),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(label),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _run(
      () => switch (action) {
        _Action.close => ctx.api.post('/point-periods/${period.id}/close'),
        _Action.reopen => ctx.api.post('/point-periods/${period.id}/reopen'),
        _ => ctx.api.delete('/point-periods/${period.id}'),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final periods = _periods;
    final canUpdate = ctx.can('point_periods.update');
    final canDelete = ctx.can('point_periods.delete');
    return SubPage(
      title: l.ppTitle,
      floatingActionButton: ctx.can('point_periods.create')
          ? FloatingActionButton.extended(
              onPressed: _edit,
              icon: const Icon(Icons.add_rounded),
              label: Text(l.ppNew),
            )
          : null,
      body: _error != null && periods == null
          ? ErrorState(error: _error!, onRetry: _load)
          : periods == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: periods.isEmpty
                  ? ListView(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(32),
                          child: Text(
                            l.ppEmpty,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: colors.mutedText),
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(8, 4, 8, 96),
                      itemCount: periods.length,
                      separatorBuilder: (_, _) => Divider(
                        height: 1,
                        color: colors.line.withValues(alpha: 0.5),
                      ),
                      itemBuilder: (context, i) {
                        final p = periods[i];
                        final actions = [
                          if (canUpdate && !p.closed) _Action.edit,
                          if (canUpdate && !p.closed) _Action.close,
                          if (canUpdate && p.closed) _Action.reopen,
                          if (canDelete && !p.closed) _Action.delete,
                        ];
                        return ListTile(
                          key: ValueKey('period-${p.id}'),
                          dense: true,
                          contentPadding: const EdgeInsets.only(left: 8),
                          title: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  p.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              PeriodStatus(period: p),
                            ],
                          ),
                          subtitle: Text(periodRange(context, p)),
                          onTap: () => SubPage.push(
                            context,
                            PeriodResultsPage(ctx: ctx, period: p),
                          ),
                          trailing: actions.isEmpty
                              ? const Icon(Icons.chevron_right_rounded)
                              : PopupMenuButton<_Action>(
                                  onSelected: (a) => _act(p, a),
                                  itemBuilder: (_) => [
                                    for (final a in actions)
                                      PopupMenuItem(
                                        value: a,
                                        child: Text(switch (a) {
                                          _Action.edit => l.edit,
                                          _Action.close => l.ppClose,
                                          _Action.reopen => l.ppReopen,
                                          _Action.delete => l.delete,
                                        }),
                                      ),
                                  ],
                                ),
                        );
                      },
                    ),
            ),
    );
  }
}

/// Closed (with a lock) / Current / Open.
class PeriodStatus extends StatelessWidget {
  const PeriodStatus({super.key, required this.period});
  final PointPeriod period;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final (label, color) = period.closed
        ? (l.ppClosed, colors.mutedText)
        : period.current
        ? (l.ppCurrent, const Color(0xFF059669))
        : (l.ppOpen, const Color(0xFFB45309));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (period.closed) ...[
            Icon(Icons.lock_rounded, size: 10, color: color),
            const SizedBox(width: 2),
          ],
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Name and two dates; pops `{name, date_from, date_to}`.
class _PeriodForm extends StatefulWidget {
  const _PeriodForm({this.initial});
  final PointPeriod? initial;

  @override
  State<_PeriodForm> createState() => _PeriodFormState();
}

class _PeriodFormState extends State<_PeriodForm> {
  late final _name = TextEditingController(text: widget.initial?.name ?? '');
  late DateTime? _from = DateTime.tryParse(widget.initial?.dateFrom ?? '');
  late DateTime? _to = DateTime.tryParse(widget.initial?.dateTo ?? '');

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pick({required bool from}) async {
    final current = from ? _from : _to;
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? (from ? null : _from) ?? DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );
    if (picked != null) setState(() => from ? _from = picked : _to = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final from = _from, to = _to;
    final valid =
        _name.text.trim().isNotEmpty &&
        from != null &&
        to != null &&
        !to.isBefore(from);
    Widget dateButton(String label, DateTime? value, bool isFrom) => Expanded(
      child: OutlinedButton.icon(
        icon: const Icon(Icons.event_rounded, size: 18),
        label: Text(value == null ? label : '$label ${isoDay(value)}'),
        onPressed: () => _pick(from: isFrom),
      ),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.initial == null ? l.ppNew : l.ppEdit,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _name,
            autofocus: widget.initial == null,
            maxLength: 100,
            decoration: InputDecoration(
              isDense: true,
              hintText: l.ppName,
              counterText: '',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              dateButton(l.from, from, true),
              const SizedBox(width: 8),
              dateButton(l.to, to, false),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: valid
                ? () => Navigator.pop(context, {
                    'name': _name.text.trim(),
                    'date_from': isoDay(from),
                    'date_to': isoDay(to),
                  })
                : null,
            child: Text(l.save),
          ),
        ],
      ),
    );
  }
}

/// A period's ranked totals: frozen once closed, live while open.
class PeriodResultsPage extends StatefulWidget {
  const PeriodResultsPage({super.key, required this.ctx, required this.period});
  final StaffContext ctx;
  final PointPeriod period;

  @override
  State<PeriodResultsPage> createState() => _PeriodResultsPageState();
}

class _PeriodResultsPageState extends State<PeriodResultsPage> {
  List<Map<String, dynamic>>? _rows;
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
        '/point-periods/${widget.period.id}/results',
      );
      final rows = ApiClient.one(body)['rows'];
      if (mounted) {
        setState(
          () => _rows = rows is List
              ? rows.whereType<Map>().map(Map<String, dynamic>.from).toList()
              : const [],
        );
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final rows = _rows;
    final p = widget.period;
    return SubPage(
      title: p.name,
      body: _error != null && rows == null
          ? ErrorState(error: _error!, onRetry: _load)
          : rows == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                children: [
                  Row(
                    children: [
                      PeriodStatus(period: p),
                      const SizedBox(width: 8),
                      Text(
                        periodRange(context, p),
                        style: TextStyle(fontSize: 12, color: colors.mutedText),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (rows.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        l.ppNoPoints,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colors.mutedText),
                      ),
                    ),
                  for (final r in rows)
                    Padding(
                      key: ValueKey('result-${r['user_id']}'),
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 28,
                            child: Text(
                              '${asInt(r['rank']) ?? ''}',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: colors.mutedText,
                                fontFeatures: tabularFigures,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              asStr(r['full_name']) ??
                                  asStr(r['username']) ??
                                  '#${r['user_id']}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            l.historyCount(asInt(r['records']) ?? 0),
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.mutedText,
                            ),
                          ),
                          SizedBox(
                            width: 56,
                            child: Text(
                              signedNumber(asInt(r['total_points']) ?? 0),
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: toneOf(asInt(r['total_points']) ?? 0),
                                fontFeatures: tabularFigures,
                              ),
                            ),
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
