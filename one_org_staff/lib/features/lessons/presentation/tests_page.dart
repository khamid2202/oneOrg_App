import 'package:flutter/material.dart';
import '../../../app/pack_backdrop.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/app_toast.dart';
import '../application/lessons_outbox.dart';
import '../domain/lessons_repository.dart';
import 'test_scoring_page.dart';

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime _mondayOf(DateTime d) =>
    _day(d).subtract(Duration(days: d.weekday - DateTime.monday));

String _hhmm(String? time) =>
    time == null || time.length < 5 ? '' : time.substring(0, 5);

/// Tests: the teacher's week, Monday to Saturday. Tap a lesson to make it a
/// test (a name, what it is out of); tap a test to score it. A test's score
/// counts as that lesson's daily grade.
class TestsPage extends StatefulWidget {
  const TestsPage({
    super.key,
    required this.repository,
    required this.outbox,
    required this.teacherId,
    this.clock = DateTime.now,
  });

  final LessonsRepository repository;
  final LessonsOutbox outbox;
  final int teacherId;
  final DateTime Function() clock;

  @override
  State<TestsPage> createState() => _TestsPageState();
}

class _TestsPageState extends State<TestsPage> {
  late DateTime _monday = _mondayOf(widget.clock());
  List<TeacherLesson> _lessons = const [];
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final monday = _monday;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final rows = await widget.repository.getLessonRecords(
        from: monday,
        to: monday.add(const Duration(days: 5)),
        teacherId: widget.teacherId,
      );
      if (!mounted || monday != _monday) return;
      // Ungraded subjects (PE…) can't be tests.
      setState(() {
        _lessons = [
          for (final lesson in rows)
            if (!lesson.isCancelled && lesson.isGraded) lesson,
        ];
        _loading = false;
      });
    } catch (_) {
      if (!mounted || monday != _monday) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  void _goWeek(DateTime monday) {
    setState(() => _monday = monday);
    _load();
  }

  Future<void> _openTest(TeacherLesson lesson) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TestScoringPage(
          repository: widget.repository,
          outbox: widget.outbox,
          lessonId: lesson.instanceId!,
        ),
      ),
    );
    if (mounted) _load();
  }

  Future<void> _newTest(TeacherLesson lesson) async {
    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) =>
          _NewTestSheet(lesson: lesson, repository: widget.repository),
    );
    if (created == true && mounted) await _openTest(lesson);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final locale = Localizations.localeOf(context).toString();
    final today = _day(widget.clock());
    final thisWeek = _monday == _mondayOf(today);
    final days = [for (var i = 0; i < 6; i++) _monday.add(Duration(days: i))];
    final testCount = _lessons.where((lesson) => lesson.isTest).length;
    final range =
        '${DateFormat.MMMd(locale).format(_monday)} – '
        '${DateFormat.MMMd(locale).format(days.last)}';

    return PackBackdrop(
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.testsTitle),
          actions: [
            if (!_loading)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Chip(
                  avatar: const Icon(Icons.fact_check_outlined, size: 16),
                  label: Text('$testCount'),
                  visualDensity: VisualDensity.compact,
                ),
              ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    tooltip: l.previousWeek,
                    onPressed: () =>
                        _goWeek(_monday.subtract(const Duration(days: 7))),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: thisWeek
                          ? null
                          : () => _goWeek(_mondayOf(today)),
                      child: Text(range),
                    ),
                  ),
                  IconButton(
                    tooltip: l.nextWeek,
                    onPressed: () =>
                        _goWeek(_monday.add(const Duration(days: 7))),
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _failed
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(l.loadFailed),
                          const SizedBox(height: 8),
                          OutlinedButton(
                            onPressed: _load,
                            child: Text(l.retry),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                            child: Text(
                              l.testsHint,
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.mutedText,
                              ),
                            ),
                          ),
                          for (final day in days)
                            _DayCard(
                              day: day,
                              isToday: day == today,
                              lessons:
                                  [
                                    for (final lesson in _lessons)
                                      if (lesson.date != null &&
                                          _day(lesson.date!) == day)
                                        lesson,
                                  ]..sort(
                                    (a, b) => (a.startTime ?? '').compareTo(
                                      b.startTime ?? '',
                                    ),
                                  ),
                              onTest: _openTest,
                              onLesson: _newTest,
                            ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.day,
    required this.isToday,
    required this.lessons,
    required this.onTest,
    required this.onLesson,
  });

  final DateTime day;
  final bool isToday;
  final List<TeacherLesson> lessons;
  final ValueChanged<TeacherLesson> onTest;
  final ValueChanged<TeacherLesson> onLesson;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final locale = Localizations.localeOf(context).toString();
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isToday ? colors.accent.solid : colors.line,
          width: isToday ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              DateFormat.MMMEd(locale).format(day),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: isToday ? colors.accent.solid : colors.mutedText,
              ),
            ),
            const SizedBox(height: 6),
            if (lessons.isEmpty)
              Text('–', style: TextStyle(color: colors.mutedText)),
            for (final lesson in lessons)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: lesson.isTest
                    ? _TestTile(lesson: lesson, onTap: () => onTest(lesson))
                    : _LessonTile(
                        lesson: lesson,
                        label: l.addTest,
                        onTap: () => onLesson(lesson),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TestTile extends StatelessWidget {
  const _TestTile({required this.lesson, required this.onTap});

  final TeacherLesson lesson;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    return Material(
      color: colors.accent.solid,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: DefaultTextStyle(
          style: const TextStyle(color: Colors.white, fontSize: 13),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(_hhmm(lesson.startTime)),
                    const SizedBox(width: 6),
                    Text(
                      lesson.classLabel,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '· ${lesson.subject}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text('/${lesson.testMaxScore ?? 100}'),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        lesson.testName ?? l.testLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    if (lesson.rosterSize != null)
                      Text('${lesson.gradesEntered}/${lesson.rosterSize}'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({
    required this.lesson,
    required this.label,
    required this.onTap,
  });

  final TeacherLesson lesson;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: colors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          child: Row(
            children: [
              Text(
                _hhmm(lesson.startTime),
                style: TextStyle(fontSize: 13, color: colors.mutedText),
              ),
              const SizedBox(width: 6),
              Text(
                lesson.classLabel,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '· ${lesson.subject}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: colors.mutedText),
                ),
              ),
              Icon(Icons.add_rounded, size: 18, color: colors.accent.solid),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colors.accent.solid,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// New test for one lesson: a name, what it's out of, Create.
class _NewTestSheet extends StatefulWidget {
  const _NewTestSheet({required this.lesson, required this.repository});

  final TeacherLesson lesson;
  final LessonsRepository repository;

  @override
  State<_NewTestSheet> createState() => _NewTestSheetState();
}

class _NewTestSheetState extends State<_NewTestSheet> {
  static const _quickMax = [10, 20, 25, 50, 100];
  final _name = TextEditingController();
  final _max = TextEditingController(text: '100');
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _max.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _max.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final l = AppLocalizations.of(context);
    final n = int.tryParse(_max.text);
    if (n == null || n < 1 || n > 1000) {
      showToast(context, l.testMaxRange, kind: ToastKind.warning);
      return;
    }
    setState(() => _saving = true);
    final name = _name.text.trim();
    final ok = await sendTestSwitch(
      context,
      {
        'is_test': true,
        'max_score': n,
        'test_name': name.isEmpty ? null : name,
      },
      (change, discard) => widget.repository.setTestDay(
        widget.lesson.instanceId!,
        {...change, if (discard) 'discard_scores': true},
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final locale = Localizations.localeOf(context).toString();
    final lesson = widget.lesson;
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
            l.newTest,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          Text(
            [
              if (lesson.date != null)
                DateFormat.MMMEd(locale).format(lesson.date!),
              _hhmm(lesson.startTime),
              lesson.classLabel,
              lesson.subject,
            ].where((part) => part.isNotEmpty).join(' · '),
            style: TextStyle(color: colors.mutedText),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _name,
            autofocus: true,
            maxLength: 100,
            decoration: InputDecoration(
              hintText: l.testNameHint,
              counterText: '',
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(l.testOutOfLabel),
              const SizedBox(width: 10),
              SizedBox(
                width: 80,
                child: TextField(
                  key: const ValueKey('new-test-max'),
                  controller: _max,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  decoration: const InputDecoration(
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: [
              for (final n in _quickMax)
                ChoiceChip(
                  label: Text('$n'),
                  selected: _max.text == '$n',
                  onSelected: (_) => _max.text = '$n',
                ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _saving ? null : _create,
            icon: _saving
                ? const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.fact_check_outlined),
            label: Text(l.createTest),
          ),
        ],
      ),
    );
  }
}
