import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/photo_viewer.dart';
import '../../shared/staff_context.dart';
import '../../shared/sub_page.dart';
import '../me/presentation/period_bar.dart' show tabularFigures;
import 'choose_ratee_page.dart' show RateeAvatar;
import 'ratings.dart';
import 'ratings_page.dart' show ratingGreen, ratingRed;

/// What was said to one question. [points] is null for "I don't know": the
/// question is left out of the vote, not scored 0.
typedef _Answer = ({int? points});

/// Rate one person, one question at a time. A score button picks and moves
/// on; the last question submits, and the page pops `true`.
class RatePage extends StatefulWidget {
  const RatePage({
    super.key,
    required this.ctx,
    required this.cycle,
    required this.person,
  });
  final StaffContext ctx;
  final RatingCycle cycle;
  final Ratee person;

  @override
  State<RatePage> createState() => _RatePageState();
}

class _RatePageState extends State<RatePage> {
  final _answers = <int, _Answer>{};
  int _step = 0;
  bool _busy = false;
  Timer? _advance;

  List<RatingQuestion> get _questions => widget.cycle.questions;
  RatingQuestion get _question => _questions[_step];
  bool get _last => _step == _questions.length - 1;

  /// Everything answered or skipped, with at least one score.
  bool get _complete =>
      _questions.every((q) => _answers.containsKey(q.id)) &&
      _answers.values.any((a) => a.points != null);

  @override
  void dispose() {
    _advance?.cancel();
    super.dispose();
  }

  void _go(int step) {
    _advance?.cancel();
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _step = step);
  }

  void _set(int? points) {
    _advance?.cancel();
    setState(() {
      points == null
          ? _answers.remove(_question.id)
          : _answers[_question.id] = (points: points);
    });
  }

  /// Records the choice and moves on a beat later, so it is seen.
  void _pick(int? points) {
    _advance?.cancel();
    setState(() => _answers[_question.id] = (points: points));
    if (_last) return;
    final next = _step + 1;
    _advance = Timer(const Duration(milliseconds: 220), () {
      if (mounted) _go(next);
    });
  }

  Future<void> _submit() async {
    if (_busy || !_complete) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _busy = true);
    try {
      await RatingsApi(widget.ctx.api).submit(
        widget.cycle.id,
        widget.person.id,
        {for (final q in _questions) q.id: ?_answers[q.id]?.points},
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      toast(context, errorText(e, AppLocalizations.of(context).rtSaveFailed));
    }
  }

  Future<void> _leave() async {
    final l = AppLocalizations.of(context);
    final leave = await confirmDialog(
      context,
      title: l.rtLeaveTitle,
      message: l.rtLeaveBody,
      confirmLabel: l.rtLeave,
    );
    if (leave && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final person = widget.person;
    final q = _question;
    final answer = _answers[q.id];
    final skipped = answer != null && answer.points == null;
    final url = person.pictureUrl;
    return PopScope(
      canPop: _step == 0 && _answers.isEmpty && !_busy,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || _busy) return;
        _step > 0 ? _go(_step - 1) : _leave();
      },
      child: SubPage(
        title: widget.cycle.title,
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: url == null
                            ? null
                            : () => showPhotoViewer(
                                context,
                                url: url,
                                name: person.name,
                              ),
                        child: RateeAvatar(person: person, radius: 28),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          person.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      for (final (i, other) in _questions.indexed)
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            // Back to any question; forward only past answered ones.
                            onTap:
                                !_busy &&
                                    (i <= _step ||
                                        _answers.containsKey(
                                          _questions[i - 1].id,
                                        ))
                                ? () => _go(i)
                                : null,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                                vertical: 8,
                              ),
                              child: Container(
                                height: 5,
                                decoration: BoxDecoration(
                                  color: i == _step
                                      ? colors.accent.solid
                                      : _answers[other.id] == null
                                      ? colors.line
                                      : _answers[other.id]!.points == null
                                      ? colors.mutedText
                                      : colors.accent.solid.withValues(
                                          alpha: 0.45,
                                        ),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  Text(
                    l.rtQuestionOf(_step + 1, _questions.length),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: colors.mutedText),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    q.text,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      height: 1.3,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AbsorbPointer(
                    absorbing: _busy,
                    child: _ScorePicker(
                      key: ValueKey('score-${q.id}-$skipped'),
                      question: q,
                      value: answer?.points,
                      onChanged: _set,
                      onPick: _pick,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
              child: Row(
                children: [
                  if (_step > 0)
                    IconButton.outlined(
                      tooltip: l.back,
                      onPressed: _busy ? null : () => _go(_step - 1),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: skipped
                        ? FilledButton.tonal(
                            onPressed: _busy ? null : () => _pick(null),
                            child: Text(l.rtDontKnow),
                          )
                        : OutlinedButton(
                            onPressed: _busy ? null : () => _pick(null),
                            child: Text(l.rtDontKnow),
                          ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      key: const ValueKey('rate-next'),
                      onPressed: _busy || (_last ? !_complete : answer == null)
                          ? null
                          : _last
                          ? _submit
                          : () => _go(_step + 1),
                      child: _busy
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(_last ? l.rtSubmit : l.next),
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

Color? _tone(int? value) => value == null || value == 0
    ? null
    : value > 0
    ? ratingGreen
    : ratingRed;

/// Set points are big buttons; without them, a slider with − / +. Either way
/// any whole number in the range can be typed. Unset until touched.
class _ScorePicker extends StatelessWidget {
  const _ScorePicker({
    super.key,
    required this.question,
    required this.value,
    required this.onChanged,
    required this.onPick,
  });
  final RatingQuestion question;
  final int? value;
  final ValueChanged<int?> onChanged;
  final ValueChanged<int?> onPick;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final q = question;
    String show(int v) => showScore(v, signed: q.min < 0);
    final input = _ScoreInput(question: q, value: value, onChanged: onChanged);
    if (q.options.isNotEmpty) {
      return Column(
        children: [
          GridView.extent(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            maxCrossAxisExtent: 130,
            childAspectRatio: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: [
              for (final p in q.options)
                AppCard(
                  key: ValueKey('score-$p'),
                  padding: EdgeInsets.zero,
                  color: p == value ? colors.accent.solid : null,
                  onTap: () => onPick(p),
                  child: Center(
                    child: Text(
                      show(p),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: p == value ? Colors.white : _tone(p),
                        fontFeatures: tabularFigures,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          input,
        ],
      );
    }
    final start = 0.clamp(q.min, q.max);
    final shown = value ?? start;
    void step(int by) => onChanged(
      value == null
          ? (start + by).clamp(q.min, q.max)
          : (value! + by).clamp(q.min, q.max),
    );
    return Column(
      children: [
        Text(
          value == null ? '—' : show(value!),
          style: TextStyle(
            fontSize: 52,
            height: 1.1,
            fontWeight: FontWeight.w800,
            color: value == null ? colors.mutedText : _tone(value),
            fontFeatures: tabularFigures,
          ),
        ),
        Row(
          children: [
            IconButton.outlined(
              onPressed: () => step(-1),
              icon: const Icon(Icons.remove_rounded),
            ),
            Expanded(
              child: Opacity(
                opacity: value == null ? 0.4 : 1,
                child: q.max > q.min
                    ? Slider(
                        min: q.min.toDouble(),
                        max: q.max.toDouble(),
                        divisions: q.max - q.min,
                        value: shown.toDouble(),
                        onChanged: (v) => onChanged(v.round()),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
            IconButton.outlined(
              onPressed: () => step(1),
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
        const SizedBox(height: 8),
        input,
      ],
    );
  }
}

/// A typed score kept within min…max: past a limit snaps to it; a number that
/// could still grow into the range (the "2" of 25 in 10…50) waits for blur.
class _ScoreInput extends StatefulWidget {
  const _ScoreInput({
    required this.question,
    required this.value,
    required this.onChanged,
  });
  final RatingQuestion question;
  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  State<_ScoreInput> createState() => _ScoreInputState();
}

class _ScoreInputState extends State<_ScoreInput> {
  late final _text = TextEditingController(text: '${widget.value ?? ''}');
  final _focus = FocusNode();

  int get _min => widget.question.min;
  int get _max => widget.question.max;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(_ScoreInput old) {
    super.didUpdateWidget(old);
    // Follow a score set by a button; a null is this field's own half-typed
    // number, so its text stays.
    final value = widget.value;
    if (value != null && int.tryParse(_text.text) != value) {
      _write('$value');
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    _text.dispose();
    super.dispose();
  }

  void _write(String text) => _text.value = TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: text.length),
  );

  void _onFocus() {
    if (_focus.hasFocus) return;
    final n = int.tryParse(_text.text);
    if (n == null) {
      _text.clear();
    } else if (n < _min || n > _max) {
      _commit(n.clamp(_min, _max));
    }
  }

  void _commit(int n) {
    _write('$n');
    widget.onChanged(n);
  }

  void _typed(String raw) {
    final n = int.tryParse(raw);
    if (n == null) return widget.onChanged(null);
    if (n >= _min && n <= _max) return widget.onChanged(n);
    // More digits only push it further out: snap now.
    if ((n > _max && n >= 0) || (n < _min && n <= 0)) {
      return _commit(n.clamp(_min, _max));
    }
    widget.onChanged(null);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    String show(int v) => showScore(v, signed: _min < 0);
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );
    return TextField(
      key: const ValueKey('score-input'),
      controller: _text,
      focusNode: _focus,
      textAlign: TextAlign.center,
      keyboardType: TextInputType.numberWithOptions(signed: _min < 0),
      textInputAction: TextInputAction.done,
      inputFormatters: [
        // Phone keyboards may type a real minus or a dash.
        TextInputFormatter.withFunction((old, value) {
          final text = value.text.replaceFirst(RegExp('^[−–—]'), '-');
          return RegExp(r'^-?\d{0,6}$').hasMatch(text)
              ? value.copyWith(text: text)
              : old;
        }),
      ],
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: _tone(widget.value),
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: colors.card,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: border(colors.line),
        enabledBorder: border(colors.line),
        focusedBorder: border(colors.accent.solid, 1.5),
        hintText: l.rtTypeScore(show(_min), show(_max)),
        hintMaxLines: 1,
        hintStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: colors.mutedText,
        ),
      ),
      onChanged: _typed,
    );
  }
}
