import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Alarm sounds the app ships with (`res/raw/drill_<name>.wav`). The server
/// sends one of these names with a drill.
enum DrillSound { siren, bell, horn, beep }

DrillSound drillSoundOf(String? name) => DrillSound.values.firstWhere(
  (s) => s.name == name,
  orElse: () => DrillSound.siren,
);

/// Rings and silences the drill alarm. Static so the background push isolate
/// can use it with no app in memory.
class DrillAlarm {
  static const notificationId = 911;
  static const payload = 'drill';

  /// Android's FLAG_INSISTENT: the sound repeats until the notification goes.
  static const _insistent = 4;

  /// A channel's sound and Do Not Disturb bypass are fixed when it is made,
  /// so each sound has its own channel, and a second one once the user has
  /// let the app through Do Not Disturb.
  static String channelId(DrillSound sound, {required bool dnd}) =>
      'drill_${sound.name}${dnd ? '_dnd' : ''}';

  static Future<void> ring(
    FlutterLocalNotificationsPlugin local, {
    required DrillSound sound,
    required String title,
    required String body,
  }) async {
    final android = local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return;
    final dnd = await android.hasNotificationPolicyAccess() ?? false;
    final tone = RawResourceAndroidNotificationSound('drill_${sound.name}');
    final channel = AndroidNotificationChannel(
      channelId(sound, dnd: dnd),
      'Drill alarm (${sound.name})',
      description: 'School-wide drill alarms.',
      importance: Importance.max,
      bypassDnd: dnd,
      sound: tone,
      audioAttributesUsage: AudioAttributesUsage.alarm,
    );
    await android.createNotificationChannel(channel);
    await local.show(
      id: notificationId,
      title: title,
      body: body,
      payload: payload,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          importance: Importance.max,
          priority: Priority.max,
          sound: tone,
          channelBypassDnd: dnd,
          audioAttributesUsage: AudioAttributesUsage.alarm,
          category: AndroidNotificationCategory.alarm,
          visibility: NotificationVisibility.public,
          ongoing: true,
          autoCancel: false,
          color: const Color(0xFFDC2626),
          additionalFlags: Int32List.fromList([_insistent]),
          icon: '@mipmap/launcher_icon',
        ),
      ),
    );
  }

  static Future<void> stop(FlutterLocalNotificationsPlugin local) =>
      local.cancel(id: notificationId);

  /// The alarm's title in the app's language. The background isolate has no
  /// localizations, so it reads the saved language itself.
  static String title(String? language) => switch (language) {
    'uz' => '🚨 Mashq signali',
    'ru' => '🚨 Учебная тревога',
    _ => '🚨 Drill alarm',
  };

  static String fallbackBody(String? language) => switch (language) {
    'uz' => 'Ilovani oching va «Men xavfsizman» ni bosing.',
    'ru' => 'Откройте приложение и нажмите «Я в безопасности».',
    _ => "Open the app and tap I'm safe.",
  };

  /// Rings or silences for a drill push; false when [data] isn't one.
  static Future<bool> handlePush(
    FlutterLocalNotificationsPlugin local,
    Map<String, dynamic> data, {
    String? language,
  }) async {
    switch (data['type']) {
      case 'drill':
        final message = '${data['message'] ?? ''}'.trim();
        await ring(
          local,
          sound: drillSoundOf(data['sound'] as String?),
          title: title(language),
          body: message.isEmpty ? fallbackBody(language) : message,
        );
        return true;
      case 'drill_end':
        await stop(local);
        return true;
    }
    return false;
  }
}
