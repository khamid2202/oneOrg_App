import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../l10n/generated/app_localizations.dart';

/// Profile → Preferences: let drill alarms ring through Do Not Disturb.
/// Android only; Android opens its own settings screen for the switch.
class DrillDndTile extends StatefulWidget {
  const DrillDndTile({super.key});

  @override
  State<DrillDndTile> createState() => _DrillDndTileState();
}

class _DrillDndTileState extends State<DrillDndTile>
    with WidgetsBindingObserver {
  // Only on Android: elsewhere the plugin isn't set up.
  final _android = !kIsWeb && Platform.isAndroid
      ? FlutterLocalNotificationsPlugin()
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
      : null;
  bool? _allowed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Back from Android's settings screen.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    try {
      final allowed = await _android?.hasNotificationPolicyAccess();
      if (mounted) setState(() => _allowed = allowed);
    } catch (_) {
      // Leave it hidden.
    }
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb || !Platform.isAndroid || _allowed == null) {
      return const SizedBox.shrink();
    }
    final l = AppLocalizations.of(context);
    return SwitchListTile(
      key: const ValueKey('drill-dnd'),
      contentPadding: EdgeInsets.zero,
      secondary: const Icon(Icons.campaign_rounded, color: Color(0xFFDC2626)),
      title: Text(l.drillDndTitle),
      subtitle: Text(l.drillDndHint),
      value: _allowed!,
      // Android's own screen grants or takes it back.
      onChanged: (_) => _android?.requestNotificationPolicyAccess(),
    );
  }
}
