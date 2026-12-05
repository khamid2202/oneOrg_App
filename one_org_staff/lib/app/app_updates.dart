import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/generated/app_localizations.dart';

/// What Google Play says about a newer version of the app.
enum UpdateState {
  none,
  available,

  /// Already accepted, and left before it finished.
  inProgress,
}

/// How Play's update screen ended.
enum UpdateOutcome { done, declined, failed }

/// Google Play as the update check sees it; replaced in tests.
class PlayStore {
  const PlayStore();

  /// Only Android has in-app updates, and only installs from Play get an
  /// answer.
  Future<UpdateState> check() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return UpdateState.none;
    }
    final info = await InAppUpdate.checkForUpdate();
    return switch (info.updateAvailability) {
      UpdateAvailability.updateAvailable => UpdateState.available,
      UpdateAvailability.developerTriggeredUpdateInProgress =>
        UpdateState.inProgress,
      _ => UpdateState.none,
    };
  }

  /// Play's full-screen update; on success Play restarts the app.
  Future<UpdateOutcome> update() async =>
      switch (await InAppUpdate.performImmediateUpdate()) {
        AppUpdateResult.success => UpdateOutcome.done,
        AppUpdateResult.userDeniedUpdate => UpdateOutcome.declined,
        AppUpdateResult.inAppUpdateFailed => UpdateOutcome.failed,
      };

  Future<void> openPage() async {
    const id = 'com.oneorg.staff';
    try {
      if (await launchUrl(
        Uri.parse('market://details?id=$id'),
        mode: LaunchMode.externalApplication,
      )) {
        return;
      }
    } catch (_) {
      // No Play app to open it; try the browser.
    }
    await launchUrl(
      Uri.parse('https://play.google.com/store/apps/details?id=$id'),
      mode: LaunchMode.externalApplication,
    );
  }
}

/// Offers a newer version when the app opens or comes back. "Remind later"
/// keeps quiet for [remindAfter]. Nothing here may stop the app from opening,
/// so every failure (no internet, not installed from Play) means no offer.
/// The same as the parents app's.
class AppUpdates {
  AppUpdates({
    PlayStore play = const PlayStore(),
    SharedPreferences? preferences,
    DateTime Function()? now,
  }) : _play = play,
       _preferences = preferences,
       _now = now ?? DateTime.now;

  final PlayStore _play;
  SharedPreferences? _preferences;
  final DateTime Function() _now;

  static const remindAfter = Duration(hours: 24);
  static const _snoozedKey = 'update_snoozed';

  bool _busy = false;

  /// Checks Play and, if there is an update, calls [ask]: true is "update
  /// now", false "remind later", null closed without an answer (asks next
  /// time).
  Future<void> run(Future<bool?> Function() ask) async {
    if (_busy) return;
    _busy = true;
    try {
      final state = await _play.check();
      // An update in progress respects the reminder too: backing out of
      // Play's screen resumes the app, which would otherwise open it again.
      if (state == UpdateState.none || await _snoozed()) return;
      if (state == UpdateState.available) {
        final yes = await ask();
        if (yes == false) await _snooze();
        if (yes != true) return;
      }
      await _update();
    } catch (_) {
      // See the class comment.
    } finally {
      _busy = false;
    }
  }

  Future<void> _update() async {
    UpdateOutcome outcome;
    try {
      outcome = await _play.update();
    } catch (_) {
      outcome = UpdateOutcome.failed;
    }
    if (outcome == UpdateOutcome.done) return;
    // Backing out of Play's screen is a "later"; after a failure, don't send
    // them to the Play page again each time they come back.
    await _snooze();
    if (outcome == UpdateOutcome.failed) await _play.openPage();
  }

  Future<SharedPreferences> get _prefs async =>
      _preferences ??= await SharedPreferences.getInstance();

  Future<bool> _snoozed() async {
    final last = DateTime.tryParse((await _prefs).getString(_snoozedKey) ?? '');
    if (last == null) return false;
    final since = _now().difference(last);
    // Negative: the phone's clock was moved back.
    return !since.isNegative && since < remindAfter;
  }

  Future<void> _snooze() async =>
      (await _prefs).setString(_snoozedKey, _now().toUtc().toIso8601String());
}

/// "A new version is available": true to update now, false for later.
Future<bool?> showUpdateDialog(BuildContext context) => showDialog<bool>(
  context: context,
  barrierDismissible: false,
  builder: (context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      icon: Icon(
        Icons.system_update_rounded,
        size: 40,
        color: Theme.of(context).colorScheme.primary,
      ),
      title: Text(l.updateTitle, textAlign: TextAlign.center),
      content: Text(l.updateBody, textAlign: TextAlign.center),
      // Stacked: two long labels don't fit side by side on a phone.
      actions: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l.updateNow),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l.updateLater),
            ),
          ],
        ),
      ],
    );
  },
);
