import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/staff_context.dart';
import '../../shared/sub_page.dart';
import '../me/presentation/period_bar.dart' show tabularFigures;
import 'choose_ratee_page.dart';
import 'my_score_page.dart';
import 'ratings.dart';

const ratingGreen = Color(0xFF059669);
const ratingRed = Color(0xFFE11D48);

String ratingKindLabel(AppLocalizations l, RatingKind kind) => switch (kind) {
  RatingKind.colleague => l.rtColleague,
  RatingKind.student => l.rtStudent,
  RatingKind.authority => l.rtAuthority,
};

(IconData, Color) ratingKindLook(RatingKind kind) => switch (kind) {
  RatingKind.colleague => (Icons.groups_rounded, ratingGreen),
  RatingKind.student => (Icons.school_rounded, const Color(0xFFD97706)),
  RatingKind.authority => (
    Icons.workspace_premium_rounded,
    const Color(0xFF7C3AED),
  ),
};

/// A tinted square with an icon.
class RatingIcon extends StatelessWidget {
  const RatingIcon(this.icon, this.color, {super.key, this.size = 36});
  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(11),
    ),
    child: Icon(icon, size: size * 0.52, color: color),
  );
}

/// How many people of a cycle are rated.
typedef RatingProgress = ({int done, int total});

/// Ratings hub: a countdown per open cycle, then My score and one card per
/// kind the user rates in. Cycles and categories are managed on the web.
class RatingsPage extends StatefulWidget {
  const RatingsPage({super.key, required this.ctx});
  final StaffContext ctx;

  @override
  State<RatingsPage> createState() => _RatingsPageState();
}

class _RatingsPageState extends State<RatingsPage> {
  late final _api = RatingsApi(widget.ctx.api);
  List<RatingCycle>? _cycles;
  Map<int, RatingProgress> _progress = const {};
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final cycles = await _api.cycles();
      final progress = <int, RatingProgress>{};
      if (mounted) setState(() => _cycles = cycles);
      await Future.wait([
        for (final c in cycles)
          // Student cycles count per class.
          if (c.kind != null && c.kind != RatingKind.student)
            () async {
              try {
                final people = await _api.ratees(c.id);
                progress[c.id] = (
                  done: people.where((p) => p.submitted).length,
                  total: people.length,
                );
              } catch (_) {
                // The cycle still opens without its progress.
              }
            }(),
      ]);
      if (mounted) setState(() => _progress = progress);
    } catch (e) {
      if (!mounted) return;
      if (_cycles != null) {
        toast(context, errorText(e, AppLocalizations.of(context).loadFailed));
      }
      setState(() => _error = e);
    }
  }

  Future<void> _open(RatingCycle cycle) async {
    await SubPage.push(
      context,
      ChooseRateePage(ctx: widget.ctx, cycleId: cycle.id, title: cycle.title),
    );
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final cycles = _cycles;
    if (cycles == null) {
      return SubPage(
        title: l.rtTitle,
        body: _error != null
            ? ErrorState(error: _error!, onRetry: _load)
            : const Center(child: CircularProgressIndicator()),
      );
    }
    final kinds = RatingKind.values
        .where((k) => widget.ctx.can(k.rateKey))
        .toList();
    return SubPage(
      title: l.rtTitle,
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
          children: [
            for (final c in cycles)
              if (c.kind != RatingKind.student && kinds.contains(c.kind)) ...[
                RatingCountdown(cycle: c, progress: _progress[c.id]),
                const SizedBox(height: 8),
              ],
            AppCard(
              key: const ValueKey('my-score'),
              onTap: () => SubPage.push(context, MyScorePage(ctx: widget.ctx)),
              child: Row(
                children: [
                  const RatingIcon(
                    Icons.emoji_events_rounded,
                    Color(0xFF0284C7),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l.rtMyScore,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: colors.mutedText),
                ],
              ),
            ),
            for (final kind in kinds)
              // Class voting isn't built (nor on the web).
              if (kind != RatingKind.student)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: _kindCard(kind, [
                    for (final c in cycles)
                      if (c.kind == kind) c,
                  ]),
                ),
            if (kinds.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l.rtRatesNobody,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.mutedText),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _kindCard(RatingKind kind, List<RatingCycle> cycles) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final (icon, color) = ratingKindLook(kind);
    final f = DateFormat('d MMM', Localizations.localeOf(context).toString());
    final name = Text(
      ratingKindLabel(l, kind),
      style: const TextStyle(fontWeight: FontWeight.w600),
    );
    final muted = TextStyle(
      fontSize: 12,
      color: colors.mutedText,
      fontFeatures: tabularFigures,
    );
    if (cycles.isEmpty) {
      return Opacity(
        opacity: 0.6,
        child: AppCard(
          child: Row(
            children: [
              RatingIcon(icon, color),
              const SizedBox(width: 10),
              Expanded(child: name),
              Text(l.rtNoCycle, style: muted),
            ],
          ),
        ),
      );
    }
    return Column(
      children: [
        for (final (i, c) in cycles.indexed)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
            child: AppCard(
              key: ValueKey('cycle-${c.id}'),
              onTap: () => _open(c),
              child: Row(
                children: [
                  RatingIcon(icon, color),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        name,
                        Text(
                          '${c.title} · ${f.format(c.dateFrom)} – ${f.format(c.dateTo)}',
                          overflow: TextOverflow.ellipsis,
                          style: muted,
                        ),
                        if (_progress[c.id] case final p?) ...[
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: RatingBar(
                                  share: p.total == 0 ? 0 : p.done / p.total,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(l.rtProgress(p.done, p.total), style: muted),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.chevron_right_rounded, color: colors.mutedText),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// A thin filled bar, green once full.
class RatingBar extends StatelessWidget {
  const RatingBar({super.key, required this.share, this.greenWhenFull = true});
  final double share;
  final bool greenWhenFull;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: LinearProgressIndicator(
        value: share.clamp(0.0, 1.0).toDouble(),
        minHeight: 5,
        backgroundColor: colors.softBg,
        color: greenWhenFull && share >= 1 ? ratingGreen : colors.accent.solid,
      ),
    );
  }
}

/// A large countdown to the end of a cycle's last day; red in the last 24h.
class RatingCountdown extends StatefulWidget {
  const RatingCountdown({super.key, required this.cycle, this.progress});
  final RatingCycle cycle;
  final RatingProgress? progress;

  @override
  State<RatingCountdown> createState() => _RatingCountdownState();
}

class _RatingCountdownState extends State<RatingCountdown> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final c = widget.cycle;
    final seconds = c.closesAt.difference(DateTime.now()).inSeconds;
    final left = seconds < 0 ? 0 : seconds;
    final urgent = left < 86400;
    String two(int n) => '$n'.padLeft(2, '0');
    final parts = [
      ('${left ~/ 86400}', l.rtDays),
      (two(left % 86400 ~/ 3600), l.rtHours),
      (two(left % 3600 ~/ 60), l.rtMinutes),
      (two(left % 60), l.rtSeconds),
    ];
    final strong = Theme.of(context).colorScheme.onSurface;
    return AppCard(
      color: urgent
          ? Color.alphaBlend(ratingRed.withValues(alpha: 0.08), colors.card)
          : null,
      child: Column(
        children: [
          Text(
            left == 0 ? l.rtClosed(c.title) : l.rtClosesIn(c.title),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: urgent ? ratingRed : strong,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final (i, (value, unit)) in parts.indexed) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: urgent
                          ? ratingRed.withValues(alpha: 0.12)
                          : colors.softBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Text(
                          value,
                          style: TextStyle(
                            fontSize: 34,
                            height: 1,
                            fontWeight: FontWeight.w900,
                            color: urgent ? ratingRed : strong,
                            fontFeatures: tabularFigures,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          unit,
                          style: TextStyle(
                            fontSize: 11,
                            color: urgent ? ratingRed : colors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          ?_penalty(l),
        ],
      ),
    );
  }

  /// What the user would lose for the people still not rated.
  Widget? _penalty(AppLocalizations l) {
    final c = widget.cycle;
    final p = widget.progress;
    if (c.kind != RatingKind.colleague || c.missedPenalty <= 0 || p == null) {
      return null;
    }
    final left = p.total - p.done;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        left <= 0
            ? l.rtAllRated
            : l.rtPenaltyWarning(left, c.missedPenalty, left * c.missedPenalty),
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: left <= 0 ? ratingGreen : ratingRed,
        ),
      ),
    );
  }
}
