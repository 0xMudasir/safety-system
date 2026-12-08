import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/platform/local_notifications.dart';
import 'package:safetysystem/features/push/domain/push_notifier.dart';
import 'package:safetysystem/features/push/domain/received_push.dart';

import '../../../support/recording_logger.dart';
import '../../../support/recording_notifications.dart';

final class _Texts implements PushNoticeTexts {
  @override
  String get channelName => 'channel name';

  @override
  String get channelDescription => 'channel description';

  @override
  String title(ReceivedPush push) => '${push.event.name} ${push.ownerName}';

  @override
  String body(ReceivedPush push) => '${push.event.name} body';
}

const _alert = {
  'event': 'emergency_alert',
  'incidentId': 'incident-1',
  'ownerName': 'Ayesha Khan',
  'latitude': '33.6844',
  'longitude': '73.0479',
  'accuracyMeters': '12',
};

const _safe = {
  'event': 'user_safe',
  'incidentId': 'incident-1',
  'ownerName': 'Ayesha Khan',
};

void main() {
  late RecordingNotifications notifications;
  late RecordingLogger logger;
  late PushNotifier notifier;

  setUp(() {
    notifications = RecordingNotifications();
    logger = RecordingLogger();
    notifier = PushNotifier(
      notifications: notifications,
      texts: _Texts(),
      logger: logger,
    );
  });

  group('PushNotifier (FR-22, CI-4)', () {
    test('FR-22 an emergency alert is shown on the emergency alerts '
        'channel, in the texts given', () async {
      await notifier.show(_alert);

      final shown = notifications.shown.single;
      expect(shown.channel, NotificationChannel.emergencyAlerts);
      expect(shown.channelName, 'channel name');
      expect(shown.channelDescription, 'channel description');
      expect(shown.title, 'emergencyAlert Ayesha Khan');
      expect(shown.body, 'emergencyAlert body');
      expect(shown.id, notificationIdFor('incident-1'));
    });

    test('FR-1 "is safe" replaces "needs help" for the same emergency, and '
        'another emergency has its own notification', () async {
      await notifier.show(_alert);
      await notifier.show(_safe);
      await notifier.show({..._alert, 'incidentId': 'incident-2'});

      final [alert, safe, other] = notifications.shown;
      expect(safe.title, 'userSafe Ayesha Khan');
      expect(safe.id, alert.id);
      expect(other.id, isNot(alert.id));
    });

    test('FR-22 FR-24 tapping either notification gives the app the '
        'incident, to open SCR-20', () async {
      await notifier.show(_alert);
      await notifier.show(_safe);

      expect(notifications.shown.map((shown) => shown.payload), [
        'incident-1',
        'incident-1',
      ]);
    });

    test('CI-4 a push the app does not understand shows nothing, and is '
        'logged', () async {
      await notifier.show({'event': 'journey_shared'});

      expect(notifications.shown, isEmpty);
      expect(logger.entries, [
        (LogLevel.warn, 'Push not understood, so not shown'),
      ]);
    });
  });
}
