import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/api_client.dart';
import '../../shared/app_toast.dart';
import '../../shared/staff_context.dart';
import '../../shared/sub_page.dart';
import '../me/domain/my_records.dart';
import '../me/presentation/my_points_page.dart';
import '../me/presentation/period_bar.dart' show signedNumber, toneOf;
import 'point_periods_page.dart';

enum _Period { all, today, week, month }

/// A preset's days as `(from, to)`; `null` = unbounded ("All").
(String, String)? _presetDays(_Period p) {
  final n = DateTime.now();
  return switch (p) {
    _Period.all => null,
    _Period.today => (isoDay(n), isoDay(n)),
    _Period.week => (
      isoDay(DateTime(n.year, n.month, n.day - (n.weekday - 1))),
      isoDay(DateTime(n.year, n.month, n.day - (n.weekday - 1) + 6)),
    ),
    _Period.month => (
      isoDay(DateTime(n.year, n.month, 1)),
      isoDay(DateTime(n.year, n.month + 1, 0)),
    ),
  };
}

/// The preset's days cut down to the point period (`null` term = all time).
/// `null` back means they don't overlap, so the chip hides.
(String, String)? _clamp(_Period p, PointPeriod? term) {
  final days = _presetDays(p);
  if (term == null) return days ?? ('', '');
  if (days == null) return (term.dateFrom, term.dateTo);
  final from = days.$1.compareTo(term.dateFrom) < 0 ? term.dateFrom : days.$1;
  final to = days.$2.compareTo(term.dateTo) > 0 ? term.dateTo : days.$2;
  return from.compareTo(to) <= 0 ? (from, to) : null;
}

/// Everyone's points: totals per staff member for a period, and awarding or
/// deducting — the guarded counterpart of My Points (`user_points.*`).
class StaffPointsPage extends StatefulWidget {
  const StaffPointsPage({super.key, required this.ctx, required this.me});
  final StaffContext ctx;
  final MyRepository? me;

  @override
  State<StaffPointsPage> createState() => _StaffPointsPageState();
}

class _StaffPointsPageState extends State<StaffPointsPage> {
  /// Narrows [_point]: "All" is the whole period.
  _Period _period = _Period.month;

  /// The point period the chips filter inside (`null` = all time); the page
  /// opens on the current one, since scores start over each period.
  PointPeriod? _point;
  List<PointPeriod> _points = const [];
  bool _touched = false;
  List<Map<String, dynamic>>? _records;
  List<Map<String, dynamic>> _staff = const [];
  String _search = '';
  bool _teachersOnly = false;
  Object? _error;
  int _req = 0;

  /// Self-reports waiting for review; only approved points are in [_records].
  List<Map<String, dynamic>> _pending = const [];

  StaffContext get ctx => widget.ctx;

  @override
  void initState() {
    super.initState();
    _load();
    _loadPeriods();
    ctx.staff().then((s) {
      if (mounted) setState(() => _staff = s);
    });
  }

  /// A server without point periods just keeps the presets.
  Future<void> _loadPeriods() async {
    try {
      final periods = await loadPointPeriods(ctx.api);
      if (!mounted) return;
      setState(() {
        _points = periods;
        final picked = _point;
        if (picked != null) {
          _point = periods.where((p) => p.id == picked.id).firstOrNull;
        }
      });
      final current = periods.where((p) => p.current).firstOrNull;
      if (!_touched && current != null && _point == null) {
        _pickTerm(current);
      }
    } catch (_) {}
  }

  /// A new period starts the chips over on its whole term.
  void _pickTerm(PointPeriod? term) {
    setState(() {
      _point = term;
      _period = _Period.all;
    });
    _load();
  }

  void _pickPreset(_Period p) {
    setState(() => _period = p);
    _load();
  }

  Map<String, Object?> get _query {
    final days = _clamp(_period, _point) ?? _clamp(_Period.all, _point);
    if (days == null || days.$1.isEmpty) return const {};
    return {'date_from': days.$1, 'date_to': days.$2};
  }

  Future<void> _choosePeriod() async {
    final l = AppLocalizations.of(context);
    final picked = await showModalBottomSheet<(PointPeriod?,)>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final p in _points)
              ListTile(
                title: Text(p.current ? '${p.name} · ${l.ppCurrent}' : p.name),
                subtitle: Text(periodRange(sheet, p)),
                trailing: _point?.id == p.id
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () => Navigator.pop(sheet, (p,)),
              ),
            ListTile(
              title: Text(l.laAllTime),
              trailing: _point == null ? const Icon(Icons.check_rounded) : null,
              onTap: () => Navigator.pop(sheet, (null,)),
            ),
          ],
        ),
      ),
    );
    if (picked == null) return;
    _touched = true;
    _pickTerm(picked.$1);
  }

  Future<void> _loadPending() async {
    try {
      final rows = await ctx.api.all(
        '/user-points',
        {'status': 'pending'},
        100,
        10,
      );
      if (mounted) setState(() => _pending = rows);
    } catch (_) {
      // An older server without self-reports: nothing to review.
    }
  }

  Future<void> _openPending() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _PendingSheet(
        ctx: ctx,
        records: _pending,
        canReview: ctx.can('user_points.update'),
      ),
    );
    if (!mounted) return;
    _loadPending();
    _load();
  }

  Future<void> _load() async {
    final id = ++_req;
    unawaited(_loadPending());
    setState(() => _error = null);
    try {
      final rows = await ctx.api.all('/user-points', _query, 100, 50);
      if (mounted && id == _req) setState(() => _records = rows);
    } catch (e) {
      if (mounted && id == _req) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final totals = <int, int>{};
    final counts = <int, int>{};
    for (final r in _records ?? const <Map<String, dynamic>>[]) {
      final id = asInt(r['user_id']) ?? asInt((r['user'] as Map?)?['id']);
      if (id == null) continue;
      totals[id] = (totals[id] ?? 0) + (asDouble(r['points'])?.round() ?? 0);
      counts[id] = (counts[id] ?? 0) + 1;
    }
    final users = <int, Map<String, dynamic>>{
      for (final u in _staff)
        if (asInt(u['id']) != null &&
            (u['status'] == null || u['status'] == 'active'))
          asInt(u['id'])!: u,
    };
    for (final r in _records ?? const <Map<String, dynamic>>[]) {
      final id = asInt(r['user_id']);
      if (id != null && !users.containsKey(id)) {
        users[id] = {
          'id': id,
          'full_name':
              asStr(r['user_name']) ??
              asStr((r['user'] as Map?)?['full_name']) ??
              '#$id',
        };
      }
    }
    final term = _search.trim().toLowerCase();
    final list =
        users.values
            .where(
              (u) =>
                  (term.isEmpty ||
                      personName(u).toLowerCase().contains(term)) &&
                  (!_teachersOnly || userRoles(u).contains('teacher')),
            )
            .toList()
          ..sort((a, b) {
            final c = (totals[asInt(b['id'])] ?? 0).compareTo(
              totals[asInt(a['id'])] ?? 0,
            );
            return c != 0 ? c : personName(a).compareTo(personName(b));
          });
    final net = totals.values.fold<int>(0, (s, v) => s + v);

    // Chips with no days inside the period (e.g. "Today" in a past term) hide.
    final presets = [
      for (final (p, label) in [
        (_Period.all, _point != null ? l.ppWholeTerm : l.all),
        (_Period.today, l.today),
        (_Period.week, l.spThisWeek),
        (_Period.month, l.laThisMonth),
      ])
        if (_clamp(p, _point) != null) (p, label),
    ];
    return SubPage(
      title: l.staffPoints,
      actions: [
        if (_pending.isNotEmpty)
          IconButton(
            key: const Key('pending-points'),
            tooltip: l.selfReported,
            onPressed: _openPending,
            icon: Badge.count(
              count: _pending.length,
              child: const Icon(Icons.inbox_rounded),
            ),
          ),
        IconButton(
          tooltip: l.ppTitle,
          icon: const Icon(Icons.date_range_rounded),
          onPressed: () async {
            await SubPage.push(context, PointPeriodsPage(ctx: ctx));
            _loadPeriods();
            _load();
          },
        ),
      ],
      floatingActionButton: ctx.can('user_points.create')
          ? FloatingActionButton.extended(
              onPressed: () => _award(null),
              icon: const Icon(Icons.add_rounded),
              label: Text(l.spAward),
            )
          : null,
      body: _error != null && _records == null
          ? ErrorState(error: _error!, onRetry: _load)
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
                children: [
                  Wrap(
                    spacing: 6,
                    children: [
                      if (_points.isNotEmpty)
                        ActionChip(
                          key: const Key('point-period-picker'),
                          avatar: const Icon(
                            Icons.date_range_rounded,
                            size: 18,
                          ),
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(_point?.name ?? l.laAllTime),
                              const Icon(
                                Icons.arrow_drop_down_rounded,
                                size: 18,
                              ),
                            ],
                          ),
                          onPressed: _choosePeriod,
                        ),
                      for (final (p, label) in presets)
                        ChoiceChip(
                          label: Text(label),
                          selected: _period == p,
                          onSelected: (_) {
                            _touched = true;
                            _pickPreset(p);
                          },
                        ),
                      FilterChip(
                        label: Text(l.deptTeachers),
                        selected: _teachersOnly,
                        onSelected: (v) => setState(() => _teachersOnly = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    decoration: InputDecoration(
                      isDense: true,
                      prefixIcon: const Icon(Icons.search_rounded),
                      hintText: l.search,
                    ),
                    onChanged: (v) => setState(() => _search = v),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      '${l.historyCount(_records?.length ?? 0)} · ${signedNumber(net)}',
                      style: TextStyle(fontSize: 12, color: colors.mutedText),
                    ),
                  ),
                  if (_records == null)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  for (final u in list)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      leading: CircleAvatar(
                        backgroundColor: colors.avatarPlaceholder,
                        backgroundImage: asStr(u['picture_url']) == null
                            ? null
                            : NetworkImage(asStr(u['picture_url'])!),
                        child: asStr(u['picture_url']) == null
                            ? Text(
                                personName(u).isEmpty ? '?' : personName(u)[0],
                                style: TextStyle(color: colors.softText),
                              )
                            : null,
                      ),
                      title: Text(personName(u)),
                      subtitle: Text(
                        l.historyCount(counts[asInt(u['id'])] ?? 0),
                      ),
                      trailing: Text(
                        signedNumber(totals[asInt(u['id'])] ?? 0),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: toneOf(totals[asInt(u['id'])] ?? 0),
                        ),
                      ),
                      onTap: () => _openUser(u),
                    ),
                ],
              ),
            ),
    );
  }

  Future<void> _award(Map<String, dynamic>? user) async {
    final saved = await SubPage.push<bool>(
      context,
      PointsFormPage(ctx: ctx, user: user),
    );
    if (saved == true) _load();
  }

  Future<void> _openUser(Map<String, dynamic> u) async {
    final me = widget.me;
    final id = asInt(u['id'])!;
    if (me == null) return;
    await SubPage.push(
      context,
      _UserPointsPage(
        ctx: ctx,
        me: me,
        user: u,
        userId: id,
        onAward: () => _award(u),
      ),
    );
    _load();
  }
}

class _UserPointsPage extends StatefulWidget {
  const _UserPointsPage({
    required this.ctx,
    required this.me,
    required this.user,
    required this.userId,
    required this.onAward,
  });
  final StaffContext ctx;
  final MyRepository me;
  final Map<String, dynamic> user;
  final int userId;
  final Future<void> Function() onAward;

  @override
  State<_UserPointsPage> createState() => _UserPointsPageState();
}

class _UserPointsPageState extends State<_UserPointsPage> {
  int _version = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SubPage(
      title: personName(widget.user),
      floatingActionButton: widget.ctx.can('user_points.create')
          ? FloatingActionButton.extended(
              onPressed: () async {
                await widget.onAward();
                if (mounted) setState(() => _version++);
              },
              icon: const Icon(Icons.add_rounded),
              label: Text(l.spAward),
            )
          : null,
      body: MyPointsPage(
        key: ValueKey('points-${widget.userId}-$_version'),
        repository: widget.me,
        userId: widget.userId,
        loadNames: () async => {
          for (final u in await widget.ctx.staff())
            if (asInt(u['id']) != null) asInt(u['id'])!: personName(u),
        },
        bottomInset: 80,
      ),
    );
  }
}

/// Award or deduct points for one or more staff members.
class PointsFormPage extends StatefulWidget {
  const PointsFormPage({super.key, required this.ctx, this.user});
  final StaffContext ctx;
  final Map<String, dynamic>? user;

  @override
  State<PointsFormPage> createState() => _PointsFormPageState();
}

class _PointsFormPageState extends State<PointsFormPage> {
  final Set<int> _recipients = {};
  List<Map<String, dynamic>> _staff = const [];
  List<Map<String, dynamic>> _categories = const [];
  int? _category;
  bool _deduct = false;
  final _amount = TextEditingController();
  final _note = TextEditingController();
  DateTime _date = DateTime.now();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final id = asInt(widget.user?['id']);
    if (id != null) _recipients.add(id);
    widget.ctx.staff().then((s) {
      if (mounted) {
        setState(
          () => _staff =
              s
                  .where((u) => u['status'] == null || u['status'] == 'active')
                  .toList()
                ..sort((a, b) => personName(a).compareTo(personName(b))),
        );
      }
    });
    widget.ctx.api
        .get('/point-categories')
        .then((res) {
          if (mounted) {
            setState(
              () => _categories = ApiClient.rows(
                res,
              ).where((c) => c['is_active'] != false).toList(),
            );
          }
        })
        .catchError((_) {});
  }

  Future<void> _pickRecipients() async {
    final l = AppLocalizations.of(context);
    final picked = Set<int>.of(_recipients);
    var term = '';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.85,
          builder: (context, controller) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          isDense: true,
                          prefixIcon: const Icon(Icons.search_rounded),
                          hintText: l.search,
                        ),
                        onChanged: (v) =>
                            setSheet(() => term = v.toLowerCase()),
                      ),
                    ),
                    TextButton(
                      onPressed: () => setSheet(
                        () => picked.addAll([
                          for (final u in _staff)
                            if (userRoles(u).contains('teacher'))
                              asInt(u['id'])!,
                        ]),
                      ),
                      child: Text(l.spAllTeachers),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: controller,
                  children: [
                    for (final u in _staff)
                      if (term.isEmpty ||
                          personName(u).toLowerCase().contains(term))
                        CheckboxListTile(
                          value: picked.contains(asInt(u['id'])),
                          title: Text(personName(u)),
                          onChanged: (v) => setSheet(
                            () => v == true
                                ? picked.add(asInt(u['id'])!)
                                : picked.remove(asInt(u['id'])),
                          ),
                        ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('${l.save} (${picked.length})'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    setState(
      () => _recipients
        ..clear()
        ..addAll(picked),
    );
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final amount = int.tryParse(_amount.text.trim());
    if (_recipients.isEmpty) return toast(context, l.spChooseRecipients);
    if (amount == null || amount <= 0) return toast(context, l.laPointsWhole);
    if (_note.text.trim().isEmpty) return toast(context, l.spNoteRequired);
    setState(() => _saving = true);
    var failed = 0;
    for (final id in _recipients) {
      try {
        await widget.ctx.api.post('/user-points', {
          'user_id': id,
          'points': (_deduct ? -1 : 1) * amount,
          'note': _note.text.trim(),
          'date': isoDay(_date),
          'category_id': ?_category,
        });
      } catch (_) {
        failed++;
      }
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (failed == 0) {
      toast(context, l.spSaved(_recipients.length));
      Navigator.pop(context, true);
    } else {
      toast(context, l.spSomeFailed(failed));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final names = {for (final u in _staff) asInt(u['id']): personName(u)};
    return SubPage(
      title: l.spAward,
      actions: [
        TextButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l.save),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(
                value: false,
                label: Text(l.spAwardShort),
                icon: const Icon(Icons.add_rounded),
              ),
              ButtonSegment(
                value: true,
                label: Text(l.spDeduct),
                icon: const Icon(Icons.remove_rounded),
              ),
            ],
            selected: {_deduct},
            onSelectionChanged: (s) => setState(() => _deduct = s.first),
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.people_alt_outlined),
            title: Text(
              _recipients.isEmpty
                  ? l.spChooseRecipients
                  : _recipients
                            .map((id) => names[id] ?? personName(widget.user))
                            .take(3)
                            .join(', ') +
                        (_recipients.length > 3
                            ? ' +${_recipients.length - 3}'
                            : ''),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: _pickRecipients,
          ),
          TextField(
            controller: _amount,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l.laPoints),
          ),
          const SizedBox(height: 12),
          if (_categories.isNotEmpty)
            DropdownButtonFormField<int?>(
              initialValue: _category,
              decoration: InputDecoration(labelText: l.calCategory),
              items: [
                DropdownMenuItem(value: null, child: Text(l.spNoCategory)),
                for (final c in _categories)
                  DropdownMenuItem(
                    value: asInt(c['id']),
                    child: Text(asStr(c['name']) ?? ''),
                  ),
              ],
              onChanged: (v) => setState(() => _category = v),
            ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            decoration: InputDecoration(labelText: l.cashNote),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.event_rounded),
            label: Text(isoDay(_date)),
            onPressed: () async {
              final d = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(2024),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (d != null) setState(() => _date = d);
            },
          ),
        ],
      ),
    );
  }
}

/// Staff self-reports waiting for review. Approving makes them count;
/// rejecting keeps them on the reporter's history as rejected.
class _PendingSheet extends StatefulWidget {
  const _PendingSheet({
    required this.ctx,
    required this.records,
    required this.canReview,
  });

  final StaffContext ctx;
  final List<Map<String, dynamic>> records;
  final bool canReview;

  @override
  State<_PendingSheet> createState() => _PendingSheetState();
}

class _PendingSheetState extends State<_PendingSheet> {
  late List<Map<String, dynamic>> _records = widget.records;
  int? _busy;

  Future<void> _review(Map<String, dynamic> record, String status) async {
    final l = AppLocalizations.of(context);
    final id = asInt(record['id']);
    if (id == null) return;
    setState(() => _busy = id);
    try {
      await widget.ctx.api.patch('/user-points/$id/review', {'status': status});
      if (!mounted) return;
      setState(() {
        _records = [
          for (final r in _records)
            if (asInt(r['id']) != id) r,
        ];
        _busy = null;
      });
      showToast(
        context,
        status == 'approved' ? l.pointsApproved : l.pointsRejected,
        kind: ToastKind.success,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = null);
      showToast(context, errorText(error, l.loadFailed), kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final locale = Localizations.localeOf(context).toString();
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              l.selfReported,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
          if (_records.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                l.nothingPending,
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.mutedText),
              ),
            ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
              children: [
                for (final record in _records)
                  _row(context, l, colors, locale, record),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    AppLocalizations l,
    AppColors colors,
    String locale,
    Map<String, dynamic> record,
  ) {
    final points = asDouble(record['points'])?.round() ?? 0;
    final user = record['user'] is Map
        ? Map<String, dynamic>.from(record['user'] as Map)
        : <String, dynamic>{};
    final name =
        asStr(record['user_name']) ??
        (user.isEmpty ? null : personName(user)) ??
        '#${record['user_id']}';
    final created = DateTime.tryParse('${record['created_at']}')?.toLocal();
    final busy = _busy == asInt(record['id']);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        signedNumber(points),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: toneOf(points),
                        ),
                      ),
                    ],
                  ),
                  if (asStr(record['note']) case final note?)
                    Text(note, style: const TextStyle(fontSize: 14)),
                  if (created != null)
                    Text(
                      DateFormat('d MMM, HH:mm', locale).format(created),
                      style: TextStyle(fontSize: 12, color: colors.mutedText),
                    ),
                ],
              ),
            ),
            if (widget.canReview)
              busy
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: l.approve,
                          onPressed: _busy != null
                              ? null
                              : () => _review(record, 'approved'),
                          icon: const Icon(
                            Icons.check_rounded,
                            color: Color(0xFF047857),
                          ),
                        ),
                        IconButton(
                          tooltip: l.reject,
                          onPressed: _busy != null
                              ? null
                              : () => _review(record, 'rejected'),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Color(0xFFB91C1C),
                          ),
                        ),
                      ],
                    ),
          ],
        ),
      ),
    );
  }
}
