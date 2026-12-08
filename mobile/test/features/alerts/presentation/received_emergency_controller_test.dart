import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/network/api_failure.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/core/platform/push_messaging.dart';
import 'package:safetysystem/features/alerts/alerts_providers.dart';
import 'package:safetysystem/features/alerts/domain/received_emergency.dart';
import 'package:safetysystem/features/alerts/presentation/received_emergency_controller.dart';

import '../../../support/database_rows.dart';
import '../../../support/fake_push_messaging.dart';
import '../../../support/fake_received_emergencies.dart';
import '../../../support/fake_timers.dart';
import '../../../support/recording_logger.dart';

const _incidentId = 'incident-1';

ReceivedEmergency _emergency({double latitude = 33.6844}) => ReceivedEmergency(
  incidentId: _incidentId,
  userName: 'Sara Owner',
  startedAt: testTime,
  latestLocation: LocationFix(
    latitude: latitude,
    longitude: 73.0479,
    accuracyMeters: 12,
    recordedAt: testTime,
  ),
);

PushData _push(String event, {String incidentId = _incidentId}) => {
  'event': event,
  'incidentId': incidentId,
  'ownerName': 'Sara Owner',
};

void main() {
  late FakeReceivedEmergencies emergencies;
  late FakePushMessaging messaging;
  late FakeTimers timers;
  late ProviderContainer container;
  late ProviderSubscription<ReceivedEmergencyView> screen;

  setUp(() {
    emergencies = FakeReceivedEmergencies()..going = [_emergency()];
    messaging = FakePushMessaging();
    timers = FakeTimers();
    container = ProviderContainer(
      overrides: [
        pushMessagingProvider.overrideWithValue(messaging),
        timerStarterProvider.overrideWithValue(timers.start),
        receivedEmergencyReaderProvider.overrideWithValue(
          ReceivedEmergencyReader(
            emergencies: emergencies,
            logger: RecordingLogger(),
          ),
        ),
      ],
    );
  });
  tearDown(() async {
    container.dispose();
    await messaging.close();
  });

  /// SCR-20 opens for [_incidentId] and gets the backend's first answer.
  Future<void> openScreen() async {
    screen = container.listen(
      receivedEmergencyProvider(_incidentId),
      (_, _) {},
    );
    await pumpEventQueue();
  }

  ReceivedEmergencyView shown() => screen.read();

  ReceivedEmergencyController controller() =>
      container.read(receivedEmergencyProvider(_incidentId).notifier);

  group('ReceivedEmergencyController (FR-24, API-21, A5.7)', () {
    test(
      'FR-24 SCR-20 loads, then shows the emergency the backend lists',
      () async {
        screen = container.listen(
          receivedEmergencyProvider(_incidentId),
          (_, _) {},
        );
        expect(shown(), isA<ReceivedEmergencyLoading>());

        await pumpEventQueue();

        expect(shown(), ReceivedEmergencyOngoing(_emergency()));
        expect(emergencies.requests, 1);
      },
    );

    test('A5.7 FR-24 while SCR-20 is open, the emergency is asked for again '
        'every 15 s', () async {
      await openScreen();
      expect(timers.active?.wait, AppConstants.receivedEmergencyRefresh);
      expect(
        AppConstants.receivedEmergencyRefresh,
        const Duration(seconds: 15),
      );

      emergencies.going = [_emergency(latitude: 33.7)];
      timers.active!.fire();
      await pumpEventQueue();

      expect(emergencies.requests, 2);
      expect(shown(), ReceivedEmergencyOngoing(_emergency(latitude: 33.7)));
      expect(timers.active?.wait, AppConstants.receivedEmergencyRefresh);
      expect(timers.started, hasLength(2));
    });

    test(
      'BR-7 once the emergency is over, it is no longer asked for',
      () async {
        await openScreen();

        emergencies.going = [];
        timers.active!.fire();
        await pumpEventQueue();

        expect(shown(), isA<ReceivedEmergencyOver>());
        expect(timers.active, isNull);
        expect(emergencies.requests, 2);
      },
    );

    test('FR-24 without a connection, it keeps what it showed and keeps '
        'asking', () async {
      await openScreen();

      emergencies.failure = const ApiUnreachable('offline');
      timers.active!.fire();
      await pumpEventQueue();

      expect(shown(), ReceivedEmergencyOngoing(_emergency(), current: false));
      expect(timers.active?.wait, AppConstants.receivedEmergencyRefresh);

      emergencies.failure = null;
      timers.active!.fire();
      await pumpEventQueue();

      expect(shown(), ReceivedEmergencyOngoing(_emergency()));
    });

    test('FR-24 a push about the emergency asks for it at once, and the '
        'next refresh is 15 s after that', () async {
      await openScreen();
      final before = timers.active!;

      emergencies.going = [_emergency(latitude: 33.7)];
      messaging.receive(_push('emergency_alert'));
      await pumpEventQueue();

      expect(emergencies.requests, 2);
      expect(shown(), ReceivedEmergencyOngoing(_emergency(latitude: 33.7)));
      expect(before.isActive, isFalse);
      expect(timers.active, isNot(same(before)));
      expect(timers.active?.wait, AppConstants.receivedEmergencyRefresh);
    });

    test('FR-1 BR-7 a "safe" push shows the emergency over at once', () async {
      await openScreen();

      emergencies.going = [];
      messaging.receive(_push('user_safe'));
      await pumpEventQueue();

      expect(shown(), isA<ReceivedEmergencyOver>());
      expect(timers.active, isNull);
    });

    test('FR-24 a push about another emergency, or one the app does not '
        'know, asks for nothing', () async {
      await openScreen();

      await receiveOtherPushes(messaging);

      expect(emergencies.requests, 1);
      expect(timers.started, hasLength(1));
    });

    test('FR-24 the backend is asked once at a time', () async {
      await openScreen();
      emergencies.hold = Completer<void>();

      final first = controller().refresh();
      messaging.receive(_push('emergency_alert'));
      final second = controller().refresh();
      emergencies.hold!.complete();
      await Future.wait([first, second]);

      expect(emergencies.requests, 2);
      expect(timers.started.where((timer) => timer.isActive), hasLength(1));
    });

    test('FR-24 closing SCR-20 stops asking, also when an answer comes '
        'after it closed', () async {
      await openScreen();
      emergencies.hold = Completer<void>();
      messaging.receive(_push('emergency_alert'));

      screen.close();
      await pumpEventQueue();
      emergencies.hold!.complete();
      await pumpEventQueue();

      expect(timers.active, isNull);
      messaging.receive(_push('emergency_alert'));
      await pumpEventQueue();
      expect(emergencies.requests, 2);
    });
  });
}

/// Pushes SCR-20 must not react to: another emergency's, and an unknown one.
Future<void> receiveOtherPushes(FakePushMessaging messaging) async {
  messaging
    ..receive(_push('emergency_alert', incidentId: 'incident-2'))
    ..receive({'event': 'journey_shared', 'incidentId': _incidentId});
  await pumpEventQueue();
}
