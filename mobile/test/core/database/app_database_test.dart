import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/database/app_database.dart';

import '../../support/database_rows.dart';

const _deviceTables = [
  'users',
  'consents',
  'trusted_contacts',
  'journeys',
  'journey_locations',
  'risk_events',
  'incidents',
  'evidence',
  'incident_shares',
  'emergency_alerts',
  'queued_operations',
  'learned_profiles',
];

late AppDatabase _database;

Future<List<String>> _namesOf(String type) async {
  final rows = await _database
      .customSelect(
        "SELECT name FROM sqlite_master WHERE type = ? AND name NOT LIKE 'sqlite_%'",
        variables: [Variable.withString(type)],
      )
      .get();
  return rows.map((row) => row.read<String>('name')).toList();
}

Future<List<String>> _locationIds() async {
  final locations = await _database.select(_database.journeyLocations).get();
  return locations.map((location) => location.id).toList();
}

Future<void> _addJourneyWithTrail(String journeyId, {DateTime? endedAt}) async {
  await _database
      .into(_database.journeys)
      .insert(aJourney(id: journeyId, endedAt: endedAt));
  await _database
      .into(_database.journeyLocations)
      .insert(aJourneyLocation(id: '$journeyId-point', journeyId: journeyId));
}

void main() {
  setUp(() => _database = AppDatabase(NativeDatabase.memory()));
  tearDown(() => _database.close());

  group('Local database schema (CON-2, SRS 4.4)', () {
    test('CON-2 a fresh install creates every device-side table, at schema version 1', () async {
      expect(await _namesOf('table'), unorderedEquals(_deviceTables));

      final version = await _database
          .customSelect('PRAGMA user_version')
          .getSingle();
      expect(version.read<int>('user_version'), 1);
    });

    test(
      'CON-2 a fresh install creates the indexes for the lists and lookups',
      () async {
        expect(
          await _namesOf('index'),
          unorderedEquals([
            'journeys_started_at_index',
            'journey_locations_journey_id_index',
            'risk_events_journey_id_index',
            'risk_events_incident_id_index',
            'incidents_started_at_index',
            'evidence_incident_id_index',
            'incident_shares_trusted_contact_id_index',
            'emergency_alerts_incident_id_index',
            'emergency_alerts_trusted_contact_id_index',
            'emergency_alerts_status_index',
          ]),
        );
      },
    );

    test(
      'SRS 4.4 stores values by name and times as ISO 8601 UTC text',
      () async {
        await _database.into(_database.trustedContacts).insert(aContact());

        final row = await _database
            .customSelect('SELECT status, invited_at FROM trusted_contacts')
            .getSingle();

        expect(row.read<String>('status'), 'active');
        expect(row.read<String>('invited_at'), '2026-12-05T09:30:00.000Z');
      },
    );

    test('SRS 4.4 a journey location must belong to a journey (foreign keys are on)', () async {
      await expectLater(
        _database
            .into(_database.journeyLocations)
            .insert(aJourneyLocation(id: 'point-1')),
        throwsA(isA<SqliteException>()),
      );
    });

    test(
      'SRS 4.4 deleting an incident deletes its evidence, shares and alerts',
      () async {
        await _database.into(_database.trustedContacts).insert(aContact());
        await _database.into(_database.incidents).insert(anIncident());
        await _database.into(_database.evidence).insert(someEvidence());
        await _database.into(_database.incidentShares).insert(aShare());
        await _database.into(_database.emergencyAlerts).insert(anAlert());

        await _database.delete(_database.incidents).go();

        expect(await _database.select(_database.evidence).get(), isEmpty);
        expect(await _database.select(_database.incidentShares).get(), isEmpty);
        expect(
          await _database.select(_database.emergencyAlerts).get(),
          isEmpty,
        );
        expect(
          await _database.select(_database.trustedContacts).get(),
          hasLength(1),
        );
      },
    );

    test('FR-52 a trusted contact cannot be added twice', () async {
      await _database.into(_database.trustedContacts).insert(aContact());

      await expectLater(
        _database
            .into(_database.trustedContacts)
            .insert(aContact(id: 'contact-2')),
        throwsA(isA<SqliteException>()),
      );
    });

    test('FR-27 one emergency alert per contact per incident', () async {
      await _database.into(_database.trustedContacts).insert(aContact());
      await _database.into(_database.incidents).insert(anIncident());
      await _database.into(_database.emergencyAlerts).insert(anAlert());

      await expectLater(
        _database
            .into(_database.emergencyAlerts)
            .insert(anAlert(id: 'alert-2')),
        throwsA(isA<SqliteException>()),
      );
    });
  });

  group('Journey trail retention (SRS 4.4, 30 days)', () {
    final now = DateTime.utc(2026, 12, 5, 12);
    const retention = AppConstants.journeyTrailRetention;

    test('SRS 4.4 deletes the trail of a journey that ended more than 30 days ago and keeps the journey', () async {
      await _addJourneyWithTrail(
        'old',
        endedAt: now.subtract(retention).subtract(const Duration(seconds: 1)),
      );

      expect(await _database.deleteExpiredJourneyLocations(now), 1);
      expect(await _locationIds(), isEmpty);
      expect(await _database.select(_database.journeys).get(), hasLength(1));
    });

    test('SRS 4.4 keeps the trail of an active journey and of one that ended 30 days ago or less', () async {
      await _addJourneyWithTrail('active');
      await _addJourneyWithTrail(
        'exactly-30-days',
        endedAt: now.subtract(retention),
      );
      await _addJourneyWithTrail(
        'recent',
        endedAt: now.subtract(const Duration(days: 1)),
      );

      expect(await _database.deleteExpiredJourneyLocations(now), 0);
      expect(
        await _locationIds(),
        unorderedEquals([
          'active-point',
          'exactly-30-days-point',
          'recent-point',
        ]),
      );
    });

    test('SRS 4.4 deletes only the expired trails when old and recent journeys are mixed', () async {
      await _addJourneyWithTrail(
        'old',
        endedAt: now.subtract(const Duration(days: 45)),
      );
      await _addJourneyWithTrail(
        'recent',
        endedAt: now.subtract(const Duration(days: 2)),
      );

      expect(await _database.deleteExpiredJourneyLocations(now), 1);
      expect(await _locationIds(), ['recent-point']);
    });
  });
}
