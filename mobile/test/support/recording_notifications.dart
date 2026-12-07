import 'package:safetysystem/core/platform/local_notifications.dart';

/// Keeps each notification shown, and each one taken away, for tests to
/// check.
final class RecordingNotifications implements LocalNotifications {
  final shown = <AppNotification>[];
  final cancelled = <int>[];

  @override
  Future<void> show(AppNotification notification) async =>
      shown.add(notification);

  @override
  Future<void> cancel(int id) async => cancelled.add(id);
}
