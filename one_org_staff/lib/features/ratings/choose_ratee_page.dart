import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/staff_context.dart';
import '../../shared/sub_page.dart';
import '../me/presentation/period_bar.dart' show tabularFigures;
import 'rate_page.dart';
import 'ratings.dart';
import 'ratings_page.dart' show ratingGreen;

/// A round photo, or initials when there is none (or it can't be loaded).
class RateeAvatar extends StatelessWidget {
  const RateeAvatar({super.key, required this.person, required this.radius});
  final Ratee person;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final url = person.pictureUrl;
    final initials = person.name
        .split(' ')
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w.characters.first)
        .join()
        .toUpperCase();
    return CircleAvatar(
      radius: radius,
      backgroundColor: colors.accent.solid.withValues(alpha: 0.16),
      foregroundImage: url == null ? null : NetworkImage(url),
      onForegroundImageError: url == null ? null : (_, _) {},
      child: Text(
        initials,
        style: TextStyle(
          fontSize: radius * 0.7,
          fontWeight: FontWeight.w600,
          color: colors.softText,
        ),
      ),
    );
  }
}

/// Choose who to rate. Rated people drop to the bottom with a tick and can't
/// be opened again (one vote per person).
class ChooseRateePage extends StatefulWidget {
  const ChooseRateePage({
    super.key,
    required this.ctx,
    required this.cycleId,
    required this.title,
  });
  final StaffContext ctx;
  final int cycleId;
  final String title;

  @override
  State<ChooseRateePage> createState() => _ChooseRateePageState();
}

class _ChooseRateePageState extends State<ChooseRateePage> {
  late final _api = RatingsApi(widget.ctx.api);
  RatingCycle? _cycle;
  List<Ratee>? _people;

  /// Rated just now, in case the list can't be reloaded.
  final _rated = <int>{};
  Object? _error;
  String _query = '';
  bool _onlyLeft = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final (cycle, people) = await (
        _api.cycle(widget.cycleId),
        _api.ratees(widget.cycleId),
      ).wait;
      if (mounted) {
        setState(() {
          _cycle = cycle;
          _people = people;
        });
      }
    } on ParallelWaitError catch (e) {
      final errors = e.errors as (AsyncError?, AsyncError?);
      if (mounted) {
        setState(() => _error = (errors.$1 ?? errors.$2)?.error ?? e);
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  bool _done(Ratee p) => p.submitted || _rated.contains(p.id);

  Future<void> _open(Ratee person) async {
    final cycle = _cycle;
    if (cycle == null) return;
    final l = AppLocalizations.of(context);
    if (cycle.questions.isEmpty) return toast(context, l.rtNoQuestions);
    FocusScope.of(context).unfocus();
    final saved = await SubPage.push<bool>(
      context,
      RatePage(ctx: widget.ctx, cycle: cycle, person: person),
    );
    if (!mounted) return;
    if (saved == true) {
      setState(() => _rated.add(person.id));
      toast(context, l.rtSaved(person.name));
    }
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final people = _people;
    if (people == null) {
      return SubPage(
        title: widget.title,
        body: _error != null
            ? ErrorState(error: _error!, onRetry: _load)
            : const Center(child: CircularProgressIndicator()),
      );
    }
    final q = _query.trim().toLowerCase();
    final shown = [
      for (final p in people)
        if ((!_onlyLeft || !_done(p)) && p.name.toLowerCase().contains(q)) p,
    ];
    final visible = [...shown.where((p) => !_done(p)), ...shown.where(_done)];
    return SubPage(
      title: widget.title,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Center(
            child: Text(
              '${people.where(_done).length}/${people.length}',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontFeatures: tabularFigures,
              ),
            ),
          ),
        ),
      ],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: l.search,
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    ),
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(l.rtNotRated),
                  selected: _onlyLeft,
                  onSelected: (v) => setState(() => _onlyLeft = v),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _load,
              child: visible.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(32),
                          child: Text(
                            people.isEmpty
                                ? l.rtNobody
                                : _onlyLeft && q.isEmpty
                                ? l.rtRatedEveryone
                                : l.rtNothingMatches,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: colors.mutedText),
                          ),
                        ),
                      ],
                    )
                  : GridView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 130,
                            mainAxisExtent: 118,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                          ),
                      itemCount: visible.length,
                      itemBuilder: (_, i) => _tile(visible[i]),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(Ratee person) {
    final done = _done(person);
    return Opacity(
      key: ValueKey('ratee-${person.id}'),
      opacity: done ? 0.6 : 1,
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(6, 10, 6, 6),
        onTap: done ? null : () => _open(person),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              Badge(
                isLabelVisible: done,
                backgroundColor: ratingGreen,
                label: const Icon(
                  Icons.check_rounded,
                  size: 11,
                  color: Colors.white,
                ),
                child: RateeAvatar(person: person, radius: 26),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Text(
                  person.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
