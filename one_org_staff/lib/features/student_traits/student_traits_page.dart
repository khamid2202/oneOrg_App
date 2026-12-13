import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/api_client.dart';
import '../../shared/staff_context.dart';
import '../../shared/sub_page.dart';

const _tones = {
  'positive': (bg: Color(0x1A10B981), fg: Color(0xFF047857)),
  'concern': (bg: Color(0x1AF59E0B), fg: Color(0xFFB45309)),
};

({Color bg, Color fg}) _toneOf(BuildContext context, Object? tone) =>
    _tones[tone] ??
    (bg: appColorsOf(context).softBg, fg: appColorsOf(context).softText);

int? _int(Object? v) => v is num ? v.toInt() : int.tryParse('$v');

String _initials(String name) => name
    .split(RegExp(r'\s+'))
    .where((w) => w.isNotEmpty)
    .take(2)
    .map((w) => w[0])
    .join()
    .toUpperCase();

/// Student characteristics (backend docs/staff/student-traits.md). Well-being
/// teachers note what their students are like; `student_traits.read_all`
/// sees every author's. Only the author edits or deletes an entry.
class StudentTraitsPage extends StatefulWidget {
  const StudentTraitsPage({super.key, required this.ctx});

  final StaffContext ctx;

  @override
  State<StudentTraitsPage> createState() => _StudentTraitsPageState();
}

class _StudentTraitsPageState extends State<StudentTraitsPage> {
  List<Map<String, dynamic>> _options = const [];
  List<Map<String, dynamic>> _classes = const [];
  List<Map<String, dynamic>>? _students;
  Object? _error;
  int? _groupId;
  String _query = '';
  Timer? _typing;
  int _request = 0;

  StaffContext get ctx => widget.ctx;
  bool get _readAll => ctx.can('student_traits.read_all');
  bool get _canCreate => ctx.can('student_traits.create');

  @override
  void initState() {
    super.initState();
    unawaited(_loadOptions());
    unawaited(_loadClasses());
    unawaited(_load());
  }

  @override
  void dispose() {
    _typing?.cancel();
    super.dispose();
  }

  Future<void> _loadOptions() async {
    try {
      final rows = ApiClient.rows(await ctx.api.get('/student-traits/options'));
      if (mounted) setState(() => _options = rows);
    } catch (_) {
      // Without options a teacher can still write their own.
    }
  }

  Future<void> _loadClasses() async {
    try {
      final rows = ApiClient.rows(await ctx.api.get('/student-traits/classes'));
      if (mounted) setState(() => _classes = rows);
    } catch (_) {
      // The list still loads without the class chips.
    }
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _error = null;
      _students = null;
    });
    try {
      final rows = ApiClient.rows(
        await ctx.api.get('/student-traits', {
          'group_id': ?_groupId,
          if (_query.trim().length >= 2) 'q': _query.trim(),
        }),
      );
      if (mounted && request == _request) setState(() => _students = rows);
    } catch (e) {
      if (mounted && request == _request) setState(() => _error = e);
    }
  }

  void _search(String text) {
    _query = text;
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 300), _load);
  }

  List<Map<String, dynamic>> _traitsOf(Map<String, dynamic> student) => [
    for (final t in (student['traits'] as List?) ?? const [])
      if (t is Map) Map<String, dynamic>.from(t),
  ];

  Future<void> _open(Map<String, dynamic> student) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _StudentSheet(
        ctx: ctx,
        student: student,
        options: _options,
        canCreate: _canCreate,
        canEdit: ctx.can('student_traits.update'),
        canDelete: ctx.can('student_traits.delete'),
        readAll: _readAll,
        onChange: (next) {
          setState(() {
            _students = [
              for (final s in _students ?? const <Map<String, dynamic>>[])
                s['person_id'] == next['person_id'] ? next : s,
            ];
          });
          unawaited(_loadClasses());
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final students = _students;
    final withTraits = _classes.fold<int>(
      0,
      (s, c) => s + (_int(c['students_with_traits']) ?? 0),
    );

    Widget chip(String label, bool selected, VoidCallback onTap) => Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );

    return SubPage(
      title: l.studentTraitsTitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: TextField(
              key: const ValueKey('traits-search'),
              onChanged: _search,
              decoration: InputDecoration(
                isDense: true,
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                hintText: l.studentTraitsSearch,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              children: [
                chip('${l.studentTraitsAll} $withTraits', _groupId == null, () {
                  setState(() => _groupId = null);
                  _load();
                }),
                for (final c in _classes)
                  chip(
                    [
                      '${c['name'] ?? ''}',
                      if ((_int(c['students_with_traits']) ?? 0) > 0)
                        '${c['students_with_traits']}',
                    ].join(' '),
                    _groupId == _int(c['group_id']),
                    () {
                      final id = _int(c['group_id']);
                      setState(() => _groupId = _groupId == id ? null : id);
                      _load();
                    },
                  ),
              ],
            ),
          ),
          Expanded(
            child: _error != null
                ? ErrorState(error: _error!, onRetry: _load)
                : students == null
                ? const Center(child: CircularProgressIndicator())
                : students.isEmpty
                ? EmptyState(
                    icon: Icons.volunteer_activism_outlined,
                    message: l.studentTraitsEmpty,
                  )
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                      itemCount: students.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 6),
                      itemBuilder: (context, i) {
                        final s = students[i];
                        final traits = _traitsOf(s);
                        return Material(
                          color: colors.card,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: colors.line),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => _open(s),
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${s['full_name'] ?? ''}',
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '${s['class_name'] ?? ''}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: colors.mutedText,
                                        ),
                                      ),
                                      if (traits.isEmpty && _canCreate)
                                        Icon(
                                          Icons.add_rounded,
                                          size: 18,
                                          color: colors.mutedText,
                                        ),
                                    ],
                                  ),
                                  if (traits.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Wrap(
                                      spacing: 4,
                                      runSpacing: 4,
                                      children: [
                                        for (final t in traits)
                                          _TraitChip(
                                            trait: t,
                                            showAuthor: _readAll,
                                          ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _TraitChip extends StatelessWidget {
  const _TraitChip({required this.trait, this.showAuthor = false});

  final Map<String, dynamic> trait;
  final bool showAuthor;

  @override
  Widget build(BuildContext context) {
    final tone = _toneOf(context, trait['tone']);
    final author = trait['author'] as String?;
    final notes = trait['notes'] as String?;
    return Tooltip(
      message: [notes, author].whereType<String>().join(' — '),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: tone.bg,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${trait['name'] ?? ''}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: tone.fg,
              ),
            ),
            if (notes != null && notes.isNotEmpty) ...[
              const SizedBox(width: 3),
              Icon(Icons.sticky_note_2_outlined, size: 12, color: tone.fg),
            ],
            if (showAuthor && trait['mine'] != true && author != null) ...[
              const SizedBox(width: 4),
              Text(
                _initials(author),
                style: TextStyle(
                  fontSize: 11,
                  color: tone.fg.withValues(alpha: 0.6),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One student's entries: add, edit and delete the caller's own.
class _StudentSheet extends StatefulWidget {
  const _StudentSheet({
    required this.ctx,
    required this.student,
    required this.options,
    required this.canCreate,
    required this.canEdit,
    required this.canDelete,
    required this.readAll,
    required this.onChange,
  });

  final StaffContext ctx;
  final Map<String, dynamic> student;
  final List<Map<String, dynamic>> options;
  final bool canCreate;
  final bool canEdit;
  final bool canDelete;
  final bool readAll;
  final ValueChanged<Map<String, dynamic>> onChange;

  @override
  State<_StudentSheet> createState() => _StudentSheetState();
}

class _StudentSheetState extends State<_StudentSheet> {
  late Map<String, dynamic> _student = widget.student;

  /// 'new', a trait id being edited, or null.
  late Object? _form = _traits.isEmpty && widget.canCreate ? 'new' : null;
  bool _busy = false;

  List<Map<String, dynamic>> get _traits => [
    for (final t in (_student['traits'] as List?) ?? const [])
      if (t is Map) Map<String, dynamic>.from(t),
  ];

  void _set(List<Map<String, dynamic>> traits) {
    _student = {..._student, 'traits': traits};
    widget.onChange(_student);
  }

  Future<void> _save(Map<String, dynamic> body) async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      if (_form == 'new') {
        final saved = ApiClient.one(
          await widget.ctx.api.post('/student-traits', {
            'person_id': _student['person_id'],
            ...body,
          }),
        );
        _set([..._traits, saved]);
      } else {
        final saved = ApiClient.one(
          await widget.ctx.api.patch('/student-traits/$_form', body),
        );
        _set([for (final t in _traits) t['id'] == _form ? saved : t]);
      }
      setState(() => _form = null);
    } catch (e) {
      if (mounted) toast(context, errorText(e, l.studentTraitsNotSaved));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove(Map<String, dynamic> trait) async {
    final l = AppLocalizations.of(context);
    final ok = await confirmDialog(
      context,
      title: l.studentTraitsDeleteTitle('${trait['name'] ?? ''}'),
      confirmLabel: l.delete,
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await widget.ctx.api.delete('/student-traits/${trait['id']}');
      setState(
        () => _set([
          for (final t in _traits)
            if (t['id'] != trait['id']) t,
        ]),
      );
    } catch (e) {
      if (mounted) toast(context, errorText(e, l.studentTraitsNotDeleted));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final traits = _traits;
    final taken = {
      for (final t in traits)
        if (t['mine'] == true && t['option_id'] != null) t['option_id'],
    };
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${_student['full_name'] ?? ''}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            Text(
              '${_student['class_name'] ?? ''}',
              style: TextStyle(color: colors.mutedText),
            ),
            const SizedBox(height: 12),
            for (final t in traits)
              _form == t['id']
                  ? _TraitForm(
                      options: widget.options,
                      initial: t,
                      taken: taken,
                      busy: _busy,
                      onSave: _save,
                      onCancel: () => setState(() => _form = null),
                    )
                  : Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        border: Border.all(color: colors.line),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              _TraitChip(trait: t),
                              const Spacer(),
                              if (widget.readAll &&
                                  t['mine'] != true &&
                                  t['author'] != null)
                                Text(
                                  '${t['author']}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colors.mutedText,
                                  ),
                                ),
                              if (t['mine'] == true && widget.canEdit)
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  tooltip: AppLocalizations.of(context).edit,
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 18,
                                  ),
                                  onPressed: () =>
                                      setState(() => _form = t['id']),
                                ),
                              if (t['mine'] == true && widget.canDelete)
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  tooltip: AppLocalizations.of(context).delete,
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 18,
                                  ),
                                  onPressed: () => _remove(t),
                                ),
                            ],
                          ),
                          if ((t['notes'] as String?)?.isNotEmpty ?? false)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text('${t['notes']}'),
                            ),
                        ],
                      ),
                    ),
            if (_form == 'new')
              _TraitForm(
                options: widget.options,
                taken: taken,
                busy: _busy,
                onSave: _save,
                onCancel: () => traits.isEmpty
                    ? Navigator.pop(context)
                    : setState(() => _form = null),
              )
            else if (widget.canCreate && _form == null)
              OutlinedButton.icon(
                key: const ValueKey('traits-add'),
                onPressed: () => setState(() => _form = 'new'),
                icon: const Icon(Icons.add_rounded),
                label: Text(AppLocalizations.of(context).studentTraitsAdd),
              ),
          ],
        ),
      ),
    );
  }
}

/// Pick a ready-made characteristic or write one, plus notes.
class _TraitForm extends StatefulWidget {
  const _TraitForm({
    required this.options,
    required this.taken,
    required this.busy,
    required this.onSave,
    required this.onCancel,
    this.initial,
  });

  final List<Map<String, dynamic>> options;
  final Map<String, dynamic>? initial;
  final Set<Object?> taken;
  final bool busy;
  final ValueChanged<Map<String, dynamic>> onSave;
  final VoidCallback onCancel;

  @override
  State<_TraitForm> createState() => _TraitFormState();
}

class _TraitFormState extends State<_TraitForm> {
  late int? _optionId = _int(widget.initial?['option_id']);
  late final _name = TextEditingController(
    text: widget.initial != null && widget.initial!['option_id'] == null
        ? '${widget.initial!['name'] ?? ''}'
        : '',
  );
  late final _notes = TextEditingController(
    text: widget.initial?['notes'] as String? ?? '',
  );

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final ready = _optionId != null || _name.text.trim().isNotEmpty;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: colors.softBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final o in widget.options)
                Builder(
                  builder: (context) {
                    final id = _int(o['id']);
                    final used =
                        widget.taken.contains(o['id']) &&
                        _int(widget.initial?['option_id']) != id;
                    final tone = _toneOf(context, o['tone']);
                    return ChoiceChip(
                      label: Text('${o['name'] ?? ''}'),
                      selected: _optionId == id,
                      labelStyle: TextStyle(color: tone.fg),
                      backgroundColor: tone.bg,
                      onSelected: used
                          ? null
                          : (on) => setState(() {
                              _optionId = on ? id : null;
                              _name.clear();
                            }),
                    );
                  },
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            key: const ValueKey('traits-own'),
            controller: _name,
            maxLength: 60,
            onChanged: (text) => setState(() {
              if (text.isNotEmpty) _optionId = null;
            }),
            decoration: InputDecoration(
              isDense: true,
              counterText: '',
              prefixIcon: const Icon(Icons.edit_outlined, size: 18),
              hintText: l.studentTraitsOwn,
              filled: true,
              fillColor: colors.card,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _notes,
            minLines: 2,
            maxLines: 5,
            maxLength: 2000,
            decoration: InputDecoration(
              isDense: true,
              counterText: '',
              hintText: l.studentTraitsNotes,
              filled: true,
              fillColor: colors.card,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: widget.onCancel, child: Text(l.cancel)),
              const SizedBox(width: 6),
              FilledButton(
                key: const ValueKey('traits-save'),
                onPressed: !ready || widget.busy
                    ? null
                    : () => widget.onSave({
                        'option_id': _optionId,
                        if (_optionId == null) 'name': _name.text.trim(),
                        'notes': _notes.text.trim().isEmpty
                            ? null
                            : _notes.text.trim(),
                      }),
                child: widget.busy
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l.save),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
