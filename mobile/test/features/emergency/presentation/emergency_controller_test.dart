import 'dart:async';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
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
      overrides: [...harness.overrides, accountAt(AccountStage.signedIn)],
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
}
