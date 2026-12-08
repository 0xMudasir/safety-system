import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/core/platform/local_notifications.dart';
import 'package:safetysystem/core/platform/push_messaging.dart';
import 'package:safetysystem/features/push/domain/received_push.dart';

/// The texts of a push's notification, in the user's language (UI-6).
abstract interface class PushNoticeTexts {
  String get channelName;
  String get channelDescription;
  String title(ReceivedPush push);
  String body(ReceivedPush push);
}

/// Shows the notification for each push from the backend, whether the app is
/// on screen, in the background or closed (FR-22, CI-4). Tapping it opens
/// SCR-20 for the incident, whose ID it carries.
final class PushNotifier {
  const PushNotifier({
    required this._notifications,
    required this._texts,
    required this._logger,
  });

  final LocalNotifications _notifications;
  final PushNoticeTexts _texts;
  final AppLogger _logger;

  Future<void> show(PushData data) async {
    final push = ReceivedPush.of(data);
    if (push == null) {
      _logger.warn('Push not understood, so not shown');
      return;
    }
    await _notifications.show(
      AppNotification(
        id: notificationIdFor(push.incidentId),
        channel: NotificationChannel.emergencyAlerts,
        channelName: _texts.channelName,
        channelDescription: _texts.channelDescription,
        title: _texts.title(push),
        body: _texts.body(push),
        payload: push.incidentId,
      ),
    );
  }
}
