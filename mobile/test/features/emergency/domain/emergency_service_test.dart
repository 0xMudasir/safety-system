import 'dart:async';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/features/emergency/data/incident_store.dart';
import 'package:safetysystem/features/emergency/data/safe_audience_store.dart';
import 'package:safetysystem/features/emergency/domain/emergency_overview.dart';
import 'package:safetysystem/features/emergency/domain/emergency_service.dart';
import 'package:safetysystem/features/emergency/domain/emergency_sources.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';
import 'package:safetysystem/features/emergency/domain/safe_notice.dart';
import 'package:safetysystem/features/emergency/presentation/localized_safe_texts.dart';

import '../../../support/counting_ids.dart';
import '../../../support/database_rows.dart';
import '../../../support/fake_auth_service.dart';
import '../../../support/fake_clock.dart';
import '../../../support/fake_connectivity_monitor.dart';
import '../../../support/fake_location_source.dart';
import '../../../support/fake_sms_sender.dart';
import '../../../support/recording_communicator.dart';
import '../../../support/recording_incident_sync.dart';
import '../../../support/recording_logger.dart';

/// SQLite's answer when storage is full (SQLITE_FULL).
final _diskFull = SqliteException(
  extendedResultCode: 13,
  message: 'database or disk is full',
);

/// A phone whose storage is full: reading works, saving doesn't (FR-37).
final class _FullStorage implements LocalIncidents {
  @override
  Future<Incident?> active(String userId) async => null;

  @override
  Future<void> save(String userId, Incident incident) async => throw _diskFull;

  @override
  Future<bool> saveLocation(LocationEvidence evidence) async => throw _diskFull;

  @override
  Future<LocationEvidence?> latestLocation(String incidentId) async => null;

  @override
  Future<LocationEvidence?> latestKnownLocation(String incidentId) async =>
      null;

  @override
  Future<void> end(String incidentId, DateTime endedAt) async =>
      throw _diskFull;

  @override
  Stream<EmergencyOverview> watchOverview(String userId, String incidentId) =>
      Stream.error(_diskFull);
}

/// A profile that can't be read, so the contacts can't be told.
final class _UnreadableAudience implements LocalSafeAudience {
  @override
  Future<SafeAudience?> of(String userId) async => throw _diskFull;
}

void main() {
  late AppDatabase database;
  late FakeAuthService auth;
  late IncidentStore store;
  late RecordingIncidentSync sync;
  late RecordingCommunicator communicator;
  late FakeLocationSource location;
  late RecordingLogger logger;
  late FakeClock clock;
  late FakeConnectivityMonitor connectivity;
  late FakeSmsSender sms;
  late String userId;

  EmergencyService serviceOver(
    LocalIncidents local, {
    LocalSafeAudience? audience,
  }) => EmergencyService(
    auth: auth,
    local: local,
    sync: sync,
    communicator: communicator,
    safeNotice: SafeNotice(
      connectivity: connectivity,
      audience: audience ?? SafeAudienceStore(database),
      sms: sms,
      texts: const LocalizedSafeTexts(),
      logger: logger,
    ),
    location: location,
    ids: CountingIds('id'),
    clock: clock,
    logger: logger,
  );

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    auth = FakeAuthService();
    userId = auth
        .addAccount(email: 'ayesha@example.com', password: 'pass-1234')
        .id;
    auth.restoreSignIn('ayesha@example.com');
    store = IncidentStore(database);
    sync = RecordingIncidentSync();
    communicator = RecordingCommunicator();
    location = FakeLocationSource();
    logger = RecordingLogger();
    clock = FakeClock(DateTime.utc(2026, 12, 7, 22, 31));
    connectivity = FakeConnectivityMonitor(connected: true);
    sms = FakeSmsSender();
  });
  tearDown(() async {
    await connectivity.close();
    await database.close();
  });

  List<String> errorsLogged() => [
    for (final (level, message) in logger.entries)
      if (level == LogLevel.error) message,
  ];

  Future<List<EvidenceRow>> evidenceRows() =>
      database.select(database.evidence).get();

  Future<void> endEveryEmergency() => database
      .update(database.incidents)
      .write(IncidentsCompanion(endedAt: Value(clock.now())));

  group('Starting an emergency (FR-1, FR-37, BR-1)', () {
    test('BR-1 FR-1 a manual SOS starts the emergency straight away, kept on '
        'the phone', () async {
      final active = await serviceOver(store).start(IncidentTrigger.manual);

      final incident = Incident(
        id: 'id-1',
        trigger: IncidentTrigger.manual,
        startedAt: DateTime.utc(2026, 12, 7, 22, 31),
      );
      expect(active, EmergencyActive(incident: incident));
      expect(await store.active(userId), incident);
    });

    test('FR-3 an emergency started by the discreet SOS is quiet, and every '
        'other is shown', () async {
      final service = serviceOver(store);

      for (final trigger in IncidentTrigger.values) {
        final active = await service.start(trigger);

        expect(active.incident.trigger, trigger);
        expect(active.quiet, trigger == IncidentTrigger.discreet);
        await endEveryEmergency();
      }
    });

    test('FR-3 REL-2 after a restart, a discreet emergency is shown', () async {
      final service = serviceOver(store);
      await service.start(IncidentTrigger.discreet);

      final restored = await service.current() as EmergencyActive;

      expect(restored.incident.trigger, IncidentTrigger.discreet);
      expect(restored.quiet, isFalse);
    });

    test('FR-39 FR-48 the incident is queued for the backend', () async {
      final active = await serviceOver(store).start(IncidentTrigger.manual);

      expect(sync.incidents, [active.incident]);
    });

    test('FR-1 while an emergency is going on, SOS starts no other', () async {
      final service = serviceOver(store);
      final first = await service.start(IncidentTrigger.manual);

      final second = await service.start(IncidentTrigger.manual);

      expect(second, first);
      expect(await database.select(database.incidents).get(), hasLength(1));
      expect(sync.incidents, hasLength(1));
    });

    test('FR-37 when the phone cannot save it, the emergency still starts, '
        'and the user is to be told', () async {
      final active = await serviceOver(_FullStorage())
          .start(IncidentTrigger.manual);

      expect(active.savedOnPhone, isFalse);
      expect(
        logger.entries.where((entry) => entry.$1 == LogLevel.error),
        hasLength(1),
      );
    });

    test('FR-44 BR-14 when the queue cannot be saved, the emergency still '
        'starts', () async {
      sync.failing = true;

      final active = await serviceOver(store).start(IncidentTrigger.manual);

      expect(active.savedOnPhone, isTrue);
      expect(await store.active(userId), active.incident);
      expect(
        logger.entries.where((entry) => entry.$1 == LogLevel.error),
        hasLength(1),
      );
    });

    test('REL-1 100 manual activations in a row each reach the emergency '
        'state', () async {
      final service = serviceOver(store);
      var reached = 0;

      for (var activation = 0; activation < 100; activation++) {
        final active = await service.start(IncidentTrigger.manual);
        if (await service.current() ==
            EmergencyActive(incident: active.incident)) {
          reached++;
        }
        await endEveryEmergency();
      }

      expect(reached, 100);
    });

    test('SEC-1 an emergency is kept only while signed in', () async {
      auth.signOutRemotely();

      expect(
        () => serviceOver(store).start(IncidentTrigger.manual),
        throwsStateError,
      );
    });
  });

  group('After a restart (REL-2)', () {
    test('REL-2 an emergency going on is found again', () async {
      final active = await serviceOver(store).start(IncidentTrigger.manual);

      final afterRestart = serviceOver(IncidentStore(database));

      expect(
        await afterRestart.current(),
        EmergencyActive(incident: active.incident),
      );
    });

    test(
      'REL-2 with no emergency going on, the user is back to normal',
      () async {
        await serviceOver(store).start(IncidentTrigger.manual);
        await endEveryEmergency();

        expect(await serviceOver(store).current(), const NoEmergency());
      },
    );

    test("SEC-1 one user's emergency is never another's", () async {
      await serviceOver(store).start(IncidentTrigger.manual);
      auth
        ..addAccount(email: 'bilal@example.com', password: 'pass-1234')
        ..restoreSignIn('bilal@example.com');

      expect(await serviceOver(store).current(), const NoEmergency());
    });
  });

  group('What follows a start (FR-22, FR-36, BR-14)', () {
    test('FR-22 the emergency is handed over to the alerts (M4)', () async {
      final service = serviceOver(store);
      final active = await service.start(IncidentTrigger.manual);

      await service.followUp(active.incident);

      expect(communicator.started, [active.incident]);
    });

    test(
      'FR-36 where the user is, is kept with the incident and queued',
      () async {
        final service = serviceOver(store);
        final active = await service.start(IncidentTrigger.manual);

        await service.followUp(active.incident);

        final evidence = LocationEvidence(
          id: 'id-2',
          incidentId: active.incident.id,
          fix: location.fix,
          recordedAt: location.fix!.recordedAt,
        );
        expect(sync.locations, [evidence]);
        final row = (await evidenceRows()).single;
        expect(row.type, EvidenceType.location);
        expect(row.locationAvailable, isTrue);
        expect(row.latitude, location.fix!.latitude);
        expect(row.longitude, location.fix!.longitude);
        expect(row.accuracyMeters, location.fix!.accuracyMeters);
        expect(location.timeLimits, [AppConstants.emergencyLocationTimeLimit]);
      },
    );

    test('FR-36 when the phone finds no location, it is kept as unavailable, '
        'and the emergency goes on', () async {
      location.fix = null;
      final service = serviceOver(store);
      final active = await service.start(IncidentTrigger.manual);
      clock.advance(AppConstants.emergencyLocationTimeLimit);

      await service.followUp(active.incident);

      final row = (await evidenceRows()).single;
      expect(row.locationAvailable, isFalse);
      expect(row.latitude, isNull);
      expect(row.recordedAt.toUtc(), clock.now());
      expect(sync.locations.single.isAvailable, isFalse);
      expect(
        await service.current(),
        EmergencyActive(incident: active.incident),
      );
    });

    test('BR-14 REL-6 a failure in the alerts or the location leaves the '
        'emergency and its record as they are', () async {
      final service = serviceOver(store);
      final active = await service.start(IncidentTrigger.manual);
      communicator.failure = Exception('No channel');
      sync.failing = true;

      await service.followUp(active.incident);

      expect(
        await service.current(),
        EmergencyActive(incident: active.incident),
      );
      expect(await store.active(userId), active.incident);
      expect(
        logger.entries.where((entry) => entry.$1 == LogLevel.error),
        hasLength(2),
      );
    });

    test('SEC-8 no location is ever written to the log', () async {
      final service = serviceOver(store);
      final active = await service.start(IncidentTrigger.manual);

      await service.followUp(active.incident);

      final fix = location.fix!;
      for (final (_, message) in logger.entries) {
        expect(message, isNot(contains('${fix.latitude}')));
        expect(message, isNot(contains('${fix.longitude}')));
      }
    });
  });

  group('The location while the emergency goes on (FR-24, FR-36, SEC-6, '
      'PRV-3)', () {
    const limit = AppConstants.emergencyLocationTimeLimit;
    final earlier = LocationFix(
      latitude: 33.6812,
      longitude: 73.0431,
      accuracyMeters: 40,
      recordedAt: DateTime.utc(2026, 12, 7, 22, 20),
    );
    final later = LocationFix(
      latitude: 33.6871,
      longitude: 73.0502,
      accuracyMeters: 8,
      recordedAt: DateTime.utc(2026, 12, 7, 22, 31, 20),
    );

    /// An emergency going on; the clock is past the phone's first fix.
    Future<(EmergencyService, Incident)> started() async {
      final service = serviceOver(store);
      final active = await service.start(IncidentTrigger.manual);
      clock.advance(limit);
      return (service, active.incident);
    }

    List<bool> shared() => [
      for (final evidence in sync.locations) evidence.isAvailable,
    ];

    test('FR-24 A5.7 each reading keeps where the user is now and queues it '
        'for the contacts (API-13)', () async {
      final (service, incident) = await started();
      final first = location.fix!;

      await service.recordLocation(incident);
      location.fix = later;
      await service.recordLocation(incident);

      expect(sync.locations, [
        LocationEvidence(
          id: 'id-2',
          incidentId: incident.id,
          fix: first,
          recordedAt: first.recordedAt,
        ),
        LocationEvidence(
          id: 'id-3',
          incidentId: incident.id,
          fix: later,
          recordedAt: later.recordedAt,
        ),
      ]);
      expect(await store.latestLocation(incident.id), sync.locations.last);
      expect(location.timeLimits, [limit, limit]);
      expect(location.lastKnownReads, 0);
    });

    test('UC-08 E1 FR-24 when the phone finds no location in time, the last '
        'known one is shared with the time it was taken, and the location is '
        'recorded as unavailable', () async {
      location
        ..fix = null
        ..lastKnownFix = earlier;
      final (service, incident) = await started();

      await service.recordLocation(incident);

      expect(sync.locations, [
        LocationEvidence(
          id: 'id-2',
          incidentId: incident.id,
          fix: earlier,
          recordedAt: earlier.recordedAt,
        ),
        LocationEvidence(
          id: 'id-3',
          incidentId: incident.id,
          fix: null,
          recordedAt: clock.now(),
        ),
      ]);
      expect(
        await store.latestKnownLocation(incident.id),
        sync.locations.first,
      );
      expect((await store.latestLocation(incident.id))?.isAvailable, isFalse);
    });

    test('UC-11 E1 the location is recorded as unavailable once, until one '
        'is found again', () async {
      location.fix = null;
      final (service, incident) = await started();

      await service.recordLocation(incident);
      await service.recordLocation(incident);
      expect(shared(), [false]);

      location.fix = later;
      await service.recordLocation(incident);
      location.fix = null;
      clock.advance(AppConstants.emergencyLocationInterval);
      await service.recordLocation(incident);
      await service.recordLocation(incident);

      expect(shared(), [false, true, false]);
      expect((await evidenceRows()).length, 3);
    });

    test('FR-24 a last known location no newer than one kept is not shared '
        'again; a newer one is', () async {
      final (service, incident) = await started();
      final first = location.fix!;
      await service.recordLocation(incident);
      location
        ..fix = null
        ..lastKnownFix = first;

      await service.recordLocation(incident);
      await service.recordLocation(incident);
      expect(shared(), [true, false]);

      location.lastKnownFix = later;
      clock.advance(AppConstants.emergencyLocationInterval);
      await service.recordLocation(incident);

      expect(sync.locations.map((evidence) => evidence.fix), [
        first,
        null,
        later,
        null,
      ]);
    });

    test('SEC-6 PRV-3 a reading that comes after the emergency ended is '
        'neither kept nor sent', () async {
      final (service, incident) = await started();
      location.holdAnswer = Completer<void>();
      final reading = service.recordLocation(incident);

      await service.end(incident);
      location.holdAnswer!.complete();
      await reading;

      expect(await evidenceRows(), isEmpty);
      expect(sync.locations, isEmpty);
      expect(errorsLogged(), isEmpty);
    });

    test('SEC-6 PRV-3 nor is the last known location, nor that the location '
        'is unavailable, once the emergency ended', () async {
      location
        ..fix = null
        ..lastKnownFix = earlier;
      final (service, incident) = await started();
      location.holdAnswer = Completer<void>();
      final reading = service.recordLocation(incident);

      await service.end(incident);
      location.holdAnswer!.complete();
      await reading;

      expect(await evidenceRows(), isEmpty);
      expect(sync.locations, isEmpty);
    });

    test('BR-14 a reading the phone cannot keep is logged, and the emergency '
        'goes on', () async {
      final (_, incident) = await started();

      await serviceOver(_FullStorage()).recordLocation(incident);

      expect(errorsLogged(), [
        'The location of an emergency could not be kept',
      ]);
      expect(sync.locations, isEmpty);
      expect(await store.active(userId), incident);
    });
  });

  group('Ending an emergency (FR-1, UC-02 7b)', () {
    test("FR-1 \"I'm safe\" records the end time on the phone and queues the "
        'ended incident for the backend (API-12)', () async {
      final service = serviceOver(store);
      final active = await service.start(IncidentTrigger.manual);
      clock.advance(const Duration(minutes: 12));

      final ended = await service.end(active.incident);

      final endedAt = DateTime.utc(2026, 12, 7, 22, 43);
      expect(ended.endedAt, endedAt);
      expect(ended.id, active.incident.id);
      expect(await store.active(userId), isNull);
      expect(await service.current(), const NoEmergency());
      expect(sync.incidents.last, ended);
    });

    test('FR-1 the end time is set once: ending an ended incident changes '
        'nothing', () async {
      final service = serviceOver(store);
      final active = await service.start(IncidentTrigger.manual);
      final ended = await service.end(active.incident);
      final queued = sync.incidents.length;
      clock.advance(const Duration(minutes: 5));

      expect(await service.end(ended), ended);
      expect(sync.incidents, hasLength(queued));
    });

    test('BR-14 when the phone cannot save the end, the end still goes to '
        'the backend, and the failure is logged', () async {
      final service = serviceOver(_FullStorage());
      final incident = Incident(
        id: 'incident-1',
        trigger: IncidentTrigger.manual,
        startedAt: DateTime.utc(2026, 12, 7, 22, 30),
      );

      final ended = await service.end(incident);

      expect(ended.endedAt, DateTime.utc(2026, 12, 7, 22, 31));
      expect(sync.incidents.single, ended);
      expect(errorsLogged(), ['The end of an emergency could not be saved']);
    });

    test('FR-44 when the queue cannot be saved, the end is still kept on the '
        'phone, and the failure is logged', () async {
      final service = serviceOver(store);
      final active = await service.start(IncidentTrigger.manual);
      sync.failing = true;

      await service.end(active.incident);

      expect(await store.active(userId), isNull);
      expect(errorsLogged(), [
        'The end of an emergency could not be queued for the backend',
      ]);
    });
  });

  group('After the end: the alerts stop, then the contacts are told (FR-1, '
      'FR-25, BR-5)', () {
    final ended = Incident(
      id: 'incident-9',
      trigger: IncidentTrigger.manual,
      startedAt: testTime,
      endedAt: testTime.add(const Duration(minutes: 5)),
    );

    setUp(() async {
      await database.into(database.users).insert(aUser(id: userId));
      await database
          .into(database.trustedContacts)
          .insert(aContact(ownerUserId: userId, phoneNumber: '+923001111111'));
    });

    test('FR-1 BR-5 offline, the contacts are told by SMS', () async {
      connectivity.disconnect();

      await serviceOver(store).followUpEnd(ended);

      expect(sms.sent.single.phoneNumber, '+923001111111');
    });

    test('FR-25 the alerts stop before the contacts are told, so no alert '
        'reaches them after "is safe"', () async {
      connectivity.disconnect();
      final stopping = Completer<void>();
      communicator.holdEnd = stopping;

      final following = serviceOver(store).followUpEnd(ended);
      await pumpEventQueue();
      expect(communicator.ended, [ended]);
      expect(sms.sent, isEmpty);

      stopping.complete();
      await following;
      expect(sms.sent, hasLength(1));
    });

    test('BR-14 alerts that could not be stopped are logged, and the contacts '
        'are still told', () async {
      connectivity.disconnect();
      communicator.endFailure = Exception('Database locked.');

      await serviceOver(store).followUpEnd(ended);

      expect(sms.sent, hasLength(1));
      expect(errorsLogged(), [
        'The alerts could not be stopped for an ended emergency',
      ]);
    });

    test('FR-1 online, the phone sends no SMS: the backend tells the contacts '
        'by push when the ended incident reaches it', () async {
      await serviceOver(store).followUpEnd(ended);

      expect(sms.sent, isEmpty);
    });

    test('BR-14 a failure while telling the contacts is logged', () async {
      connectivity.disconnect();

      await serviceOver(
        store,
        audience: _UnreadableAudience(),
      ).followUpEnd(ended);

      expect(errorsLogged(), [
        'The contacts could not be told that the user is safe',
      ]);
    });
  });

  group('What SCR-13 shows (FR-27, USE-2)', () {
    test('FR-27 the overview follows the alerts as they change', () async {
      final service = serviceOver(store);
      final active = await service.start(IncidentTrigger.manual);
      await database
          .into(database.trustedContacts)
          .insert(aContact(ownerUserId: userId, name: 'Ali'));
      final overviews = service
          .watchOverview(active.incident.id)
          .map((overview) => overview.alerts);

      final seen = expectLater(
        overviews,
        emitsInOrder([
          [const ContactAlert(contactName: 'Ali')],
          [
            const ContactAlert(
              contactName: 'Ali',
              channel: AlertChannel.push,
              status: AlertStatus.successful,
            ),
          ],
        ]),
      );
      await pumpEventQueue();
      await database
          .into(database.emergencyAlerts)
          .insert(
            anAlert(
              incidentId: active.incident.id,
              status: AlertStatus.successful,
            ),
          );
      await seen;
    });

    test('BR-14 a failed read of the overview is logged, and the screen keeps '
        'what it showed', () async {
      final overviews = serviceOver(_FullStorage()).watchOverview('incident-1');

      await expectLater(overviews, emitsDone);
      expect(errorsLogged(), ['The emergency overview could not be read']);
    });
  });
}
