import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/features/emergency/data/incident_store.dart';
import 'package:safetysystem/features/emergency/domain/emergency_overview.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';

import '../../../support/database_rows.dart';

Incident _incident(String id, {required DateTime startedAt}) =>
    Incident(id: id, trigger: IncidentTrigger.manual, startedAt: startedAt);

final _fix = LocationFix(
  latitude: 33.6844,
  longitude: 73.0479,
  accuracyMeters: 12,
  recordedAt: DateTime.utc(2026, 12, 7, 22, 31, 5),
);

void main() {
  late AppDatabase database;
  late IncidentStore store;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    store = IncidentStore(database);
  });
  tearDown(() => database.close());

  group('IncidentStore (FR-37, SRS 4.4 Incident and Evidence)', () {
    test('FR-37 a saved incident reads back the same, in UTC, waiting to be '
        'synced', () async {
      final incident = _incident('i-1', startedAt: testTime);

      await store.save(testUserId, incident);

      expect(await store.active(testUserId), incident);
      final row = await database.select(database.incidents).getSingle();
      expect(row.userId, testUserId);
      expect(row.syncStatus, SyncStatus.pending);
      expect(row.endedAt, isNull);
    });

    test('UC-02 the active emergency is the newest one not ended', () async {
      await store.save(testUserId, _incident('i-1', startedAt: testTime));
      final later = _incident(
        'i-2',
        startedAt: testTime.add(const Duration(hours: 1)),
      );
      await store.save(testUserId, later);

      expect(await store.active(testUserId), later);

      await (database.update(database.incidents)
            ..where((incident) => incident.id.equals('i-2')))
          .write(IncidentsCompanion(endedAt: Value(testTime)));
      expect((await store.active(testUserId))?.id, 'i-1');
    });

    test('SEC-1 another user has no active emergency here', () async {
      await store.save(testUserId, _incident('i-1', startedAt: testTime));

      expect(await store.active('user-2'), isNull);
    });

    test('FR-36 a location is kept with its coordinates', () async {
      await store.save(testUserId, _incident('i-1', startedAt: testTime));

      await store.saveLocation(
        LocationEvidence(
          id: 'e-1',
          incidentId: 'i-1',
          fix: _fix,
          recordedAt: _fix.recordedAt,
        ),
      );

      final row = await database.select(database.evidence).getSingle();
      expect(row.incidentId, 'i-1');
      expect(row.type, EvidenceType.location);
      expect(row.locationAvailable, isTrue);
      expect(row.latitude, _fix.latitude);
      expect(row.longitude, _fix.longitude);
      expect(row.accuracyMeters, _fix.accuracyMeters);
      expect(row.recordedAt.toUtc(), _fix.recordedAt);
      expect(row.detailText, isNull);
    });

    test(
      'FR-36 a location the phone could not find is kept as unavailable',
      () async {
        await store.save(testUserId, _incident('i-1', startedAt: testTime));

        await store.saveLocation(
          LocationEvidence(
            id: 'e-1',
            incidentId: 'i-1',
            fix: null,
            recordedAt: testTime,
          ),
        );

        final row = await database.select(database.evidence).getSingle();
        expect(row.locationAvailable, isFalse);
        expect(row.latitude, isNull);
        expect(row.longitude, isNull);
        expect(row.accuracyMeters, isNull);
      },
    );
  });

  group('Locations while the emergency goes on (FR-24, PRV-3)', () {
    LocationEvidence reading(String id, LocationFix? fix, DateTime at) =>
        LocationEvidence(id: id, incidentId: 'i-1', fix: fix, recordedAt: at);

    test('PRV-3 a location is kept only while its emergency goes on', () async {
      await store.save(testUserId, _incident('i-1', startedAt: testTime));

      expect(await store.saveLocation(reading('e-1', _fix, testTime)), isTrue);
      await store.end('i-1', testTime.add(const Duration(minutes: 3)));

      expect(await store.saveLocation(reading('e-2', _fix, testTime)), isFalse);
      expect(await store.saveLocation(reading('e-3', null, testTime)), isFalse);
      expect(
        (await database.select(database.evidence).get()).map((row) => row.id),
        ['e-1'],
      );
    });

    test('PRV-3 no location is kept for an emergency the phone does not '
        'have', () async {
      expect(await store.saveLocation(reading('e-1', _fix, testTime)), isFalse);
      expect(await database.select(database.evidence).get(), isEmpty);
    });

    test('FR-24 the newest reading, and the newest the phone had', () async {
      await store.save(testUserId, _incident('i-1', startedAt: testTime));
      await store.save(
        testUserId,
        _incident('i-2', startedAt: testTime.add(const Duration(hours: 1))),
      );
      expect(await store.latestLocation('i-1'), isNull);
      expect(await store.latestKnownLocation('i-1'), isNull);

      final known = reading('e-1', _fix, _fix.recordedAt);
      final unavailable = reading(
        'e-2',
        null,
        _fix.recordedAt.add(const Duration(seconds: 15)),
      );
      await store.saveLocation(known);
      await store.saveLocation(unavailable);
      await store.saveLocation(
        LocationEvidence(
          id: 'e-3',
          incidentId: 'i-2',
          fix: _fix,
          recordedAt: _fix.recordedAt.add(const Duration(hours: 2)),
        ),
      );

      expect(await store.latestLocation('i-1'), unavailable);
      expect(await store.latestKnownLocation('i-1'), known);
    });
  });

  group('Ending (FR-1, CLAUDE.md §4.4)', () {
    test('FR-1 the end time is recorded on the incident, which is no longer '
        'active', () async {
      await store.save(testUserId, _incident('i-1', startedAt: testTime));
      final endedAt = testTime.add(const Duration(minutes: 12));

      await store.end('i-1', endedAt);

      expect(await store.active(testUserId), isNull);
      final row = await database.select(database.incidents).getSingle();
      expect(row.endedAt?.toUtc(), endedAt);
    });

    test('FR-1 the end time is set once: a later end changes nothing, and '
        'other incidents are left as they are', () async {
      await store.save(testUserId, _incident('i-1', startedAt: testTime));
      await store.save(testUserId, _incident('i-2', startedAt: testTime));
      final endedAt = testTime.add(const Duration(minutes: 12));
      await store.end('i-1', endedAt);

      await store.end('i-1', endedAt.add(const Duration(minutes: 5)));

      final rows = await database.select(database.incidents).get();
      final endOf = {for (final row in rows) row.id: row.endedAt?.toUtc()};
      expect(endOf, {'i-1': endedAt, 'i-2': null});
    });
  });

  group('Overview for SCR-13 (FR-27, BR-6, BR-18, FR-36)', () {
    Future<void> addContact(TrustedContactsCompanion contact) =>
        database.into(database.trustedContacts).insert(contact);

    Future<EmergencyOverview> overview() =>
        store.watchOverview(testUserId, 'i-1').first;

    setUp(() => store.save(testUserId, _incident('i-1', startedAt: testTime)));

    test(
      'BR-6 BR-18 only active contacts selected for SOS sharing are '
      'listed, in the order they were added, each pending until alerted',
      () async {
        await addContact(
          aContact(
            id: 'c-2',
            name: 'Hina',
            phoneNumber: '+923002222222',
            invitedAt: testTime.add(const Duration(minutes: 1)),
          ),
        );
        await addContact(aContact(id: 'c-1', name: 'Ali'));
        await addContact(
          aContact(
            id: 'c-3',
            name: 'Sara',
            phoneNumber: '+923003333333',
            status: ContactStatus.invitePending,
          ),
        );
        await addContact(
          aContact(
            id: 'c-4',
            name: 'Zara',
            phoneNumber: '+923004444444',
            sosSharing: false,
          ),
        );
        await addContact(
          aContact(id: 'c-5', name: 'Omar', ownerUserId: 'user-2'),
        );

        expect((await overview()).alerts, const [
          ContactAlert(contactName: 'Ali'),
          ContactAlert(contactName: 'Hina'),
        ]);
      },
    );

    test("FR-27 each contact shows their alert's channel and status for this "
        'emergency only', () async {
      await store.save(testUserId, _incident('i-0', startedAt: testTime));
      await addContact(aContact(id: 'c-1', name: 'Ali'));
      await addContact(
        aContact(id: 'c-2', name: 'Hina', phoneNumber: '+923002222222'),
      );
      await database
          .into(database.emergencyAlerts)
          .insert(
            anAlert(
              id: 'a-1',
              incidentId: 'i-1',
              trustedContactId: 'c-2',
              channel: AlertChannel.sms,
              status: AlertStatus.retrying,
            ),
          );
      await database
          .into(database.emergencyAlerts)
          .insert(
            anAlert(
              id: 'a-0',
              incidentId: 'i-0',
              trustedContactId: 'c-1',
              status: AlertStatus.failed,
            ),
          );

      expect((await overview()).alerts, const [
        ContactAlert(contactName: 'Ali'),
        ContactAlert(
          contactName: 'Hina',
          channel: AlertChannel.sms,
          status: AlertStatus.retrying,
        ),
      ]);
    });

    test('FR-36 the latest location of this emergency is shown, available or '
        'not', () async {
      expect((await overview()).location, isNull);

      final first = LocationEvidence(
        id: 'e-1',
        incidentId: 'i-1',
        fix: _fix,
        recordedAt: _fix.recordedAt,
      );
      await store.saveLocation(first);
      expect((await overview()).location, first);

      final unavailable = LocationEvidence(
        id: 'e-2',
        incidentId: 'i-1',
        fix: null,
        recordedAt: _fix.recordedAt.add(const Duration(minutes: 1)),
      );
      await store.saveLocation(unavailable);
      expect((await overview()).location, unavailable);
    });

    test('FR-27 the overview is read again when an alert changes', () async {
      await addContact(aContact(id: 'c-1', name: 'Ali'));
      final statuses = store
          .watchOverview(testUserId, 'i-1')
          .map((overview) => overview.alerts.single.status);

      final seen = expectLater(
        statuses,
        emitsInOrder([AlertStatus.pending, AlertStatus.successful]),
      );
      await pumpEventQueue();
      await database
          .into(database.emergencyAlerts)
          .insert(
            anAlert(
              incidentId: 'i-1',
              trustedContactId: 'c-1',
              status: AlertStatus.successful,
            ),
          );
      await seen;
    });
  });
}
