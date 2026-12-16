import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/api_client.dart';
import '../../shared/underline_tabs.dart';
import 'plan_editor.dart';

// The web's My Plans → Annual Plan (`LessonPlans.jsx`): your week-by-week
// plans and the ones colleagues share with your department, each opening on
// the current week. Plans are made, edited, filled from a .docx, shared and
// copied in `plan_editor.dart` (docs/staff/lesson-plans.md).

String? _text(Object? v) {
  final s = asStr(v)?.trim();
  return s == null || s.isEmpty ? null : s;
}

DateTime? _date(Object? v) => DateTime.tryParse('${v ?? ''}');

List<String> _lines(String? text) => [
  for (final line in (text ?? '').split('\n'))
    if (line.trim().isNotEmpty) line.trim(),
];

class PlanWeekRow {
  const PlanWeekRow({
    required this.weekNo,
    this.start,
    this.end,
    this.unit,
    this.topic,
    this.objectives = const [],
    this.homework = const [],
  });

  final int weekNo;
  final DateTime? start;
  final DateTime? end;
  final String? unit;
  final String? topic;
  final List<String> objectives;
  final List<String> homework;

  factory PlanWeekRow.fromJson(Map<String, dynamic> json) => PlanWeekRow(
    weekNo: asInt(json['week_no']) ?? 0,
    start: _date(json['start_date']),
    end: _date(json['end_date']),
    unit: _text(json['unit']),
    topic: _text(json['topic']),
    objectives: _lines(_text(json['objectives'])),
    homework: _lines(_text(json['homework'])),
  );

  /// Whether [day] falls in this week (dates only).
  bool contains(DateTime day) {
    final s = start, e = end;
    if (s == null || e == null) return false;
    final d = DateTime(day.year, day.month, day.day);
    return !d.isBefore(DateTime(s.year, s.month, s.day)) &&
        !d.isAfter(DateTime(e.year, e.month, e.day));
  }
}

class LessonPlan {
  const LessonPlan({
    required this.id,
    required this.title,
    this.rawTitle,
    this.academicYearId,
    this.subjectId,
    this.subject,
    this.teacherId,
    this.teacher,
    this.grades = const [],
    this.groupIds = const [],
    this.shared = false,
    this.weekCount = 0,
    this.weeks = const [],
  });

  final int id;

  /// The title, or the subject when there is none.
  final String title;

  /// The title as saved (null when the plan has none).
  final String? rawTitle;
  final int? academicYearId;
  final int? subjectId;
  final String? subject;
  final int? teacherId;
  final String? teacher;
  final List<int> grades;

  /// Only these classes; empty means every class of [grades].
  final List<int> groupIds;
  int get groupCount => groupIds.length;
  final bool shared;
  final int weekCount;

  /// Only from `GET /lesson-plans/:id`.
  final List<PlanWeekRow> weeks;

  factory LessonPlan.fromJson(Map<String, dynamic> json) {
    final weeks = [
      for (final w in json['weeks'] as List? ?? const [])
        if (w is Map) PlanWeekRow.fromJson(Map<String, dynamic>.from(w)),
    ]..sort((a, b) => a.weekNo.compareTo(b.weekNo));
    return LessonPlan(
      id: asInt(json['id']) ?? 0,
      title: _text(json['title']) ?? _text(json['subject']) ?? '',
      rawTitle: _text(json['title']),
      academicYearId: asInt(json['academic_year_id']),
      subjectId: asInt(json['subject_id']),
      subject: _text(json['subject']),
      teacherId: asInt(json['teacher_id']),
      teacher: _text(json['teacher']),
      grades: [for (final g in json['grades'] as List? ?? const []) ?asInt(g)]
        ..sort(),
      groupIds: [
        for (final g in json['group_ids'] as List? ?? const []) ?asInt(g),
      ],
      shared: json['shared'] == true,
      weekCount: asInt(json['week_count']) ?? weeks.length,
      weeks: weeks,
    );
  }
}

/// A subject the teacher has in the year's published timetable, with its
/// classes (`GET /lesson-plans/teaching`).
class TaughtSubject {
  const TaughtSubject({
    required this.subjectId,
    required this.subject,
    this.groups = const [],
  });

  final int subjectId;
  final String subject;
  final List<TaughtGroup> groups;

  factory TaughtSubject.fromJson(Map<String, dynamic> json) => TaughtSubject(
    subjectId: asInt(json['subject_id']) ?? 0,
    subject: _text(json['subject']) ?? '',
    groups: [
      for (final g in json['groups'] as List? ?? const [])
        if (g is Map)
          TaughtGroup(
            id: asInt(g['id']) ?? 0,
            grade: asInt(g['grade']) ?? 0,
            letter: asStr(g['class']) ?? '',
          ),
    ],
  );
}

class TaughtGroup {
  const TaughtGroup({
    required this.id,
    required this.grade,
    required this.letter,
  });

  final int id;
  final int grade;
  final String letter;

  String get label => '$grade$letter';
}

/// The lesson-plan calls. Reading needs [list] and [load]; the editor the
/// rest, offered by the `lesson_plans.*` keys the person holds.
class LessonPlansApi {
  const LessonPlansApi({
    required this.list,
    required this.load,
    this.academicYearId,
    this.teaching,
    this.save,
    this.remove,
    this.parse,
    this.template,
    this.canCreate = false,
    this.canUpdate = false,
    this.canDelete = false,
  });

  final Future<List<LessonPlan>> Function() list;
  final Future<LessonPlan> Function(int id) load;

  /// The year new plans are made in.
  final Future<int?> Function()? academicYearId;
  final Future<List<TaughtSubject>> Function(int yearId)? teaching;

  /// Creates (no id) or updates a plan; returns it with its weeks.
  final Future<LessonPlan> Function(int? id, Map<String, dynamic> body)? save;
  final Future<void> Function(int id)? remove;

  /// The weeks read from a .docx, in the create body's shape (not saved).
  final Future<List<Map<String, dynamic>>> Function(
    int yearId,
    List<int> bytes,
    String filename,
  )?
  parse;

  /// The sample annual plan (.docx) for a year.
  final Future<({List<int> bytes, String? filename})> Function(int yearId)?
  template;

  final bool canCreate;
  final bool canUpdate;
  final bool canDelete;

  bool get canEdit => save != null && teaching != null;

  factory LessonPlansApi.http(
    ApiClient api,
    Future<int?> Function() academicYearId, {
    bool canCreate = false,
    bool canUpdate = false,
    bool canDelete = false,
  }) => LessonPlansApi(
    list: () async {
      final year = await academicYearId();
      final body = await api.get('/lesson-plans', {'academic_year_id': ?year});
      return ApiClient.rows(body).map(LessonPlan.fromJson).toList();
    },
    load: (id) async =>
        LessonPlan.fromJson(ApiClient.one(await api.get('/lesson-plans/$id'))),
    academicYearId: academicYearId,
    teaching: (year) async => ApiClient.rows(
      await api.get('/lesson-plans/teaching', {'academic_year_id': year}),
    ).map(TaughtSubject.fromJson).toList(),
    save: (id, body) async => LessonPlan.fromJson(
      ApiClient.one(
        id == null
            ? await api.post('/lesson-plans', body)
            : await api.patch('/lesson-plans/$id', body),
      ),
    ),
    remove: (id) => api.delete('/lesson-plans/$id'),
    parse: (year, bytes, filename) async => ApiClient.rows(
      await api.postFile(
        '/lesson-plans/parse',
        query: {'academic_year_id': year},
        bytes: bytes,
        filename: filename,
      ),
    ),
    template: (year) =>
        api.getBytes('/lesson-plans/template', {'academic_year_id': year}),
    canCreate: canCreate,
    canUpdate: canUpdate,
    canDelete: canDelete,
  );
}

enum _PlansTab { annual, week, goals }

/// My Plan with the Annual Plan in front, for people with
/// `lesson_plans.read`; the web's `MyPlans`.
class MyPlansTabs extends StatefulWidget {
  const MyPlansTabs({
    super.key,
    required this.api,
    required this.userId,
    required this.goals,
    this.week,
    this.bottomInset = 0,
    this.today,
  });

  final LessonPlansApi api;
  final int userId;

  /// Tomorrow's and this week's lessons with their topic and homework.
  final Widget? week;

  /// The personal goals page everyone has.
  final Widget goals;
  final double bottomInset;
  final DateTime? today;

  @override
  State<MyPlansTabs> createState() => _MyPlansTabsState();
}

class _MyPlansTabsState extends State<MyPlansTabs> {
  _PlansTab _tab = _PlansTab.annual;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UnderlineTabs<_PlansTab>(
          items: [
            UnderlineTabItem(
              value: _PlansTab.annual,
              label: l.annualPlan,
              icon: Icons.calendar_view_week_rounded,
            ),
            if (widget.week != null)
              UnderlineTabItem(
                value: _PlansTab.week,
                label: l.weekLessonsTab,
                icon: Icons.event_available_rounded,
              ),
            UnderlineTabItem(
              value: _PlansTab.goals,
              label: l.planGoals,
              icon: Icons.edit_note_rounded,
            ),
          ],
          selected: _tab,
          onSelected: (tab) => setState(() => _tab = tab),
          isDarkMode: Theme.of(context).brightness == Brightness.dark,
        ),
        Expanded(
          child: IndexedStack(
            index: _tab.index,
            children: [
              AnnualPlansView(
                api: widget.api,
                userId: widget.userId,
                bottomInset: widget.bottomInset,
                today: widget.today,
              ),
              widget.week ?? const SizedBox.shrink(),
              widget.goals,
            ],
          ),
        ),
      ],
    );
  }
}

/// The list of plans; one opens on its current week.
class AnnualPlansView extends StatefulWidget {
  const AnnualPlansView({
    super.key,
    required this.api,
    required this.userId,
    this.bottomInset = 0,
    this.today,
  });

  final LessonPlansApi api;
  final int userId;
  final double bottomInset;
  final DateTime? today;

  @override
  State<AnnualPlansView> createState() => _AnnualPlansViewState();
}

class _AnnualPlansViewState extends State<AnnualPlansView> {
  late Future<List<LessonPlan>> _plans = widget.api.list();

  bool get _canCreate => widget.api.canCreate && widget.api.canEdit;

  void _reload() => setState(() {
    _plans = widget.api.list();
  });

  Future<void> _newPlan() async {
    final done = await openPlanEditor(context, api: widget.api);
    if (done != null && mounted) _reload();
  }

  /// "Sample .docx" and "New plan", above the list.
  Widget _tools(AppLocalizations l) => Row(
    children: [
      if (widget.api.template != null)
        TextButton.icon(
          onPressed: () async {
            final year = await widget.api.academicYearId?.call();
            if (year != null && mounted) {
              await shareSamplePlan(context, widget.api, year);
            }
          },
          icon: const Icon(Icons.download_rounded, size: 18),
          label: Text(l.planSample),
        ),
      const Spacer(),
      FilledButton.icon(
        key: const ValueKey('plan-new'),
        onPressed: _newPlan,
        icon: const Icon(Icons.add_rounded, size: 18),
        label: Text(l.planNew),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    return FutureBuilder<List<LessonPlan>>(
      future: _plans,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final plans = snapshot.data;
        if (snapshot.hasError || plans == null) {
          return _Centered(
            text: l.annualPlansFailed,
            action: OutlinedButton(
              onPressed: () => setState(() => _plans = widget.api.list()),
              child: Text(l.retry),
            ),
          );
        }
        if (plans.isEmpty) {
          return _Centered(
            text: l.annualPlansNone,
            action: _canCreate
                ? FilledButton.icon(
                    key: const ValueKey('plan-new'),
                    onPressed: _newPlan,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(l.planNew),
                  )
                : null,
          );
        }
        return RefreshIndicator(
          onRefresh: () async {
            final next = widget.api.list();
            setState(() => _plans = next);
            await next;
          },
          child: ListView.separated(
            padding: EdgeInsets.fromLTRB(16, 12, 16, widget.bottomInset + 12),
            itemCount: plans.length + (_canCreate ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              if (_canCreate) {
                if (index == 0) return _tools(l);
                index--;
              }
              final plan = plans[index];
              final fromColleague =
                  plan.teacherId != null && plan.teacherId != widget.userId;
              final scope = plan.groupCount > 0
                  ? l.annualPlanClasses(plan.groupCount)
                  : plan.grades.isEmpty
                  ? null
                  : l.annualPlanGrades(plan.grades.join(', '));
              return Material(
                color: colors.card,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: colors.line),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => PlanWeeksPage(
                          api: widget.api,
                          plan: plan,
                          userId: widget.userId,
                          today: widget.today,
                        ),
                      ),
                    );
                    // It may have been edited, copied or deleted.
                    if (mounted && widget.api.canEdit) _reload();
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                plan.title,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                [
                                  ?plan.subject,
                                  ?scope,
                                  l.annualPlanWeeks(plan.weekCount),
                                ].join(' · '),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colors.mutedText,
                                ),
                              ),
                              if (fromColleague)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.group_rounded,
                                        size: 14,
                                        color: colors.accent.solid,
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          l.annualPlanSharedBy(
                                            plan.teacher ?? '',
                                          ),
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: colors.accent.solid,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              else if (plan.shared)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    l.annualPlanShared,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: colors.mutedText,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: colors.mutedText,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

/// One plan, week by week, scrolled to the current week.
class PlanWeeksPage extends StatefulWidget {
  const PlanWeeksPage({
    super.key,
    required this.api,
    required this.plan,
    this.userId,
    this.today,
  });

  final LessonPlansApi api;
  final LessonPlan plan;

  /// Me: my own plans edit, a colleague's shared plan copies.
  final int? userId;
  final DateTime? today;

  @override
  State<PlanWeeksPage> createState() => _PlanWeeksPageState();
}

class _PlanWeeksPageState extends State<PlanWeeksPage> {
  late Future<LessonPlan> _plan = widget.api.load(widget.plan.id);
  final _currentKey = GlobalKey();
  bool _scrolled = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final locale = Localizations.localeOf(context).toString();
    final today = widget.today ?? DateTime.now();
    final dates = DateFormat('d MMM', locale);

    final mine =
        widget.plan.teacherId == null || widget.plan.teacherId == widget.userId;
    final api = widget.api;

    Future<void> edit(LessonPlan plan, {required bool copy}) async {
      final done = await openPlanEditor(
        context,
        api: api,
        plan: plan,
        copy: copy,
      );
      if (done == null || !context.mounted) return;
      if (done == PlanEditResult.deleted || copy) {
        Navigator.of(context).pop();
      } else {
        setState(() {
          _plan = api.load(widget.plan.id);
        });
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.plan.title),
        backgroundColor: colors.card,
        surfaceTintColor: Colors.transparent,
        actions: [
          if (api.canEdit && (mine ? api.canUpdate : api.canCreate))
            FutureBuilder<LessonPlan>(
              future: _plan,
              builder: (context, snapshot) {
                final plan = snapshot.data;
                return mine
                    ? IconButton(
                        key: const ValueKey('plan-edit'),
                        tooltip: l.planEdit,
                        onPressed: plan == null
                            ? null
                            : () => edit(plan, copy: false),
                        icon: const Icon(Icons.edit_outlined),
                      )
                    : IconButton(
                        key: const ValueKey('plan-copy'),
                        tooltip: l.planCopy,
                        onPressed: plan == null
                            ? null
                            : () => edit(plan, copy: true),
                        icon: const Icon(Icons.copy_rounded),
                      );
              },
            ),
        ],
      ),
      body: FutureBuilder<LessonPlan>(
        future: _plan,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final plan = snapshot.data;
          if (snapshot.hasError || plan == null) {
            return _Centered(
              text: l.annualPlansFailed,
              action: OutlinedButton(
                onPressed: () =>
                    setState(() => _plan = widget.api.load(widget.plan.id)),
                child: Text(l.retry),
              ),
            );
          }
          if (plan.weeks.isEmpty) return _Centered(text: l.annualPlanNoWeeks);
          final current = plan.weeks.indexWhere((w) => w.contains(today));
          if (current >= 0 && !_scrolled) {
            _scrolled = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              final target = _currentKey.currentContext;
              if (target != null && target.mounted) {
                Scrollable.ensureVisible(target, alignment: 0.05);
              }
            });
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < plan.weeks.length; i++)
                  _WeekCard(
                    key: i == current ? _currentKey : null,
                    week: plan.weeks[i],
                    current: i == current,
                    dates: dates,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({
    super.key,
    required this.week,
    required this.current,
    required this.dates,
  });

  final PlanWeekRow week;
  final bool current;
  final DateFormat dates;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final range = [
      if (week.start != null) dates.format(week.start!),
      if (week.end != null) dates.format(week.end!),
    ].join(' – ');

    Widget list(String label, List<String> items) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: colors.mutedText,
            ),
          ),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text('• $item', style: const TextStyle(fontSize: 13)),
            ),
        ],
      ),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: current ? colors.softBg : colors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: current ? colors.accent.solid : colors.line,
          width: current ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: current ? colors.accent.solid : colors.softBg,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  'W${week.weekNo}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: current ? Colors.white : colors.accent.solid,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  range,
                  style: TextStyle(fontSize: 12, color: colors.mutedText),
                ),
              ),
              if (current)
                Text(
                  l.annualPlanThisWeek,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: colors.accent.solid,
                  ),
                ),
            ],
          ),
          if (week.topic != null) ...[
            const SizedBox(height: 6),
            Text(
              week.topic!,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ],
          if (week.unit != null)
            Text(
              week.unit!,
              style: TextStyle(fontSize: 12, color: colors.mutedText),
            ),
          if (week.objectives.isNotEmpty)
            list(l.annualPlanObjectives, week.objectives),
          if (week.homework.isNotEmpty)
            list(l.annualPlanHomework, week.homework),
        ],
      ),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(color: appColorsOf(context).mutedText),
          ),
          if (action != null) ...[const SizedBox(height: 10), action!],
        ],
      ),
    ),
  );
}
