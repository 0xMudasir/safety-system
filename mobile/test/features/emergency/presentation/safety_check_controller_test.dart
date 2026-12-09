import 'dart:async';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_controller.dart';

import '../../../support/account_harness.dart';
import '../../../support/account_stage.dart';
import '../../../support/database_rows.dart';
import '../../../support/fake_timers.dart';

/// PER-4: from the escalation to the alert hand-over.
const _per4Limit = Duration(seconds: 3);

/// The user's response time in these tests (BR-2).
const _responseTime = Duration(seconds: 60);

void main() {
  late AccountHarness harness;
  late FakeTimers timers;

  setUp(() async {
    harness = AccountHarness();
    timers = FakeTimers();
    harness.auth.addAccount(email: testEmail, password: testPassword);
    harness.auth.restoreSignIn(testEmail);
    await harness.database
        .into(harness.database.users)
        .insert(aUser(id: harness.auth.currentUser!.id));
  });
  tearDown(() => harness.close());

  ProviderContainer newContainer() {
    final container = ProviderContainer(
      overrides: [
        ...harness.overrides,
        accountAt(AccountStage.signedIn),
        timerStarterProvider.overrideWithValue(timers.start),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<List<IncidentRow>> incidents() =>
      harness.database.select(harness.database.incidents).get();

  List<SafetyCheckOutcome> closedOutcomes() => [
    for (final check in harness.safetyCheckSync.riskEvents)
      if (check.outcome != SafetyCheckOutcome.pending) check.outcome,
  ];

  Future<void> endEveryEmergency() => harness.database
      .update(harness.database.incidents)
      .write(IncidentsCompanion(endedAt: Value(harness.clock.now())));

  group('Starting (BR-1, FR-4, FR-5, FR-19)', () {
    test("FR-5 a check shows and waits for the user's answer for their "
        'response time', () async {
      final container = newContainer();

      await container
          .read(emergencyProvider.notifier)
          .startSafetyCheck(RiskEventReason.routeDeviation);

      final state = container.read(emergencyProvider) as SafetyCheckPending;
      expect(state.check.reason, RiskEventReason.routeDeviation);
      expect(timers.active?.wait, _responseTime);
    });

    test('BR-1 no check starts while an emergency is going on', () async {
      final container = newContainer();
      final controller = container.read(emergencyProvider.notifier);
      await controller.activateSos();

      await controller.startSafetyCheck(RiskEventReason.riskThreshold);

      expect(container.read(emergencyProvider), isA<EmergencyActive>());
      expect(harness.safetyCheckSync.riskEvents, isEmpty);
    });

    test('BR-1 one check at a time: another reason while one waits starts '
        'nothing', () async {
      final container = newContainer();
      final controller = container.read(emergencyProvider.notifier);

      await Future.wait([
        controller.startSafetyCheck(RiskEventReason.riskThreshold),
        controller.startSafetyCheck(RiskEventReason.routeDeviation),
      ]);
      await controller.startSafetyCheck(RiskEventReason.journeyDelay);

      expect(harness.safetyCheckSync.riskEvents, hasLength(1));
      expect(timers.started, hasLength(1));
    });

    test(
      'BR-1 a check that comes while an SOS starts is not started',
      () async {
        final container = newContainer();
        final controller = container.read(emergencyProvider.notifier);

        await Future.wait([
          controller.activateSos(),
          controller.startSafetyCheck(RiskEventReason.riskThreshold),
        ]);

        expect(container.read(emergencyProvider), isA<EmergencyActive>());
        expect(harness.safetyCheckSync.riskEvents, isEmpty);
      },
    );
  });

  group('Answering (FR-5, FR-6, PER-4)', () {
    test("FR-5 \"I'm safe\" closes the check and stops the timer; no "
        'emergency starts', () async {
      final container = newContainer();
      final controller = container.read(emergencyProvider.notifier);
      await controller.startSafetyCheck(RiskEventReason.riskThreshold);

      await controller.confirmSafe();

      expect(container.read(emergencyProvider), const NoEmergency());
      expect(timers.active, isNull);
      expect(closedOutcomes(), [SafetyCheckOutcome.safe]);
      expect(await incidents(), isEmpty);
    });

    test(
      'FR-5 "I need help" starts the emergency, and the alerts follow',
      () async {
        final container = newContainer();
        final controller = container.read(emergencyProvider.notifier);
        await controller.startSafetyCheck(RiskEventReason.riskThreshold);

        await controller.requestHelp();
        await pumpEventQueue();

        final active = container.read(emergencyProvider) as EmergencyActive;
        expect(active.incident.trigger, IncidentTrigger.safetyCheck);
        expect(harness.communicator.started, [active.incident]);
        expect(timers.active, isNull);
        expect(closedOutcomes(), [SafetyCheckOutcome.help]);
      },
    );

    test('FR-6 with no answer when the time runs out, the emergency starts '
        'and the alerts follow', () async {
      final container = newContainer();
      await container
          .read(emergencyProvider.notifier)
          .startSafetyCheck(RiskEventReason.riskThreshold);

      timers.active!.fire();
      await pumpEventQueue();

      final active = container.read(emergencyProvider) as EmergencyActive;
      expect(active.incident.trigger, IncidentTrigger.safetyCheck);
      expect(harness.communicator.started, [active.incident]);
      expect(closedOutcomes(), [SafetyCheckOutcome.noResponse]);
    });

    test('FR-6 an answer before the time ends prevents the escalation, even '
        'if the timer still comes', () async {
      final container = newContainer();
      final controller = container.read(emergencyProvider.notifier);
      await controller.startSafetyCheck(RiskEventReason.riskThreshold);
      final timer = timers.active!;

      await controller.confirmSafe();
      timer.fire();
      await pumpEventQueue();

      expect(container.read(emergencyProvider), const NoEmergency());
      expect(await incidents(), isEmpty);
      expect(closedOutcomes(), [SafetyCheckOutcome.safe]);
    });

    test('FR-5 FR-6 an answer and the end of the time at once close the '
        'check once', () async {
      final container = newContainer();
      final controller = container.read(emergencyProvider.notifier);
      await controller.startSafetyCheck(RiskEventReason.riskThreshold);

      final help = controller.requestHelp();
      timers.started.single.fire();
      await Future.wait([help, controller.confirmSafe()]);
      await pumpEventQueue();

      expect(await incidents(), hasLength(1));
      expect(closedOutcomes(), [SafetyCheckOutcome.help]);
    });

    test(
      'FR-1 BR-1 the SOS while a check waits counts as "I need help"',
      () async {
        final container = newContainer();
        final controller = container.read(emergencyProvider.notifier);
        await controller.startSafetyCheck(RiskEventReason.riskThreshold);

        await controller.activateSos();

        final active = container.read(emergencyProvider) as EmergencyActive;
        expect(active.incident.trigger, IncidentTrigger.safetyCheck);
        expect(await incidents(), hasLength(1));
        expect(closedOutcomes(), [SafetyCheckOutcome.help]);
      },
    );

    test('FR-1 BR-1 the SOS while a check starts answers it with "I need '
        'help"', () async {
      final container = newContainer();
      final controller = container.read(emergencyProvider.notifier);

      await Future.wait([
        controller.startSafetyCheck(RiskEventReason.riskThreshold),
        controller.activateSos(),
      ]);

      expect(container.read(emergencyProvider), isA<EmergencyActive>());
      expect(await incidents(), hasLength(1));
      expect(closedOutcomes(), [SafetyCheckOutcome.help]);
    });

    test('PER-4 each escalation hands the emergency to the alerts within 3 '
        'seconds, whatever the location does', () async {
      harness.location.holdAnswer = Completer<void>();
      final container = newContainer();
      final controller = container.read(emergencyProvider.notifier);
      final times = <Duration>[];

      for (var escalation = 0; escalation < 10; escalation++) {
        await controller.startSafetyCheck(RiskEventReason.riskThreshold);
        final stopwatch = Stopwatch()..start();
        timers.active!.fire();
        while (harness.communicator.started.length <= escalation) {
          await Future<void>.delayed(Duration.zero);
        }
        stopwatch.stop();
        times.add(stopwatch.elapsed);
        await endEveryEmergency();
        await controller.restore();
      }

      expect(times.where((time) => time <= _per4Limit), hasLength(10));
      harness.location.holdAnswer!.complete();
      // The held readings finish before the database closes.
      await pumpEventQueue();
    });
  });

  group('After a restart (REL-2, FR-6)', () {
    test(
      'REL-2 a check waiting is shown again, with the time it has left',
      () async {
        await newContainer()
            .read(emergencyProvider.notifier)
            .startSafetyCheck(RiskEventReason.riskThreshold);
        harness.clock.advance(const Duration(seconds: 20));

        final afterRestart = newContainer();
        await afterRestart.read(emergencyProvider.notifier).restore();

        expect(afterRestart.read(emergencyProvider), isA<SafetyCheckPending>());
        expect(timers.active?.wait, const Duration(seconds: 40));
      },
    );

    test('FR-6 a check whose time ran out while the app was closed escalates '
        'at once', () async {
      await newContainer()
          .read(emergencyProvider.notifier)
          .startSafetyCheck(RiskEventReason.riskThreshold);
      harness.clock.advance(const Duration(minutes: 5));

      final afterRestart = newContainer();
      await afterRestart.read(emergencyProvider.notifier).restore();
      expect(timers.active?.wait, Duration.zero);
      timers.active!.fire();
      await pumpEventQueue();

      expect(afterRestart.read(emergencyProvider), isA<EmergencyActive>());
      expect(closedOutcomes(), [SafetyCheckOutcome.noResponse]);
    });

    test(
      'REL-2 with nothing kept on the phone, there is no emergency',
      () async {
        final container = newContainer();

        await container.read(emergencyProvider.notifier).restore();

        expect(container.read(emergencyProvider), const NoEmergency());
        expect(timers.started, isEmpty);
      },
    );
  });

  test('SEC-1 signing out takes the check off the screen and stops its '
      'timer', () async {
    final container = newContainer();
    await container
        .read(emergencyProvider.notifier)
        .startSafetyCheck(RiskEventReason.riskThreshold);

    await container.read(accountProvider.notifier).signOut();

    expect(container.read(emergencyProvider), const NoEmergency());
    expect(timers.active, isNull);
  });
}
