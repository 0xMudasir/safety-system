import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// The kinds of notification the app shows. On Android each is a channel the
/// user can see in the phone's settings.
enum NotificationChannel {
  /// Pushes about a person's emergency: they need help, or they are safe
  /// (FR-22, FR-1).
  emergencyAlerts('emergency_alerts');

  const NotificationChannel(this.id);

  /// The Android channel ID, which never changes once released.
  final String id;
}

/// One notification, with every text in the user's language (UI-6).
final class AppNotification {
  const AppNotification({
    required this.id,
    required this.channel,
    required this.channelName,
    required this.channelDescription,
    required this.title,
    required this.body,
  });

  /// A later notification with the same ID replaces this one.
  final int id;
  final NotificationChannel channel;
  final String channelName;
  final String channelDescription;
  final String title;
  final String body;
}

/// Shows notifications on the phone (DECISIONS A3.10).
abstract interface class LocalNotifications {
  Future<void> show(AppNotification notification);
}

/// [LocalNotifications] over `flutter_local_notifications`.
final class PluginLocalNotifications implements LocalNotifications {
  PluginLocalNotifications([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  /// The white shield in the status bar (`res/drawable/ic_notification.xml`).
  static const _androidIcon = 'ic_notification';

  final FlutterLocalNotificationsPlugin _plugin;
  Future<void>? _initialized;

  @override
  Future<void> show(AppNotification notification) async {
    await (_initialized ??= _initialize());
    await _plugin.show(
      id: notification.id,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          notification.channel.id,
          notification.channelName,
          channelDescription: notification.channelDescription,
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(
          presentBanner: true,
          presentList: true,
          presentSound: true,
        ),
      ),
    );
  }

  /// The permission is asked for during onboarding (FR-50), never here.
  // TODO(C2): open SCR-20 when an emergency notification is tapped.
  Future<void> _initialize() => _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings(_androidIcon),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
  );
}
