import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/features/emergency/data/incident_store.dart';
import 'package:safetysystem/features/emergency/domain/emergency_service.dart';
import 'package:safetysystem/features/emergency/domain/emergency_sources.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';

import '../../../support/counting_ids.dart';
import '../../../support/fake_auth_service.dart';
import '../../../support/fake_clock.dart';
import '../../../support/fake_location_source.dart';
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
  Future<void> saveLocation(LocationEvidence evidence) async => throw _diskFull;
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
  late String userId;

  EmergencyService serviceOver(LocalIncidents local) => EmergencyService(
    auth: auth,
    local: local,
    sync: sync,
    communicator: communicator,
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
  });
  tearDown(() => database.close());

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
        expect(location.timeLimits, [AppConstants.startLocationTimeLimit]);
      },
    );

    test('FR-36 when the phone finds no location, it is kept as unavailable, '
        'and the emergency goes on', () async {
      location.fix = null;
      final service = serviceOver(store);
      final active = await service.start(IncidentTrigger.manual);
      clock.advance(AppConstants.startLocationTimeLimit);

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
}
