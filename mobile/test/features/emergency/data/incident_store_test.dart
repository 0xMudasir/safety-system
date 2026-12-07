import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/features/emergency/data/incident_store.dart';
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
}
