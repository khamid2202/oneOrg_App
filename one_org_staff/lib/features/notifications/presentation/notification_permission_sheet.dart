import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../application/push_service.dart';
import 'package:one_org_staff/shared/app_toast.dart';

/// Asks the teacher, in the app's own words, before the OS dialog appears.
///
/// The OS prompt is a one-shot on iOS — decline it and only a trip to Settings
/// can undo that — so firing it cold at launch burns the single chance on a
/// user with no idea what they are agreeing to. This sheet explains what the
/// notifications are for first, and only calls
/// [PushService.requestPermission] if they say yes.
///
/// Like the update offer, it comes back on launch until notifications are
/// allowed: "Not now" keeps it away for [PushService.remindAfter]. When the
/// phone blocks them, it offers the phone's notification settings instead.
Future<void> maybeAskForNotificationPermission(
  BuildContext context,
  PushService pushService,
) async {
  // Push starts with the app, often before anyone is signed in, and a
  // registration without a session fails. Home runs this after every sign-in,
  // so send this phone's token again now.
  if (pushService.permission == PushPermission.granted) {
    unawaited(pushService.syncDeviceToken());
  }

  if (pushService.promptSeen) return;

  // A build with no Firebase config cannot ask for anything, and must not
  // spend the once-per-install flag pretending it did — otherwise dropping
  // `google-services.json` in later would find the prompt already burned and
  // push would stay off with no way back but reinstalling.
  if (pushService.permission == PushPermission.unavailable) return;

  if (pushService.permission == PushPermission.granted) return;
  final blocked = pushService.permission == PushPermission.denied;

  final accepted = await showNotificationPermissionSheet(
    context,
    blocked: blocked,
  );
  if (accepted != true) {
    await pushService.markPromptSeen();
    return;
  }

  if (!context.mounted) return;
  // Android can still show its prompt after one refusal; past that, only the
  // phone's settings can turn them on. Coming back rechecks (see PushService).
  final granted = await pushService.requestPermission();
  if (!granted && blocked) {
    await pushService.openSettings();
    return;
  }

  if (!granted && context.mounted) {
    showToast(
      context,
      'Notifications stayed off. You can turn them on from the bell, '
      'any time.',
    );
  }
}

/// The explainer itself. Resolves true when the teacher opts in. [blocked]
/// says notifications were turned off, and offers the phone's settings.
Future<bool?> showNotificationPermissionSheet(
  BuildContext context, {
  bool blocked = false,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    // Deliberately not dismissible by tapping away: a stray tap would count as
    // a decline.
    isDismissible: false,
    enableDrag: false,
    builder: (context) => _NotificationPermissionSheet(blocked: blocked),
  );
}

class _NotificationPermissionSheet extends StatelessWidget {
  const _NotificationPermissionSheet({required this.blocked});

  final bool blocked;

  static const _reasons = [
    (
      Icons.campaign_rounded,
      'Announcements',
      'School-wide notices reach you the moment they go out.',
    ),
    (
      Icons.workspace_premium_rounded,
      'Points and rewards',
      'Know when points land for the students in your classes.',
    ),
    (
      Icons.event_available_rounded,
      'Schedule changes',
      'Lesson and exam updates, without refreshing the app.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final theme = Theme.of(context);

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        decoration: BoxDecoration(
          color: appColorsOf(context).page,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: colors.line),
        ),
        // Scrolls on short screens rather than overflowing.
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    gradient: colors.accent.gradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: colors.accent.solid.withValues(alpha: 0.32),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.notifications_active_rounded,
                    color: Colors.white,
                    size: 34,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                blocked ? 'Notifications are off' : 'Turn on notifications?',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                blocked
                    ? 'Turn them on in your phone\'s settings so school notices '
                          'pop up as they happen.'
                    : 'OneOrg Staff can let you know when something needs you.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.mutedText,
                ),
              ),
              const SizedBox(height: 24),
              for (final (icon, title, subtitle) in _reasons)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: colors.softBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(icon, size: 20, color: colors.softText),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.mutedText,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 4),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: FilledButton.styleFrom(
                  backgroundColor: colors.accent.solid,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  blocked ? 'Open settings' : 'Allow notifications',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                style: TextButton.styleFrom(
                  foregroundColor: colors.mutedText,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Not now'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
