import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/domain/auth_repository.dart';
import '../domain/my_records.dart';
import 'period_bar.dart';
import 'package:one_org_staff/shared/app_toast.dart';

/// Points awarded to or deducted from the signed-in person. Scores start over
/// each point period: with periods the top is a card per period (oldest on
/// the left, opening on the current one) to swipe through, and the history
/// follows the period on the card. On the current period the bar narrows it
/// (This term / This month / Last 30 days); an earlier one shows its whole
/// term. Without periods the balance is all-time.
class MyPointsPage extends StatefulWidget {
  const MyPointsPage({
    super.key,
    required this.repository,
    required this.userId,
    this.loadNames,
    this.bottomInset = 0,
  });

  final MyRepository repository;
  final int userId;

  /// Staff id → name, for who awarded what. Optional: rows just leave it out.
  final Future<Map<int, String>> Function()? loadNames;
  final double bottomInset;

  @override
  State<MyPointsPage> createState() => _MyPointsPageState();
}

class _MyPointsPageState extends State<MyPointsPage> {
  List<PointRecord>? _records;
  bool _failed = false;
  Map<int, String> _names = const {};
  PeriodSelection _period = const PeriodSelection();
  int? _category;

  /// Newest first; empty without periods (or on an older server).
  List<PeriodScore> _scores = const [];

  /// The period on the card; null means the current (or newest) one.
  int? _selectedId;
  PageController? _pager;

  /// Oldest → newest, so earlier periods are a swipe to the right.
  List<PeriodScore> get _slides => _scores.reversed.toList();

  int get _slideIndex {
    final slides = _slides;
    final picked = slides.indexWhere((s) => s.period.id == _selectedId);
    if (picked >= 0) return picked;
    final current = slides.indexWhere((s) => s.period.current);
    return current >= 0 ? current : slides.length - 1;
  }

  @override
  void dispose() {
    _pager?.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _load();
    _loadNames();
    _loadPeriods();
  }

  Future<void> _request() async {
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => RequestPointsSheet(repository: widget.repository),
    );
    if (sent == true && mounted) {
      showToast(
        context,
        AppLocalizations.of(context).pointsRequestSent,
        kind: ToastKind.success,
      );
      _load();
    }
  }

  Future<void> _loadPeriods() async {
    try {
      final scores = await widget.repository.getPointHistory(widget.userId);
      if (!mounted) return;
      setState(() => _scores = scores);
      final index = _slideIndex;
      final pager = _pager;
      if (pager == null) {
        setState(() => _pager = PageController(initialPage: index));
      } else if (pager.hasClients && pager.page?.round() != index) {
        pager.jumpToPage(index);
      }
    } catch (_) {
      // Falls back to the all-time balance.
    }
  }

  /// A swipe shows that period whole; the bar narrows it from there.
  void _pickSlide(int index) {
    final slides = _slides;
    if (index < 0 || index >= slides.length) return;
    setState(() {
      _selectedId = slides[index].period.id;
      _period = const PeriodSelection();
    });
  }

  /// The bar's window, kept inside [term] when there is one: "All" is the
  /// whole term and the other presets start no earlier than it.
  DateWindow? _windowIn(PointPeriod? term) {
    final now = DateTime.now();
    final preset = _period.preset;
    if (term == null || preset == null) return _period.window(now);
    if (preset == PeriodPreset.all) {
      return DateWindow(from: term.dateFrom, to: term.dateTo);
    }
    final w = windowOf(preset, now);
    final from = w?.from;
    return DateWindow(
      from: from == null || from.compareTo(term.dateFrom) < 0
          ? term.dateFrom
          : from,
      to: w?.to,
    );
  }

  /// A pull keeps what's on screen; only a first load that fails shows retry.
  Future<void> _load() async {
    setState(() => _failed = false);
    if (_records != null) unawaited(_loadPeriods());
    try {
      final records = await widget.repository.getPoints(widget.userId);
      if (mounted) setState(() => _records = newestPointsFirst(records));
    } catch (_) {
      if (!mounted) return;
      if (_records == null) {
        setState(() => _failed = true);
      } else {
        showToast(
          context,
          AppLocalizations.of(context).pointsRefreshFailed,
          kind: ToastKind.error,
        );
      }
    }
  }

  Future<void> _loadNames() async {
    try {
      final names = await widget.loadNames?.call();
      if (mounted && names != null) setState(() => _names = names);
    } catch (_) {
      // Rows simply don't say who.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final records = _records;
    final categories = <int, String>{
      for (final record in records ?? const <PointRecord>[])
        if (record.categoryId != null && record.categoryName != null)
          record.categoryId!: record.categoryName!,
    };
    final slides = _slides;
    final selected = slides.isEmpty ? null : slides[_slideIndex];
    final term = selected?.period;
    final pastTerm = term != null && !term.current;
    final window = _windowIn(term);
    final visible = (records ?? const <PointRecord>[])
        .where(
          (r) =>
              (window == null || window.contains(r.date)) &&
              (_category == null || r.categoryId == _category),
        )
        .toList();
    final narrowed = _period.preset != PeriodPreset.all || _category != null;
    final balance = pointsTotal(records ?? const []);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.myPoints,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: _request,
                icon: const Icon(Icons.send_rounded, size: 16),
                label: Text(l.requestPoints),
              ),
              if (slides.isEmpty) ...[
                const Icon(
                  Icons.emoji_events_rounded,
                  size: 20,
                  color: Color(0xFFF59E0B),
                ),
                const SizedBox(width: 6),
                Text(
                  records == null ? '…' : signedNumber(balance, plus: false),
                  key: const ValueKey('points-balance'),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: balance < 0 ? negativeRed : null,
                    fontFeatures: tabularFigures,
                  ),
                ),
              ],
            ],
          ),
          if (slides.isNotEmpty && _pager != null) ...[
            const SizedBox(height: 6),
            _PeriodCarousel(
              controller: _pager!,
              slides: slides,
              index: _slideIndex,
              allTime: records == null ? null : balance,
              onChanged: _pickSlide,
            ),
          ],
          const SizedBox(height: 6),
          PeriodBar(
            value: _period,
            presets: term == null
                ? const [
                    PeriodPreset.all,
                    PeriodPreset.month,
                    PeriodPreset.last30,
                  ]
                : pastTerm
                ? const [PeriodPreset.all]
                : const [
                    PeriodPreset.all,
                    PeriodPreset.month,
                    PeriodPreset.last30,
                  ],
            labels: term == null
                ? const {}
                : {PeriodPreset.all: pastTerm ? l.ppWholeTerm : l.ppThisTerm},
            onChanged: (next) => setState(() => _period = next),
            onReset: () => setState(() => _category = null),
            extraActive: _category != null,
            extra: categories.isEmpty
                ? null
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        PillChip(
                          label: l.allCategories,
                          selected: _category == null,
                          onTap: () => setState(() => _category = null),
                        ),
                        for (final entry in categories.entries)
                          PillChip(
                            label: entry.value,
                            selected: _category == entry.key,
                            onTap: () => setState(() => _category = entry.key),
                          ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  l.historyCount(visible.length),
                  style: TextStyle(fontSize: 12, color: colors.mutedText),
                ),
              ),
              if (narrowed && records != null)
                Text(
                  l.inThisPeriod(signedNumber(pointsTotal(visible))),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: toneOf(pointsTotal(visible)),
                  ),
                ),
            ],
          ),
          Expanded(
            child: _failed && records == null
                ? RetryBanner(onRetry: _load)
                : records == null
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _load,
                    child: _history(context, l, records, visible),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _history(
    BuildContext context,
    AppLocalizations l,
    List<PointRecord> records,
    List<PointRecord> visible,
  ) {
    final colors = appColorsOf(context);
    const physics = AlwaysScrollableScrollPhysics();
    if (visible.isEmpty) {
      return CustomScrollView(
        physics: physics,
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: EdgeInsets.only(bottom: widget.bottomInset),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.emoji_events_outlined,
                      size: 32,
                      color: colors.mutedText,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      records.isEmpty ? l.noPointsYet : l.nothingInPeriod,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.mutedText),
                    ),
                    if (records.isNotEmpty)
                      Text(
                        l.pointsWiderPeriod,
                        style: TextStyle(fontSize: 12, color: colors.mutedText),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    // Grouped by the month the points count for, each with its own net.
    final locale = Localizations.localeOf(context).toString();
    final months = <String, List<PointRecord>>{};
    for (final record in visible) {
      final month = record.date.length >= 7 ? record.date.substring(0, 7) : '';
      months.putIfAbsent(month, () => []).add(record);
    }
    final rows = <Widget>[
      for (final entry in months.entries) ...[
        _monthHeader(context, locale, entry.key, entry.value),
        for (var i = 0; i < entry.value.length; i++) ...[
          if (i > 0)
            Divider(height: 1, color: colors.line.withValues(alpha: 0.5)),
          _row(context, l, locale, entry.value[i]),
        ],
      ],
    ];
    return ListView(
      physics: physics,
      padding: EdgeInsets.only(bottom: widget.bottomInset + 8),
      children: rows,
    );
  }

  Widget _monthHeader(
    BuildContext context,
    String locale,
    String month,
    List<PointRecord> records,
  ) {
    final colors = appColorsOf(context);
    final day = DateTime.tryParse('$month-01');
    final total = pointsTotal(records);
    final style = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.6,
      color: colors.mutedText,
    );
    return Padding(
      key: ValueKey('points-month-$month'),
      padding: const EdgeInsets.only(top: 10, bottom: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              day == null
                  ? '—'
                  : DateFormat.yMMMM(locale).format(day).toUpperCase(),
              style: style,
            ),
          ),
          Text(
            signedNumber(total),
            style: style.copyWith(
              color: toneOf(total) ?? colors.mutedText,
              fontFeatures: tabularFigures,
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    AppLocalizations l,
    String locale,
    PointRecord record,
  ) {
    final colors = appColorsOf(context);
    final when = record.createdAt != null
        ? DateFormat('d MMM, HH:mm', locale).format(record.createdAt!)
        : record.date;
    final countsFor = DateTime.tryParse(record.date);
    final by = record.createdBy == null ? null : _names[record.createdBy];
    return Padding(
      key: ValueKey('point-${record.id}'),
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 52,
            child: Text(
              signedNumber(record.points),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                // Not counted (yet): greyed out.
                color: record.counts ? toneOf(record.points) : colors.mutedText,
                decoration: record.rejected ? TextDecoration.lineThrough : null,
                fontFeatures: tabularFigures,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (record.pending || record.rejected || record.selfReported)
                  _StatusBadge(record: record),
                if (record.note != null || record.categoryName != null)
                  Text(
                    record.note ?? record.categoryName!,
                    style: const TextStyle(fontSize: 14),
                  ),
                Text(
                  [
                    if (record.backdated && countsFor != null)
                      l.pointsFor(
                        DateFormat('d MMM', locale).format(countsFor),
                      ),
                    when,
                    if (record.note != null && record.categoryName != null)
                      record.categoryName!,
                    ?by,
                    if (record.edited) l.pointsEdited,
                  ].join(' · '),
                  style: TextStyle(fontSize: 12, color: colors.mutedText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One card per period, swiped sideways, with dots under it: the period's
/// name, score and rank, its dates (or "Until" on the current one) and the
/// all-time total on the current one.
class _PeriodCarousel extends StatelessWidget {
  const _PeriodCarousel({
    required this.controller,
    required this.slides,
    required this.index,
    required this.onChanged,
    this.allTime,
  });

  final PageController controller;
  final List<PeriodScore> slides;
  final int index;
  final ValueChanged<int> onChanged;
  final int? allTime;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final locale = Localizations.localeOf(context).toString();
    String day(String iso) {
      final d = DateTime.tryParse(iso);
      return d == null ? iso : DateFormat('d MMM yyyy', locale).format(d);
    }

    return Container(
      decoration: BoxDecoration(
        color: colors.softBg,
        borderRadius: BorderRadius.circular(18),
      ),
      padding: const EdgeInsets.only(top: 10, bottom: 8),
      child: Column(
        children: [
          SizedBox(
            height: 86,
            child: PageView.builder(
              key: const ValueKey('period-carousel'),
              controller: controller,
              itemCount: slides.length,
              onPageChanged: onChanged,
              itemBuilder: (context, i) {
                final s = slides[i];
                final p = s.period;
                final muted = TextStyle(fontSize: 12, color: colors.mutedText);
                return Column(
                  key: ValueKey('period-slide-${p.id}'),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (p.closed) ...[
                          Icon(
                            Icons.lock_rounded,
                            size: 11,
                            color: colors.mutedText,
                          ),
                          const SizedBox(width: 3),
                        ],
                        Flexible(
                          child: Text(
                            l.ppPeriodPoints(p.name).toUpperCase(),
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              color: colors.mutedText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      signedNumber(s.total),
                      style: TextStyle(
                        fontSize: 32,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: s.total < 0 ? negativeRed : null,
                        fontFeatures: tabularFigures,
                      ),
                    ),
                    Text(
                      [
                        if (s.rank != null) l.ppRank(s.rank!, s.outOf),
                        p.current
                            ? l.ppUntil(day(p.dateTo))
                            : '${day(p.dateFrom)} – ${day(p.dateTo)}',
                        if (p.current && allTime != null)
                          l.ppAllTime(signedNumber(allTime!)),
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                  ],
                );
              },
            ),
          ),
          if (slides.length > 1) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < slides.length; i++)
                  GestureDetector(
                    onTap: () => controller.animateToPage(
                      i,
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                    ),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: i == index ? 18 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: i == index
                              ? colors.accent.solid
                              : colors.mutedText.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// A self-report's state: waiting, rejected, or approved.
class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.record});

  final PointRecord record;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (icon, text, color) = record.pending
        ? (Icons.schedule_rounded, l.pointsPending, const Color(0xFFB45309))
        : record.rejected
        ? (Icons.block_rounded, l.pointsRejected, const Color(0xFFB91C1C))
        : (
            Icons.check_circle_outline_rounded,
            l.pointsApproved,
            const Color(0xFF047857),
          );
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 3),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Report points about yourself. Saved as pending until someone who can
/// mark you approves it on Staff Points; until then it doesn't count.
class RequestPointsSheet extends StatefulWidget {
  const RequestPointsSheet({super.key, required this.repository});

  final MyRepository repository;

  @override
  State<RequestPointsSheet> createState() => _RequestPointsSheetState();
}

class _RequestPointsSheetState extends State<RequestPointsSheet> {
  static const _presets = [1, 2, 5, 10];
  static const _maxPoints = 100000;
  final _amount = TextEditingController();
  final _note = TextEditingController();
  int _sign = 1;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _amount.addListener(() => setState(() {}));
    _note.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  int? get _points {
    final n = int.tryParse(_amount.text);
    return n == null || n < 1 || n > _maxPoints ? null : n;
  }

  bool get _valid => _points != null && _note.text.trim().isNotEmpty;

  Future<void> _send() async {
    setState(() => _saving = true);
    try {
      await widget.repository.requestPoints(
        points: _sign * _points!,
        note: _note.text.trim(),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      showToast(
        context,
        error is AuthFailure
            ? error.message
            : AppLocalizations.of(context).loadFailed,
        kind: ToastKind.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final negative = _sign < 0;
    final tone = negative ? negativeRed : const Color(0xFF047857);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.requestPoints,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0x1FF59E0B),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: Color(0xFFB45309),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.pointsRequestHint,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF92400E),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SegmentedButton<int>(
            segments: [
              ButtonSegment(
                value: 1,
                icon: const Icon(Icons.add_circle_outline_rounded),
                label: Text(l.positive),
              ),
              ButtonSegment(
                value: -1,
                icon: const Icon(Icons.remove_circle_outline_rounded),
                label: Text(l.negative),
              ),
            ],
            selected: {_sign},
            onSelectionChanged: (value) => setState(() => _sign = value.first),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('request-amount'),
            controller: _amount,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              hintText: l.pointsShort,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: [
              for (final value in _presets)
                ChoiceChip(
                  label: Text('${negative ? '−' : '+'}$value'),
                  selected: _amount.text == '$value',
                  selectedColor: tone.withValues(alpha: 0.15),
                  onSelected: (_) => _amount.text = '$value',
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('request-note'),
            controller: _note,
            minLines: 2,
            maxLines: 4,
            maxLength: 1000,
            decoration: InputDecoration(
              hintText: l.pointsReason,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: negative ? negativeRed : null,
            ),
            onPressed: _saving || !_valid ? null : _send,
            icon: _saving
                ? const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send_rounded),
            label: Text(l.sendRequest),
          ),
        ],
      ),
    );
  }
}
