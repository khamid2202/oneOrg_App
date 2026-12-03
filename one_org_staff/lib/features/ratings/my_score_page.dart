import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/staff_context.dart';
import '../../shared/sub_page.dart';
import '../me/presentation/period_bar.dart' show tabularFigures;
import 'ratings.dart';
import 'ratings_page.dart';

/// The user's overall score, their standing, and the points of each kind.
/// Never who rated them, nor who is above or below.
class MyScorePage extends StatefulWidget {
  const MyScorePage({super.key, required this.ctx});
  final StaffContext ctx;

  @override
  State<MyScorePage> createState() => _MyScorePageState();
}

class _MyScorePageState extends State<MyScorePage> {
  late final _api = RatingsApi(widget.ctx.api);
  List<RatingResult>? _results;
  RatingStanding? _standing;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    // The score still shows when the rank can't be told.
    final standing = _api.standing().then<RatingStanding?>(
      (s) => s,
      onError: (_) => null,
    );
    try {
      final results = await _api.results();
      final rank = await standing;
      if (mounted) {
        setState(() {
          _results = results;
          _standing = rank;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final results = _results;
    return SubPage(
      title: l.rtMyScore,
      body: _error != null && results == null
          ? ErrorState(error: _error!, onRetry: _load)
          : results == null
          ? const Center(child: CircularProgressIndicator())
          : results.isEmpty
          ? EmptyState(icon: Icons.emoji_events_rounded, message: l.rtNoScore)
          : RefreshIndicator(onRefresh: _load, child: _score(l, results)),
    );
  }

  Color? _tone(double v) {
    final shown = signedScore(v);
    return shown == '0' ? null : (v > 0 ? ratingGreen : ratingRed);
  }

  Widget _score(AppLocalizations l, List<RatingResult> results) {
    final colors = appColorsOf(context);
    final parts = latestPerKind(results);
    final total = parts.values.fold<double>(0, (sum, r) => sum + r.total);
    // Sizes, so a negative part still shows how much it weighs.
    final weight = parts.values.fold<double>(0, (s, r) => s + r.total.abs());
    final now = DateTime.now();
    final open = parts.values.any((r) => r.cycle.isOpen(now));
    final s = _standing;
    Widget tile(String label, String value) => Expanded(
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11.5, color: colors.mutedText),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    fontFeatures: tabularFigures,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      children: [
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l.rtTotal,
                      style: TextStyle(color: colors.mutedText),
                    ),
                  ),
                  if (open) Tag(l.rtStillOpen, color: ratingGreen),
                ],
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  showScore(total, signed: parts.values.any((r) => r.signed)),
                  key: const ValueKey('total-score'),
                  style: TextStyle(
                    fontSize: 84,
                    height: 1.1,
                    letterSpacing: -2,
                    fontWeight: FontWeight.w900,
                    color: _tone(total),
                    fontFeatures: tabularFigures,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            tile(
              l.rtStanding,
              s == null ? l.rtNotRanked : l.ppRank(s.rank, s.of),
            ),
            const SizedBox(width: 8),
            tile(
              s?.aboveRank == null ? l.rtBehind : l.rtBehindRank(s!.aboveRank!),
              s == null
                  ? '—'
                  : s.aboveGap == null
                  ? l.rtFirst
                  : plainScore(s.aboveGap!),
            ),
            const SizedBox(width: 8),
            tile(
              s?.belowRank == null ? l.rtAhead : l.rtAheadRank(s!.belowRank!),
              s?.belowGap == null ? '—' : plainScore(s!.belowGap!),
            ),
          ],
        ),
        const SizedBox(height: 8),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Column(
            children: [
              for (final kind in RatingKind.values)
                _kindRow(l, kind, parts[kind], weight),
            ],
          ),
        ),
      ],
    );
  }

  Widget _kindRow(
    AppLocalizations l,
    RatingKind kind,
    RatingResult? part,
    double weight,
  ) {
    final colors = appColorsOf(context);
    final (icon, color) = ratingKindLook(kind);
    final share = part == null || weight == 0 ? 0.0 : part.total.abs() / weight;
    return Padding(
      key: ValueKey('kind-${kind.name}'),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          RatingIcon(icon, color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        ratingKindLabel(l, kind),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      '${(share * 100).round()}%',
                      style: TextStyle(fontSize: 12, color: colors.mutedText),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                RatingBar(share: share, greenWhenFull: false),
                if (part != null && part.penalty > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    l.rtPenaltyIncluded(
                      part.penalty,
                      part.missed,
                      part.perPerson,
                    ),
                    style: const TextStyle(fontSize: 12, color: ratingRed),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(
            width: 76,
            child: Text(
              part == null ? '—' : showScore(part.total, signed: part.signed),
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: part == null ? colors.mutedText : _tone(part.total),
                fontFeatures: tabularFigures,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
