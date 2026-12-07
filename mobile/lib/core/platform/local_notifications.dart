import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// The kinds of notification the app shows. On Android each is a channel the
/// user can see in the phone's settings.
enum NotificationChannel {
  /// Pushes about a person's emergency: they need help, or they are safe
  /// (FR-22, FR-1).
  emergencyAlerts('emergency_alerts'),

  /// The safety check asking the user if they are safe, while the app is
  /// not on screen (FR-5).
  safetyChecks('safety_checks');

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

  /// Takes away the notification [id], if it is still shown.
  Future<void> cancel(int id);
}

/// One notification per record, such as an incident: a later notification
/// for the same record replaces it. The same ID every time, in every isolate
/// (FNV-1a, 31 bits).
int notificationIdFor(String recordId) {
  const offsetBasis = 0x811c9dc5;
  const prime = 0x01000193;
  const thirtyTwoBits = 0xffffffff;
  const thirtyOneBits = 0x7fffffff;
  var hash = offsetBasis;
  for (final codeUnit in recordId.codeUnits) {
    hash = ((hash ^ codeUnit) * prime) & thirtyTwoBits;
  }
  return hash & thirtyOneBits;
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

  @override
  Future<void> cancel(int id) async {
    await (_initialized ??= _initialize());
    await _plugin.cancel(id: id);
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
