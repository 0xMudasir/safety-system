import 'package:safetysystem/core/platform/local_notifications.dart';

/// Keeps each notification shown, for tests to check.
final class RecordingNotifications implements LocalNotifications {
  final shown = <AppNotification>[];

  @override
  Future<void> show(AppNotification notification) async =>
      shown.add(notification);
}
