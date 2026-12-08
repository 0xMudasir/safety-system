import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/network/api_failure.dart';
import 'package:safetysystem/core/platform/sms_sender.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';
import 'package:safetysystem/features/alerts/domain/alert_orchestrator.dart';
import 'package:safetysystem/features/alerts/presentation/alert_retry_controller.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_controller.dart';

import '../../../support/account_harness.dart';
import '../../../support/account_stage.dart';
import '../../../support/counting_ids.dart';
import '../../../support/database_rows.dart';
import '../../../support/fake_alert_channels.dart';
import '../../../support/fake_timers.dart';
import '../../../support/recording_alert_sync.dart';
import '../../../support/recording_local_alerts.dart';
import '../../../support/recording_logger.dart';

void main() {
  late AccountHarness harness;
  late FakeTimers timers;
  late String userId;

  setUp(() async {
    harness = AccountHarness();
    harness.auth.addAccount(email: testEmail, password: testPassword);
    harness.auth.restoreSignIn(testEmail);
    userId = harness.auth.currentUser!.id;
    await harness.database
        .into(harness.database.users)
        .insert(aUser(id: userId));
    await harness.database
        .into(harness.database.trustedContacts)
        .insert(aContact(ownerUserId: userId));
    timers = FakeTimers();
  });
  tearDown(() => harness.close());

  ProviderContainer newContainer() {
    final container = ProviderContainer(
      overrides: [
        ...harness.overrides,
        accountAt(AccountStage.signedIn),
        clockProvider.overrideWithValue(harness.clock),
        timerStarterProvider.overrideWithValue(timers.start),
        appLoggerProvider.overrideWithValue(harness.logger),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  /// The retries follow the emergencies, as from start-up, and an SOS starts
  /// one. Its first round goes to the harness's communicator, which alerts
  /// no one, so the contact still waits.
  Future<ProviderContainer> startEmergency() async {
    final container = newContainer()..read(alertRetryProvider);
    await container.read(emergencyProvider.notifier).activateSos();
    await pumpEventQueue();
    return container;
  }

  /// The phone has neither internet nor SMS.
  void noChannel() {
    harness.connectivity.disconnect();
    harness.smsAlerts.available = false;
  }

  Future<void> fireRetry() async {
    timers.active!.fire();
    await pumpEventQueue();
  }

  group('AlertRetryController (FR-25, A5.8)', () {
    test('FR-25 A5.8 the first retry comes 5 s after the emergency starts, '
        "and reaches the contact the first round didn't", () async {
      final container = await startEmergency();
      expect(timers.active?.wait, const Duration(seconds: 5));
      harness.pushAlerts.results = [pushedTo('contact-1')];

      await fireRetry();

      expect(harness.pushAlerts.attempts, hasLength(1));
      expect(container.read(alertRetryProvider), isFalse);
      expect(timers.active, isNull);
    });

    test('FR-25 A5.8 each round that leaves a contact waiting doubles the '
        'wait, up to 5 min, with no limit on rounds', () async {
      noChannel();
      final container = await startEmergency();
      final waits = <Duration>[];

      for (var round = 0; round < 9; round++) {
        waits.add(timers.active!.wait);
        await fireRetry();
      }

      expect(waits, [
        for (final seconds in [5, 10, 20, 40, 80, 160, 300, 300, 300])
          Duration(seconds: seconds),
      ]);
      expect(timers.active, isNotNull);
      expect(container.read(alertRetryProvider), isTrue);
    });

    test('FR-25 FR-48 when the connection comes back, the retry goes at once '
        'and the contact is reached', () async {
      noChannel();
      final container = await startEmergency();
      await fireRetry();
      expect(container.read(alertRetryProvider), isTrue);
      harness.pushAlerts.results = [pushedTo('contact-1')];

      harness.connectivity.connect();
      await pumpEventQueue();

      expect(harness.pushAlerts.attempts, hasLength(1));
      expect(container.read(alertRetryProvider), isFalse);
      expect(timers.active, isNull);
    });

    test('FR-48 a connection that was there all along starts no retry, nor '
        'does a lost one', () async {
      await startEmergency();

      harness.connectivity
        ..connect()
        ..disconnect();
      await pumpEventQueue();

      expect(harness.pushAlerts.attempts, isEmpty);
      expect(harness.smsAlerts.sentTo, isEmpty);
    });

    test('FR-25 the retries stop when the emergency ends, and a new one '
        'starts them again from 5 s', () async {
      noChannel();
      final container = await startEmergency();
      await fireRetry();
      await fireRetry();
      final controller = container.read(emergencyProvider.notifier);

      await controller.endEmergency();
      await pumpEventQueue();
      expect(container.read(alertRetryProvider), isFalse);
      expect(timers.active, isNull);
      harness.connectivity.connect();
      await pumpEventQueue();
      expect(harness.pushAlerts.attempts, isEmpty);

      await controller.activateSos();
      expect(timers.active?.wait, const Duration(seconds: 5));
      await pumpEventQueue();
      harness.connectivity.connect();
      await pumpEventQueue();
      expect(harness.pushAlerts.attempts, isEmpty);
    });

    test('FR-3 FR-25 a discreet emergency that shows later keeps its '
        'retries where they were', () async {
      noChannel();
      final container = newContainer()..read(alertRetryProvider);
      final controller = container.read(emergencyProvider.notifier);
      for (var tap = 0; tap < AppConstants.discreetSosTaps; tap++) {
        await controller.discreetTap();
      }
      await pumpEventQueue();
      await fireRetry();
      await fireRetry();

      harness.foreground.resume();
      await pumpEventQueue();

      expect(container.read(emergencyProvider), isA<EmergencyActive>());
      expect(timers.active?.wait, const Duration(seconds: 20));
    });

    test('FR-25 a retry under way when the emergency ends schedules no more, '
        'and nothing shows as waiting', () async {
      harness.connectivity.disconnect();
      final container = await startEmergency();
      harness.smsAlerts
        ..outcomeOf['contact-1'] = SmsOutcome.failed
        ..whileSending = (_) =>
            container.read(emergencyProvider.notifier).endEmergency();

      await fireRetry();

      expect(harness.smsAlerts.sentTo, hasLength(1));
      expect(container.read(alertRetryProvider), isFalse);
      expect(timers.active, isNull);
    });

    test('FR-25 the retries go on while no screen shows them, as for a '
        'discreet emergency', () async {
      final container = newContainer()..read(alertRetryProvider);
      container.listen(alertRetryProvider, (_, _) {}).close();

      await container.read(emergencyProvider.notifier).activateSos();

      expect(timers.active?.wait, const Duration(seconds: 5));
    });

    test('FR-25 REL-2 after a restart with an emergency going on, its alerts '
        'are retried', () async {
      await harness.incidents.save(
        userId,
        Incident(
          id: 'incident-1',
          trigger: IncidentTrigger.manual,
          startedAt: testTime,
        ),
      );
      final container = newContainer();
      await container.read(emergencyProvider.notifier).restore();
      container.read(alertRetryProvider);
      harness.pushAlerts.results = [pushedTo('contact-1')];

      await fireRetry();

      expect(harness.pushAlerts.attempts.single.incident.id, 'incident-1');
    });

    test('FR-25 a round that fails is logged, and the next one follows as '
        'after a contact was not reached', () async {
      harness.alerts = AlertOrchestrator(
        local: RecordingLocalAlerts()..failReads = true,
        connectivity: harness.connectivity,
        push: FakePushAlertChannel(),
        sms: FakeSmsAlertChannel(),
        sync: RecordingAlertSync(),
        ids: CountingIds('alert'),
        clock: harness.clock,
        logger: harness.logger,
      );
      final container = await startEmergency();

      await fireRetry();

      expect(container.read(alertRetryProvider), isTrue);
      expect(timers.active?.wait, const Duration(seconds: 10));
      expect(
        harness.logger.entries.where((entry) => entry.$1 == LogLevel.error),
        [(LogLevel.error, 'The emergency alerts could not be retried')],
      );
    });

    test("FR-25 a connection the phone can't follow is logged, and the "
        'retries go on by time', () async {
      noChannel();
      await startEmergency();

      harness.connectivity.fail();
      await fireRetry();

      expect(timers.active?.wait, const Duration(seconds: 10));
      expect(
        harness.logger.entries.map((entry) => entry.$2),
        contains('The phone could not tell if its connection changed'),
      );
    });

    test('FR-25 BR-5 offline, the retry goes by SMS when the phone can send '
        'one', () async {
      harness.connectivity.disconnect();
      harness.smsAlerts.available = false;
      final container = await startEmergency();
      await fireRetry();

      harness.smsAlerts.available = true;
      await fireRetry();

      expect(harness.smsAlerts.sentTo.single.trustedContactId, 'contact-1');
      expect(harness.alertSync.queued.single.status, AlertStatus.successful);
      expect(container.read(alertRetryProvider), isFalse);
      expect(harness.pushAlerts.attempts, isEmpty);
      expect(harness.pushAlerts.failure, isNull);
    });

    test('FR-22 online, a push the backend refuses leaves the contact '
        'waiting', () async {
      harness.smsAlerts.available = false;
      harness.pushAlerts.failure = ApiUnreachable(Exception('Timed out.'));
      final container = await startEmergency();

      await fireRetry();

      expect(harness.pushAlerts.attempts, hasLength(1));
      expect(container.read(alertRetryProvider), isTrue);
    });
  });
}
