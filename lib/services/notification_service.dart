import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Thin wrapper around flutter_local_notifications.
abstract class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static const _channelId = 'silent_sync_channel';
  static const _channelName = 'Silent Sync';
  static const _notificationId = 1;

  static Future<void> initialize() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(settings);

    // Create the notification channel (Android 8+)
    const channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: 'Silent Sync status notifications',
      importance: Importance.low,
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  /// Shows (or updates) the persistent sync notification.
  static Future<void> showSyncNotification({
    required String title,
    required String body,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      importance: Importance.low,
      priority: Priority.low,
      ongoing: true,
      autoCancel: false,
      icon: '@mipmap/ic_launcher',
    );
    const details = NotificationDetails(android: androidDetails);
    await _plugin.show(_notificationId, title, body, details);
  }

  /// Cancels the sync notification.
  static Future<void> cancelSyncNotification() async {
    await _plugin.cancel(_notificationId);
  }
}
