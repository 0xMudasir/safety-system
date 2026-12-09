import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/presentation/background_location_notice.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_controller.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_location_sharing_provider.dart';

import '../../../support/account_harness.dart';
import '../../../support/account_stage.dart';
import '../../../support/database_rows.dart';
import '../../../support/fake_timers.dart';
import '../../../support/recording_logger.dart';

void main() {
  late AccountHarness harness;
  late FakeTimers timers;

  setUp(() async {
    harness = AccountHarness();
    harness.auth.addAccount(email: testEmail, password: testPassword);
    harness.auth.restoreSignIn(testEmail);
    await harness.database
        .into(harness.database.users)
        .insert(aUser(id: harness.auth.currentUser!.id));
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

  /// Location sharing follows the emergencies, as from start-up.
  ProviderContainer sharing() =>
      newContainer()..read(emergencyLocationSharingProvider);

  Future<ProviderContainer> startEmergency() async {
    final container = sharing();
    await container.read(emergencyProvider.notifier).activateSos();
    await pumpEventQueue();
    return container;
  }

  /// The timers of the readings; a safety check has its own.
  List<FakeTimer> readingTimers() => [
    for (final timer in timers.started)
      if (timer.wait == AppConstants.emergencyLocationInterval) timer,
  ];

  Future<void> fireReading() async {
    readingTimers().last.fire();
    await pumpEventQueue();
  }

  int readingsKept() => harness.incidentSync.locations.length;

  List<String> errorsLogged() => [
    for (final (level, message) in harness.logger.entries)
      if (level == LogLevel.error) message,
  ];

  final english = backgroundLocationNoticeOf(
    lookupAppLocalizations(AppLanguage.english.locale),
  );

  group('Sharing the location while the emergency goes on (FR-24, A5.7, '
      'SEC-6)', () {
    test(
      'FR-24 ADR-13 when an emergency starts, the location goes on in the '
      'background, with a notification that says nothing of it (FR-3)',
      () async {
        await startEmergency();

        expect(harness.backgroundLocation.running, isTrue);
        expect(harness.backgroundLocation.notices, [english]);
        expect(english.title, 'PINGO is running');
        expect(english.text, 'Tap to open the app.');
        expect(
          harness.logger.entries,
          contains((LogLevel.info, 'Location in the background started')),
        );
      },
    );

    test('A5.7 FR-24 a reading every 15 s after the one at the start, each '
        'kept and queued for the contacts', () async {
      await startEmergency();
      expect(readingsKept(), 1);
      expect(
        readingTimers().single.wait,
        AppConstants.emergencyLocationInterval,
      );

      await fireReading();
      await fireReading();

      expect(readingsKept(), 3);
      expect(readingTimers().where((timer) => timer.isActive), hasLength(1));
    });

    test('A5.7 the location is shared every 15 s, and each reading takes '
        'less than that', () {
      expect(
        AppConstants.emergencyLocationInterval,
        const Duration(seconds: 15),
      );
      expect(
        AppConstants.emergencyLocationTimeLimit,
        lessThan(AppConstants.emergencyLocationInterval),
      );
      expect(
        AppConstants.receivedEmergencyRefresh,
        AppConstants.emergencyLocationInterval,
      );
    });

    test('A5.7 one reading at a time: a tick while one is under way starts '
        'none, and the next tick does', () async {
      await startEmergency();
      final hold = harness.location.holdAnswer = Completer<void>();

      await fireReading();
      await fireReading();
      expect(harness.location.timeLimits, hasLength(2));

      hold.complete();
      await pumpEventQueue();
      harness.location.holdAnswer = null;
      await fireReading();

      expect(harness.location.timeLimits, hasLength(3));
      expect(readingsKept(), 3);
    });

    test('SEC-6 PRV-3 once the emergency ends, no reading starts and the '
        'location stops in the background; a reading under way keeps '
        'nothing', () async {
      final container = await startEmergency();
      final hold = harness.location.holdAnswer = Completer<void>();
      await fireReading();

      await container.read(emergencyProvider.notifier).endEmergency();
      await pumpEventQueue();
      hold.complete();
      await pumpEventQueue();

      expect(harness.backgroundLocation.running, isFalse);
      expect(harness.backgroundLocation.stops, 2);
      expect(readingTimers().where((timer) => timer.isActive), isEmpty);
      expect(readingsKept(), 1);
      expect(errorsLogged(), isEmpty);
    });

    test('REL-2 after a restart with an emergency going on, the location '
        'goes on being shared', () async {
      await harness.emergency.start(IncidentTrigger.manual);
      final container = newContainer();
      await container.read(emergencyProvider.notifier).restore();

      container.read(emergencyLocationSharingProvider);
      await pumpEventQueue();
      expect(harness.backgroundLocation.running, isTrue);
      await fireReading();

      expect(readingsKept(), 1);
    });

    test('D-043 at start-up with no emergency, location left on in the '
        'background is stopped', () async {
      harness.backgroundLocation.running = true;

      sharing();
      await pumpEventQueue();

      expect(harness.backgroundLocation.running, isFalse);
      expect(readingTimers(), isEmpty);
    });

    test('D-043 when the phone refuses the location in the background, it is '
        'still shared while the app runs, and the refusal is logged', () async {
      final container = sharing();
      await pumpEventQueue();
      harness.backgroundLocation.failNext = true;

      await container.read(emergencyProvider.notifier).activateSos();
      await pumpEventQueue();
      await fireReading();

      expect(harness.backgroundLocation.running, isFalse);
      expect(errorsLogged(), ['Location in the background could not start']);
      expect(readingsKept(), 2);
    });

    test('D-034 CLAUDE.md §7 on a phone without it (iOS, paused), nothing is '
        'asked of the phone, and the location is still shared while the app '
        'runs', () async {
      harness.backgroundLocation.isAvailable = false;

      await startEmergency();
      await fireReading();

      expect(harness.backgroundLocation.notices, isEmpty);
      expect(harness.backgroundLocation.stops, 0);
      expect(readingsKept(), 2);
    });

    test('SEC-6 no location is shared while a safety check waits; once help '
        'is requested, it is', () async {
      final container = sharing();
      final emergency = container.read(emergencyProvider.notifier);

      await emergency.startSafetyCheck(RiskEventReason.riskThreshold);
      await pumpEventQueue();
      expect(container.read(emergencyProvider), isA<SafetyCheckPending>());
      expect(harness.backgroundLocation.running, isFalse);
      expect(readingTimers(), isEmpty);
      expect(readingsKept(), 0);

      await emergency.requestHelp();
      await pumpEventQueue();

      expect(harness.backgroundLocation.running, isTrue);
      expect(readingTimers(), hasLength(1));
    });

    test('FR-3 a quiet emergency is shared too, and showing it later starts '
        'nothing more', () async {
      final container = sharing();
      final emergency = container.read(emergencyProvider.notifier);
      for (var tap = 0; tap < AppConstants.discreetSosTaps; tap++) {
        await emergency.discreetTap();
      }
      await pumpEventQueue();
      expect(harness.backgroundLocation.notices, [english]);

      harness.foreground.resume();
      await pumpEventQueue();

      final state = container.read(emergencyProvider);
      expect(state, isA<EmergencyActive>());
      expect((state as EmergencyActive).quiet, isFalse);
      expect(harness.backgroundLocation.notices, [english]);
      expect(readingTimers(), hasLength(1));
    });
  });
}
