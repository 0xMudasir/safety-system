import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/background_location_notice.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_controller.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_location_sharing_provider.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/journey_providers.dart';
import 'package:safetysystem/features/journey/presentation/active_journey_controller.dart';
import 'package:safetysystem/features/journey/presentation/journey_tracking_provider.dart';

import '../../../support/account_harness.dart';
import '../../../support/account_stage.dart';
import '../../../support/database_rows.dart';
import '../../../support/fake_route_source.dart';
import '../../../support/fake_timers.dart';
import '../../../support/recording_logger.dart';

const _airUniversity = Destination(
  name: 'Air University',
  address: 'Islamabad Capital Territory, Pakistan',
  latitude: 33.7138,
  longitude: 73.0247,
);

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

  /// The journey going on and its tracking, as from start-up.
  Future<ProviderContainer> tracking() async {
    final container = newContainer();
    await container.read(activeJourneyProvider.notifier).restore();
    container.read(journeyTrackingProvider);
    await pumpEventQueue();
    return container;
  }

  Future<String> startJourney(ProviderContainer container) async {
    final journey = await container
        .read(journeyServiceProvider)
        .start(_airUniversity, testRoute);
    await pumpEventQueue();
    return journey!.id;
  }

  Future<void> endJourney(String journeyId) async {
    await (harness.database.update(
      harness.database.journeys,
    )..where((journey) => journey.id.equals(journeyId))).write(
      JourneysCompanion(
        status: const Value(JourneyStatus.ended),
        endedAt: Value(harness.clock.now()),
      ),
    );
    await pumpEventQueue();
  }

  /// The timers of the readings; a safety check has its own.
  List<FakeTimer> readingTimers() => [
    for (final timer in timers.started)
      if (timer.wait == AppConstants.journeyLocationInterval) timer,
  ];

  /// The next reading of the journey: an emergency's readings are as often,
  /// so the timer is the last one waiting.
  Future<void> fireReading() async {
    readingTimers().lastWhere((timer) => timer.isActive).fire();
    await pumpEventQueue();
  }

  Future<List<JourneyLocationRow>> kept() =>
      harness.database.select(harness.database.journeyLocations).get();

  List<String> errorsLogged() => [
    for (final (level, message) in harness.logger.entries)
      if (level == LogLevel.error) message,
  ];

  final english = backgroundLocationNoticeOf(
    lookupAppLocalizations(AppLanguage.english.locale),
  );

  group('Tracking the journey (FR-15, FR-20, A5.6, PER-2, ADR-13)', () {
    test(
      'FR-15 ADR-13 UI-5 when a journey starts, its location is read at '
      'once and goes on in the background, with the ongoing notification',
      () async {
        final container = await tracking();
        expect(harness.backgroundLocation.running, isFalse);

        final journeyId = await startJourney(container);

        expect(container.read(activeJourneyProvider), journeyId);
        expect(harness.backgroundLocation.running, isTrue);
        expect(harness.backgroundLocation.notices, [english]);
        final point = (await kept()).single;
        expect(point.journeyId, journeyId);
        expect(point.recordedAt, harness.location.fix!.recordedAt);
      },
    );

    test('A5.6 PER-2 a reading every 15 s after the one at the start, each '
        'kept on the phone', () async {
      final container = await tracking();
      await startJourney(container);
      expect(readingTimers().single.wait, const Duration(seconds: 15));

      await fireReading();
      await fireReading();

      expect(await kept(), hasLength(3));
      expect(readingTimers().where((timer) => timer.isActive), hasLength(1));
      expect(
        harness.location.timeLimits,
        everyElement(AppConstants.journeyLocationTimeLimit),
      );
    });

    test('PER-2 one reading at a time: a tick while one is under way starts '
        'none, and the next tick does', () async {
      final container = await tracking();
      final hold = harness.location.holdAnswer = Completer<void>();
      await startJourney(container);

      await fireReading();
      expect(harness.location.timeLimits, hasLength(1));

      hold.complete();
      await pumpEventQueue();
      harness.location.holdAnswer = null;
      await fireReading();

      expect(harness.location.timeLimits, hasLength(2));
      expect(await kept(), hasLength(2));
    });

    test('UC-06 E1 while the phone finds no location nothing is kept, and '
        'tracking resumes when it returns', () async {
      final container = await tracking();
      final fix = harness.location.fix;
      harness.location.fix = null;
      await startJourney(container);
      await fireReading();
      expect(await kept(), isEmpty);

      harness.location.fix = fix;
      await fireReading();

      expect(await kept(), hasLength(1));
      expect(errorsLogged(), isEmpty);
    });

    test('FR-20 UC-06 E3 after a restart with a journey going on, it is '
        'tracked again', () async {
      final journeyId = await startJourney(newContainer());

      final container = await tracking();

      expect(container.read(activeJourneyProvider), journeyId);
      expect(harness.backgroundLocation.running, isTrue);
      expect(await kept(), hasLength(1));
    });

    test('FR-20 once the journey ends, no reading starts and the location '
        'stops in the background; a reading under way keeps nothing', () async {
      final container = await tracking();
      final journeyId = await startJourney(container);
      final hold = harness.location.holdAnswer = Completer<void>();
      await fireReading();

      await endJourney(journeyId);
      hold.complete();
      await pumpEventQueue();

      expect(container.read(activeJourneyProvider), isNull);
      expect(harness.backgroundLocation.running, isFalse);
      expect(readingTimers().where((timer) => timer.isActive), isEmpty);
      expect(await kept(), hasLength(1));
      expect(errorsLogged(), isEmpty);
    });

    test('when the app closes, no reading starts after it, and the location '
        'goes on in the background for the journey', () async {
      final container = await tracking();
      await startJourney(container);

      container.dispose();

      expect(readingTimers().where((timer) => timer.isActive), isEmpty);
      expect(harness.backgroundLocation.running, isTrue);
    });

    test('a journey read after the app closed is dropped', () async {
      await startJourney(newContainer());
      final container = newContainer();
      final restoring = container
          .read(activeJourneyProvider.notifier)
          .restore();

      container.dispose();

      await expectLater(restoring, completes);
    });

    test('D-043 at start-up with no journey nothing is read, and location '
        'left on in the background is stopped', () async {
      harness.backgroundLocation.running = true;

      await tracking();

      expect(harness.backgroundLocation.running, isFalse);
      expect(readingTimers(), isEmpty);
      expect(harness.location.timeLimits, isEmpty);
    });

    test('signing out stops the tracking; the journey is kept for the next '
        'sign-in', () async {
      final container = await tracking();
      await startJourney(container);

      await container.read(accountProvider.notifier).signOut();
      await pumpEventQueue();

      expect(container.read(activeJourneyProvider), isNull);
      expect(harness.backgroundLocation.running, isFalse);
      expect(readingTimers().where((timer) => timer.isActive), isEmpty);
      final journey = await harness.database
          .select(harness.database.journeys)
          .getSingle();
      expect(journey.status, JourneyStatus.active);
    });

    test('FR-20 signing in again tracks the journey kept on the '
        'phone', () async {
      harness.backend.addProfile(harness.auth.currentUser!);
      final container = await tracking();
      final journeyId = await startJourney(container);
      final account = container.read(accountProvider.notifier);
      await account.signOut();
      await pumpEventQueue();

      await account.signIn(email: testEmail, password: testPassword);
      await pumpEventQueue();

      expect(container.read(accountProvider), AccountStage.signedIn);
      expect(container.read(activeJourneyProvider), journeyId);
      expect(harness.backgroundLocation.running, isTrue);
      expect(await kept(), hasLength(2));
    });

    test('D-046 an emergency during the journey: when it ends, the journey '
        'is still tracked in the background', () async {
      final container = await tracking();
      container.read(emergencyLocationSharingProvider);
      await startJourney(container);
      final emergency = container.read(emergencyProvider.notifier);
      await emergency.activateSos();
      await pumpEventQueue();
      expect(harness.backgroundLocation.notices, [english]);
      final stops = harness.backgroundLocation.stops;

      await emergency.endEmergency();
      await pumpEventQueue();
      await fireReading();

      expect(harness.backgroundLocation.running, isTrue);
      expect(harness.backgroundLocation.stops, stops);
      expect(await kept(), hasLength(2));
    });

    test('D-046 a journey ending during an emergency leaves its location '
        'shared in the background', () async {
      final container = await tracking();
      container.read(emergencyLocationSharingProvider);
      final journeyId = await startJourney(container);
      await container.read(emergencyProvider.notifier).activateSos();
      await pumpEventQueue();
      final stops = harness.backgroundLocation.stops;

      await endJourney(journeyId);

      expect(harness.backgroundLocation.running, isTrue);
      expect(harness.backgroundLocation.stops, stops);
    });

    test('D-034 on a phone without it (iOS, paused), the journey is still '
        'tracked while the app runs', () async {
      harness.backgroundLocation.isAvailable = false;
      final container = await tracking();

      await startJourney(container);
      await fireReading();

      expect(harness.backgroundLocation.notices, isEmpty);
      expect(await kept(), hasLength(2));
    });

    test('a journey read again by a change of another row starts no second '
        'tracking', () async {
      final container = await tracking();
      await startJourney(container);

      await harness.database
          .into(harness.database.journeys)
          .insert(aJourney(id: 'their-journey'));
      await pumpEventQueue();

      expect(readingTimers(), hasLength(1));
      expect(harness.location.timeLimits, hasLength(1));
    });
  });
}
