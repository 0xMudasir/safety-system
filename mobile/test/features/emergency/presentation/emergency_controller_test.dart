import 'dart:async';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_controller.dart';

import '../../../support/account_harness.dart';
import '../../../support/account_stage.dart';
import '../../../support/database_rows.dart';

/// PER-1: from a valid activation to the emergency state.
const _per1Limit = Duration(seconds: 2);

void main() {
  late AccountHarness harness;

  setUp(() {
    harness = AccountHarness();
    harness.auth.addAccount(email: testEmail, password: testPassword);
    harness.auth.restoreSignIn(testEmail);
  });
  tearDown(() => harness.close());

  ProviderContainer newContainer() {
    final container = ProviderContainer(
      overrides: [
        ...harness.overrides,
        accountAt(AccountStage.signedIn),
        clockProvider.overrideWithValue(harness.clock),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<void> endEveryEmergency() => harness.database
      .update(harness.database.incidents)
      .write(IncidentsCompanion(endedAt: Value(harness.clock.now())));

  group('EmergencyController (FR-1, PER-1, REL-2)', () {
    test('PER-1 each SOS reaches the emergency state within 2 seconds, '
        'whatever the location and the alerts do', () async {
      harness.location.holdAnswer = Completer<void>();
      harness.communicator.holdAnswer = Completer<void>();
      final container = newContainer();
      final controller = container.read(emergencyProvider.notifier);
      final times = <Duration>[];

      for (var activation = 0; activation < 20; activation++) {
        final stopwatch = Stopwatch()..start();
        await controller.activateSos();
        stopwatch.stop();
        expect(container.read(emergencyProvider), isA<EmergencyActive>());
        times.add(stopwatch.elapsed);
        await endEveryEmergency();
        await controller.restore();
      }

      expect(times.where((time) => time <= _per1Limit), hasLength(20));
      harness.location.holdAnswer!.complete();
      harness.communicator.holdAnswer!.complete();
      // The held readings finish before the database closes.
      await pumpEventQueue();
    });

    test('FR-1 two holds at once start one emergency', () async {
      final container = newContainer();
      final controller = container.read(emergencyProvider.notifier);

      await Future.wait([controller.activateSos(), controller.activateSos()]);
      await controller.activateSos();

      expect(
        await harness.database.select(harness.database.incidents).get(),
        hasLength(1),
      );
    });

    test('FR-1 the SOS button starts a manual emergency, and FR-2 the '
        'power-button pattern a hardware one', () async {
      final container = newContainer();
      final controller = container.read(emergencyProvider.notifier);

      await controller.activateSos();
      await endEveryEmergency();
      await controller.restore();
      await controller.activateHardwareSos();

      final incidents = await harness.database
          .select(harness.database.incidents)
          .get();
      expect(incidents.map((incident) => incident.trigger), [
        IncidentTrigger.manual,
        IncidentTrigger.hardware,
      ]);
      expect(container.read(emergencyProvider), isA<EmergencyActive>());
    });

    test(
      'FR-2 the SOS button and the pattern at once start one emergency',
      () async {
        final container = newContainer();
        final controller = container.read(emergencyProvider.notifier);

        await Future.wait([
          controller.activateSos(),
          controller.activateHardwareSos(),
        ]);

        expect(
          await harness.database.select(harness.database.incidents).get(),
          hasLength(1),
        );
      },
    );

    test(
      'FR-22 FR-36 after the start, the alerts and the location follow',
      () async {
        final container = newContainer();

        await container.read(emergencyProvider.notifier).activateSos();
        await pumpEventQueue();

        final active = container.read(emergencyProvider) as EmergencyActive;
        expect(harness.communicator.started, [active.incident]);
        expect(
          harness.incidentSync.locations.single.incidentId,
          active.incident.id,
        );
      },
    );

    test('REL-2 an emergency going on is read again after a restart', () async {
      await newContainer().read(emergencyProvider.notifier).activateSos();
      final started = (await harness.incidents.active(
        harness.auth.currentUser!.id,
      ))!;

      final afterRestart = newContainer();
      await afterRestart.read(emergencyProvider.notifier).restore();

      expect(
        afterRestart.read(emergencyProvider),
        EmergencyActive(incident: started),
      );
    });
  });

  group("Ending with \"I'm safe\" (FR-1, UC-02 7b)", () {
    test('FR-1 confirming ends the emergency: the end time is recorded and '
        'queued, and the user is back to no emergency', () async {
      final container = newContainer();
      final controller = container.read(emergencyProvider.notifier);
      await controller.activateSos();

      await controller.endEmergency();

      expect(container.read(emergencyProvider), const NoEmergency());
      final userId = harness.auth.currentUser!.id;
      expect(await harness.incidents.active(userId), isNull);
      expect(harness.incidentSync.incidents.last.endedAt, harness.clock.now());
    });

    test(
      'FR-1 confirming twice while it ends ends the emergency once',
      () async {
        final container = newContainer();
        final controller = container.read(emergencyProvider.notifier);
        await controller.activateSos();

        await Future.wait([
          controller.endEmergency(),
          controller.endEmergency(),
        ]);

        final ends = harness.incidentSync.incidents.where(
          (incident) => incident.endedAt != null,
        );
        expect(ends, hasLength(1));
      },
    );

    test('FR-25 once it has ended, its alerts stop', () async {
      final container = newContainer();
      final controller = container.read(emergencyProvider.notifier);
      await controller.activateSos();

      await controller.endEmergency();
      await pumpEventQueue();

      final stopped = harness.communicator.ended.single;
      expect(stopped.id, harness.communicator.started.single.id);
      expect(stopped.endedAt, harness.clock.now());
    });

    test('FR-1 with no emergency going on, nothing ends', () async {
      final container = newContainer();

      await container.read(emergencyProvider.notifier).endEmergency();

      expect(container.read(emergencyProvider), const NoEmergency());
      expect(harness.incidentSync.incidents, isEmpty);
    });

    test(
      'FR-1 BR-5 once it has ended, offline contacts are told by SMS',
      () async {
        final userId = harness.auth.currentUser!.id;
        await harness.database
            .into(harness.database.users)
            .insert(aUser(id: userId));
        await harness.database
            .into(harness.database.trustedContacts)
            .insert(aContact(ownerUserId: userId));
        harness.connectivity.disconnect();
        final container = newContainer();
        final controller = container.read(emergencyProvider.notifier);
        await controller.activateSos();

        await controller.endEmergency();
        await pumpEventQueue();

        expect(harness.sms.sent.single.phoneNumber, testPhoneNumber);
      },
    );
  });

  group('Discreet SOS (FR-3, UC-02 2a)', () {
    /// A quick triple tap on the greeting.
    Future<void> tripleTap(EmergencyController controller) async {
      for (var tap = 0; tap < AppConstants.discreetSosTaps; tap++) {
        await controller.discreetTap();
      }
    }

    Future<List<IncidentTrigger>> triggers() async => [
      for (final incident
          in await harness.database.select(harness.database.incidents).get())
        incident.trigger,
    ];

    test('FR-3 UC-02 2a a quick triple tap starts the emergency quietly, '
        'with its alerts and location', () async {
      final container = newContainer();

      await tripleTap(container.read(emergencyProvider.notifier));
      await pumpEventQueue();

      final active = container.read(emergencyProvider) as EmergencyActive;
      expect(active.quiet, isTrue);
      expect(active.incident.trigger, IncidentTrigger.discreet);
      expect(harness.incidentSync.incidents, [active.incident]);
      expect(harness.communicator.started, [active.incident]);
      expect(
        harness.incidentSync.locations.single.incidentId,
        active.incident.id,
      );
    });

    test('FR-3 three taps half a second apart start it', () async {
      final container = newContainer();
      final controller = container.read(emergencyProvider.notifier);

      for (var tap = 0; tap < AppConstants.discreetSosTaps; tap++) {
        await controller.discreetTap();
        harness.clock.advance(const Duration(milliseconds: 500));
      }

      expect(await triggers(), [IncidentTrigger.discreet]);
    });

    test('FR-3 two taps, or three over more than 1.5 seconds, start '
        'nothing', () async {
      final container = newContainer();
      final controller = container.read(emergencyProvider.notifier);
      final slowStep =
          AppConstants.discreetSosWindow ~/ 2 + const Duration(milliseconds: 1);

      await controller.discreetTap();
      await controller.discreetTap();
      harness.clock.advance(AppConstants.discreetSosWindow * 2);
      for (var tap = 0; tap < AppConstants.discreetSosTaps; tap++) {
        await controller.discreetTap();
        harness.clock.advance(slowStep);
      }

      expect(container.read(emergencyProvider), const NoEmergency());
      expect(await triggers(), isEmpty);
    });

    test('FR-3 tapping on while it is quiet starts nothing more and keeps '
        'it quiet', () async {
      final container = newContainer();
      final controller = container.read(emergencyProvider.notifier);

      await tripleTap(controller);
      await tripleTap(controller);

      expect(await triggers(), [IncidentTrigger.discreet]);
      expect(
        (container.read(emergencyProvider) as EmergencyActive).quiet,
        isTrue,
      );
    });

    test('FR-3 it shows once the user comes back to the app, not when a '
        'dialog over the app closes', () async {
      final container = newContainer();
      await tripleTap(container.read(emergencyProvider.notifier));
      final quiet = container.read(emergencyProvider) as EmergencyActive;

      harness.foreground.resumeAfterDialog();
      await pumpEventQueue();
      expect(container.read(emergencyProvider), quiet);

      harness.foreground.resume();
      await pumpEventQueue();
      expect(
        container.read(emergencyProvider),
        EmergencyActive(incident: quiet.incident),
      );
    });

    test('FR-1 FR-2 FR-3 the SOS button or the power-button pattern shows '
        'it, and starts no other', () async {
      final container = newContainer();
      final controller = container.read(emergencyProvider.notifier);

      for (final activate in [
        controller.activateSos,
        controller.activateHardwareSos,
      ]) {
        await tripleTap(controller);
        final quiet = container.read(emergencyProvider) as EmergencyActive;

        await activate();

        expect(container.read(emergencyProvider), quiet.shown());
        await endEveryEmergency();
        await controller.restore();
      }
      expect(await triggers(), [
        IncidentTrigger.discreet,
        IncidentTrigger.discreet,
      ]);
    });

    test('FR-1 FR-3 an SOS held while the triple tap starts the emergency '
        'starts no other, and shows it', () async {
      final container = newContainer();
      final controller = container.read(emergencyProvider.notifier);
      await controller.discreetTap();
      await controller.discreetTap();

      await Future.wait([controller.discreetTap(), controller.activateSos()]);

      expect(await triggers(), [IncidentTrigger.discreet]);
      expect(
        (container.read(emergencyProvider) as EmergencyActive).quiet,
        isFalse,
      );
    });

    test('BR-1 FR-3 while it is quiet, no safety check starts', () async {
      final container = newContainer();
      final controller = container.read(emergencyProvider.notifier);
      await tripleTap(controller);
      final quiet = container.read(emergencyProvider);

      await controller.startSafetyCheck(RiskEventReason.routeDeviation);

      expect(container.read(emergencyProvider), quiet);
      expect(
        await harness.database.select(harness.database.riskEvents).get(),
        isEmpty,
      );
    });

    test('REL-2 FR-3 after a restart, the emergency shows', () async {
      await tripleTap(newContainer().read(emergencyProvider.notifier));

      final afterRestart = newContainer();
      await afterRestart.read(emergencyProvider.notifier).restore();

      final restored = afterRestart.read(emergencyProvider) as EmergencyActive;
      expect(restored.incident.trigger, IncidentTrigger.discreet);
      expect(restored.quiet, isFalse);
    });
  });
}
