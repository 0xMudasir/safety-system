import 'dart:async';

import 'package:safetysystem/core/platform/local_notifications.dart';

/// Keeps each notification shown, and each one taken away, for tests to
/// check; [tap] taps one.
final class RecordingNotifications implements LocalNotifications {
  final shown = <AppNotification>[];
  final cancelled = <int>[];
  final _taps = StreamController<String>.broadcast(sync: true);

  /// The payload of the notification whose tap started the app.
  String? launchPayload;

  @override
  Future<void> show(AppNotification notification) async =>
      shown.add(notification);

  @override
  Future<void> cancel(int id) async => cancelled.add(id);

  @override
  Stream<String> get taps => _taps.stream;

  @override
  Future<String?> launchTap() async => launchPayload;

  /// The user taps a notification with [payload] while the app runs.
  void tap(String payload) => _taps.add(payload);

  Future<void> close() => _taps.close();
}
