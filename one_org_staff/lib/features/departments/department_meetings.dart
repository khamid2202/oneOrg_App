import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/api_client.dart';
import '../../shared/app_toast.dart';
import '../../shared/staff_context.dart';
import '../../shared/sub_page.dart';

String _hhmm(Object? t) {
  final s = '${t ?? ''}';
  return s.length > 5 ? s.substring(0, 5) : s;
}

/// Mon…Sat (`day` 1–6) in the app's language.
String _dayLabel(BuildContext context, int day) => DateFormat.E(
  Localizations.localeOf(context).toString(),
).format(DateTime(2024, 1, day)); // 1 Jan 2024 was a Monday.

/// A department's weekly meetings, the web's `DepartmentMeetings`. Heads and
/// deputies add, change and remove them; each shows on the members' schedules
/// and they get a notification (`/departments/:id/meetings`, see the backend's
/// `docs/staff/timetable-meetings.md#department-meetings`).
class DepartmentMeetingsPage extends StatefulWidget {
  const DepartmentMeetingsPage({
    super.key,
    required this.ctx,
    required this.departmentId,
  });

  final StaffContext ctx;
  final int departmentId;

  @override
  State<DepartmentMeetingsPage> createState() => _DepartmentMeetingsPageState();
}

class _DepartmentMeetingsPageState extends State<DepartmentMeetingsPage> {
  Map<String, dynamic>? _data;
  Object? _error;

  String get _path => '/departments/${widget.departmentId}/meetings';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = ApiClient.one(await widget.ctx.api.get(_path));
      if (mounted) {
        setState(() {
          _data = data;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  List<Map<String, dynamic>> _list(String key) => (_data?[key] as List? ?? [])
      .whereType<Map>()
      .map(Map<String, dynamic>.from)
      .toList();

  bool get _canEdit =>
      _data?['can_edit'] == true && _data?['academic_year_id'] != null;

  Future<void> _edit([Map<String, dynamic>? meeting]) async {
    final l = AppLocalizations.of(context);
    final saved = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _MeetingForm(
        ctx: widget.ctx,
        path: _path,
        slots: _list('slots'),
        meeting: meeting,
      ),
    );
    if (saved == null || !mounted) return;
    final clashes = (saved['clashes'] as List?)?.length ?? 0;
    showToast(
      context,
      clashes > 0 ? l.deptMeetingClashes(clashes) : l.saved,
      kind: clashes > 0 ? ToastKind.warning : ToastKind.success,
    );
    _load();
  }

  Future<void> _remove(Map<String, dynamic> meeting) async {
    final l = AppLocalizations.of(context);
    final ok = await confirmDialog(
      context,
      title: l.deptMeetingRemove(asStr(meeting['title']) ?? ''),
      message: l.deptMeetingRemoveBody,
      confirmLabel: l.deptRemove,
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await widget.ctx.api.delete('$_path/${meeting['id']}');
      _load();
    } catch (e) {
      if (mounted) {
        showToast(
          context,
          errorText(e, l.deptSaveFailed),
          kind: ToastKind.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final meetings = _list('meetings');

    Widget body;
    if (_error != null && _data == null) {
      body = ErrorState(error: _error!, onRetry: _load);
    } else if (_data == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (meetings.isEmpty) {
      body = EmptyState(
        icon: Icons.groups_outlined,
        message: l.deptMeetingsNone,
      );
    } else {
      body = RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
          children: [
            for (final m in meetings)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors.softBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _dayLabel(context, asInt(m['day']) ?? 1),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: colors.softText,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              asStr(m['title']) ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${_hhmm(m['start_time'])}–${_hhmm(m['end_time'])}',
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _teachers(m),
                      if (_canEdit) ...[
                        IconButton(
                          tooltip: l.edit,
                          icon: const Icon(Icons.edit_outlined, size: 19),
                          onPressed: () => _edit(m),
                        ),
                        IconButton(
                          tooltip: l.deptRemove,
                          icon: const Icon(Icons.delete_outline, size: 19),
                          onPressed: () => _remove(m),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
    }
    return SubPage(
      title: l.deptMeetings,
      body: body,
      floatingActionButton: _canEdit
          ? FloatingActionButton(
              tooltip: l.deptMeetingNew,
              onPressed: _edit,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _teachers(Map<String, dynamic> m) {
    final colors = appColorsOf(context);
    final teachers = (m['teachers'] as List? ?? const []).whereType<Map>();
    return Tooltip(
      message: teachers.map((t) => t['full_name']).join(', '),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.people_outline, size: 15, color: colors.mutedText),
            const SizedBox(width: 2),
            Text(
              '${teachers.length}',
              style: TextStyle(fontSize: 12, color: colors.mutedText),
            ),
          ],
        ),
      ),
    );
  }
}

/// Add or change one meeting: title, day, slot, length. Pops with the
/// server's response body once saved.
class _MeetingForm extends StatefulWidget {
  const _MeetingForm({
    required this.ctx,
    required this.path,
    required this.slots,
    this.meeting,
  });

  final StaffContext ctx;
  final String path;
  final List<Map<String, dynamic>> slots;
  final Map<String, dynamic>? meeting;

  @override
  State<_MeetingForm> createState() => _MeetingFormState();
}

class _MeetingFormState extends State<_MeetingForm> {
  late final _title = TextEditingController(
    text: asStr(widget.meeting?['title']) ?? '',
  );
  late int _day = asInt(widget.meeting?['day']) ?? 1;
  late int? _timeId =
      asInt(widget.meeting?['time_id']) ??
      asInt(widget.slots.firstOrNull?['id']);
  late int _length = asInt(widget.meeting?['length']) ?? 1;
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  bool get _valid => _title.text.trim().isNotEmpty && _timeId != null;

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    final payload = {
      'title': _title.text.trim(),
      'day': _day,
      'time_id': _timeId,
      'length': _length,
    };
    try {
      final id = widget.meeting?['id'];
      final res = id != null
          ? await widget.ctx.api.patch('${widget.path}/$id', payload)
          : await widget.ctx.api.post(widget.path, payload);
      if (mounted) {
        Navigator.pop(
          context,
          res is Map ? Map<String, dynamic>.from(res) : <String, dynamic>{},
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showToast(context, errorText(e, l.deptSaveFailed), kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.meeting == null ? l.deptMeetingNew : l.edit),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _title,
              autofocus: true,
              maxLength: 100,
              enabled: !_busy,
              decoration: InputDecoration(labelText: l.deptMeetingTitle),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 4),
            SegmentedButton<int>(
              showSelectedIcon: false,
              style: const ButtonStyle(
                visualDensity: VisualDensity.compact,
                padding: WidgetStatePropertyAll(EdgeInsets.zero),
              ),
              segments: [
                for (var d = 1; d <= 6; d++)
                  ButtonSegment(
                    value: d,
                    label: Text(
                      _dayLabel(context, d),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
              ],
              selected: {_day},
              onSelectionChanged: _busy
                  ? null
                  : (s) => setState(() => _day = s.first),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: _timeId,
              isExpanded: true,
              items: [
                for (final s in widget.slots)
                  DropdownMenuItem(
                    value: asInt(s['id']),
                    child: Text(
                      '${_hhmm(s['start_time'])}–${_hhmm(s['end_time'])}',
                    ),
                  ),
              ],
              onChanged: _busy ? null : (v) => setState(() => _timeId = v),
            ),
            const SizedBox(height: 12),
            Text(l.deptMeetingLength, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 4),
            SegmentedButton<int>(
              showSelectedIcon: false,
              segments: [
                for (var n = 1; n <= 4; n++)
                  ButtonSegment(value: n, label: Text('$n')),
              ],
              selected: {_length},
              onSelectionChanged: _busy
                  ? null
                  : (s) => setState(() => _length = s.first),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: _valid && !_busy ? _save : null,
          child: _busy
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l.save),
        ),
      ],
    );
  }
}
