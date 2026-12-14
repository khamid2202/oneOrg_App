import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/api_client.dart';
import '../../shared/sub_page.dart';
import 'drill_alarm.dart';

int? _int(Object? v) => v is num ? v.toInt() : int.tryParse('$v');

/// The running drill (`GET /drills/active`).
class Drill {
  const Drill({
    required this.id,
    required this.sound,
    this.message = '',
    this.startedByName = '',
    this.startedAt,
    this.testUserName,
  });

  factory Drill.fromJson(Map<String, dynamic> json) => Drill(
    id: _int(json['id']) ?? 0,
    sound: drillSoundOf(json['sound'] as String?),
    message: '${json['message'] ?? ''}'.trim(),
    startedByName: '${json['started_by_name'] ?? ''}'.trim(),
    startedAt: DateTime.tryParse('${json['started_at']}')?.toLocal(),
    testUserName: json['test_user_id'] == null
        ? null
        : '${json['test_user_name'] ?? ''}'.trim(),
  );

  final int id;
  final DrillSound sound;
  final String message;
  final String startedByName;
  final DateTime? startedAt;

  /// Set on a test drill: the one person it rings.
  final String? testUserName;
}

/// One person on the roster.
typedef DrillPerson = ({
  int userId,
  String name,
  DateTime? ackedAt,
  bool hasDevice,
});

/// docs/staff/drills.md, over the app's [ApiClient].
class DrillApi {
  const DrillApi(this.api);

  final ApiClient api;

  /// The running drill and whether this person answered it.
  Future<({Drill? drill, bool acked})> active() async {
    final body = await api.get('/drills/active');
    final drill = body is Map ? body['drill'] : null;
    return (
      drill: drill is Map
          ? Drill.fromJson(Map<String, dynamic>.from(drill))
          : null,
      acked: body is Map && body['acked'] == true,
    );
  }

  /// [testUserId] makes it a test drill that rings only that person.
  Future<void> start(DrillSound sound, String message, {int? testUserId}) =>
      api.post('/drills', {
        'sound': sound.name,
        if (message.trim().isNotEmpty) 'message': message.trim(),
        'test_user_id': ?testUserId,
      });

  /// Active staff a test drill can ring.
  Future<List<DrillPerson>> staff() async {
    final body = await api.get('/drills/staff');
    return <DrillPerson>[
      for (final p
          in (body is Map ? body['people'] as List? : null) ?? const [])
        if (p is Map)
          (
            userId: _int(p['user_id']) ?? 0,
            name: '${p['full_name'] ?? ''}',
            ackedAt: null,
            hasDevice: p['has_device'] != false,
          ),
    ];
  }

  Future<void> end(int id) => api.post('/drills/$id/end');

  Future<void> ack(int id) => api.post('/drills/$id/ack');

  Future<({int total, int safe, List<DrillPerson> people})> roster(
    int id,
  ) async {
    final body = await api.get('/drills/$id/roster');
    final map = body is Map ? body : const {};
    return (
      total: _int(map['total']) ?? 0,
      safe: _int(map['safe']) ?? 0,
      people: <DrillPerson>[
        for (final p in (map['people'] as List?) ?? const [])
          if (p is Map)
            (
              userId: _int(p['user_id']) ?? 0,
              name: '${p['full_name'] ?? ''}',
              ackedAt: DateTime.tryParse('${p['acked_at']}')?.toLocal(),
              hasDevice: p['has_device'] != false,
            ),
      ],
    );
  }
}

String drillSoundLabel(AppLocalizations l, DrillSound sound) => switch (sound) {
  DrillSound.long => l.drillSoundLong,
  DrillSound.short => l.drillSoundShort,
  DrillSound.beep => l.drillSoundBeep,
};

/// Full red screen while a drill runs: the message and **I'm safe**. Closes
/// itself when the drill ends.
class DrillAlarmScreen extends StatefulWidget {
  const DrillAlarmScreen({
    super.key,
    required this.api,
    required this.drill,
    required this.silence,
  });

  final DrillApi api;
  final Drill drill;

  /// Stops this phone's alarm sound.
  final Future<void> Function() silence;

  @override
  State<DrillAlarmScreen> createState() => _DrillAlarmScreenState();
}

class _DrillAlarmScreenState extends State<DrillAlarmScreen> {
  Timer? _poll;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _poll = Timer.periodic(const Duration(seconds: 5), (_) => _check());
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _check() async {
    try {
      final now = await widget.api.active();
      if (!mounted) return;
      if (now.drill?.id != widget.drill.id || now.acked) {
        await widget.silence();
        if (mounted) Navigator.of(context).pop();
      }
    } catch (_) {
      // Offline: keep showing it.
    }
  }

  Future<void> _safe() async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await widget.api.ack(widget.drill.id);
      await widget.silence();
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        toast(context, errorText(e, l.drillAckFailed));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    const red = Color(0xFFDC2626);
    return PopScope(
      // Answer or wait for the end; Back doesn't hide it.
      canPop: false,
      child: Scaffold(
        backgroundColor: red,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                const Icon(
                  Icons.campaign_rounded,
                  size: 96,
                  color: Colors.white,
                ),
                const SizedBox(height: 16),
                Text(
                  l.drillTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.drill.message.isEmpty
                      ? l.drillDefaultMessage
                      : widget.drill.message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                ),
                if (widget.drill.startedByName.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    widget.drill.startedByName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
                const Spacer(),
                FilledButton(
                  key: const ValueKey('drill-safe'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: red,
                    minimumSize: const Size.fromHeight(64),
                    textStyle: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  onPressed: _busy ? null : _safe,
                  child: _busy
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 3),
                        )
                      : Text(l.drillSafe),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Superadmins: start a drill with a sound, then watch who answered and end
/// it.
class DrillAdminPage extends StatefulWidget {
  const DrillAdminPage({super.key, required this.api});

  final DrillApi api;

  @override
  State<DrillAdminPage> createState() => _DrillAdminPageState();
}

class _DrillAdminPageState extends State<DrillAdminPage> {
  final _message = TextEditingController();
  DrillSound _sound = DrillSound.long;
  bool _test = false;
  List<DrillPerson>? _staff;
  DrillPerson? _testPerson;
  Drill? _drill;
  ({int total, int safe, List<DrillPerson> people})? _roster;
  bool _loaded = false;
  bool _busy = false;
  Object? _error;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _load();
    _poll = Timer.periodic(const Duration(seconds: 5), (_) {
      if (_drill != null) _load();
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    _message.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final now = await widget.api.active();
      final roster = now.drill == null
          ? null
          : await widget.api.roster(now.drill!.id);
      if (!mounted) return;
      setState(() {
        _drill = now.drill;
        _roster = roster;
        _loaded = true;
        _error = null;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _loaded = true;
          _error = _drill == null ? e : null;
        });
      }
    }
  }

  Future<void> _setTest(bool on) async {
    setState(() => _test = on);
    if (!on || _staff != null) return;
    final l = AppLocalizations.of(context);
    try {
      final staff = await widget.api.staff();
      if (mounted) setState(() => _staff = staff);
    } catch (e) {
      if (!mounted) return;
      setState(() => _test = false);
      toast(context, errorText(e, l.drillStaffFailed));
    }
  }

  Future<void> _start() async {
    final l = AppLocalizations.of(context);
    final person = _test ? _testPerson : null;
    if (_test && person == null) {
      toast(context, l.drillTestPick);
      return;
    }
    final ok = await confirmDialog(
      context,
      title: person == null
          ? l.drillStartConfirmTitle
          : l.drillTestConfirmTitle,
      message: person == null
          ? l.drillStartConfirmBody
          : l.drillTestConfirmBody(person.name),
      confirmLabel: l.drillStart,
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      await widget.api.start(_sound, _message.text, testUserId: person?.userId);
      await _load();
    } catch (e) {
      if (mounted) toast(context, errorText(e, l.drillStartFailed));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _end() async {
    final l = AppLocalizations.of(context);
    final drill = _drill;
    if (drill == null) return;
    setState(() => _busy = true);
    try {
      await widget.api.end(drill.id);
      _message.clear();
      await _load();
    } catch (e) {
      if (mounted) toast(context, errorText(e, l.drillEndFailed));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SubPage(
      title: l.drillAdminTitle,
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? ErrorState(error: _error!, onRetry: _load)
          : _drill == null
          ? _startForm(l)
          : _running(l, _drill!),
    );
  }

  Widget _startForm(AppLocalizations l) {
    final colors = appColorsOf(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l.drillAdminHint, style: TextStyle(color: colors.mutedText)),
        const SizedBox(height: 16),
        Text(l.drillSound, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final sound in DrillSound.values)
              ChoiceChip(
                key: ValueKey('drill-sound-${sound.name}'),
                label: Text(drillSoundLabel(l, sound)),
                selected: _sound == sound,
                onSelected: (_) => setState(() => _sound = sound),
              ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          key: const ValueKey('drill-message'),
          controller: _message,
          maxLength: 200,
          maxLines: 3,
          minLines: 1,
          decoration: InputDecoration(
            labelText: l.drillMessage,
            hintText: l.drillDefaultMessage,
            border: const OutlineInputBorder(),
          ),
        ),
        SwitchListTile(
          key: const ValueKey('drill-test'),
          contentPadding: EdgeInsets.zero,
          title: Text(l.drillTestSend),
          subtitle: Text(l.drillTestHint),
          value: _test,
          onChanged: _busy ? null : _setTest,
        ),
        if (_test)
          _staff == null
              ? const Padding(
                  padding: EdgeInsets.all(8),
                  child: Center(child: CircularProgressIndicator()),
                )
              : DropdownMenu<DrillPerson>(
                  key: const ValueKey('drill-test-person'),
                  expandedInsets: EdgeInsets.zero,
                  enableFilter: true,
                  requestFocusOnTap: true,
                  label: Text(l.drillTestPerson),
                  initialSelection: _testPerson,
                  onSelected: (p) => setState(() => _testPerson = p),
                  dropdownMenuEntries: [
                    for (final p in _staff!)
                      DropdownMenuEntry(
                        value: p,
                        label: p.name,
                        labelWidget: p.hasDevice
                            ? null
                            : Text('${p.name} · ${l.drillNoDevice}'),
                      ),
                  ],
                ),
        const SizedBox(height: 16),
        FilledButton.icon(
          key: const ValueKey('drill-start'),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFDC2626),
            minimumSize: const Size.fromHeight(52),
          ),
          onPressed: _busy ? null : _start,
          icon: const Icon(Icons.campaign_rounded),
          label: Text(l.drillStart),
        ),
      ],
    );
  }

  Widget _running(AppLocalizations l, Drill drill) {
    final colors = appColorsOf(context);
    final roster = _roster;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: const Color(0xFFDC2626),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (drill.testUserName != null)
                Text(
                  l.drillTestRunning(drill.testUserName!),
                  key: const ValueKey('drill-test-running'),
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
              Text(
                l.drillRunning(drillSoundLabel(l, drill.sound)),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (roster != null)
                Text(
                  l.drillSafeCount(roster.safe, roster.total),
                  key: const ValueKey('drill-safe-count'),
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
              const SizedBox(height: 10),
              FilledButton(
                key: const ValueKey('drill-end'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFFDC2626),
                ),
                onPressed: _busy ? null : _end,
                child: Text(l.drillEnd),
              ),
            ],
          ),
        ),
        Expanded(
          child: roster == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  children: [
                    for (final p in roster.people)
                      ListTile(
                        dense: true,
                        leading: Icon(
                          p.ackedAt != null
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          color: p.ackedAt != null
                              ? const Color(0xFF059669)
                              : colors.mutedText,
                        ),
                        title: Text(p.name),
                        subtitle: p.hasDevice
                            ? null
                            : Text(
                                l.drillNoDevice,
                                style: const TextStyle(
                                  color: Color(0xFFB45309),
                                ),
                              ),
                        trailing: p.ackedAt == null
                            ? null
                            : Text(
                                TimeOfDay.fromDateTime(
                                  p.ackedAt!,
                                ).format(context),
                              ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
