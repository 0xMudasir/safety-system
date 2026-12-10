import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/features/journey/data/journey_store.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/domain/journey.dart';
import 'package:safetysystem/features/journey/domain/journey_point.dart';

import '../../../support/database_rows.dart';
import '../../../support/fake_route_source.dart';

Journey _journey(String id) => Journey(
  id: id,
  destination: const Destination(
    name: 'Air University',
    address: 'Islamabad Capital Territory, Pakistan',
    latitude: 33.7138,
    longitude: 73.0247,
  ),
  route: testRoute,
  startedAt: testTime,
  expectedArrivalAt: testTime.add(testRoute.travelTime),
);

void main() {
  late AppDatabase database;
  late JourneyStore store;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    store = JourneyStore(database);
  });
  tearDown(() => database.close());

  group('JourneyStore (FR-13, ADR-9, SRS 4.4 Journey)', () {
    test('ADR-9 keeps the journey with its route and arrival time, '
        'active', () async {
      await store.save(testUserId, _journey('journey-1'));

      final row = await database.select(database.journeys).getSingle();
      expect(row.id, 'journey-1');
      expect(row.userId, testUserId);
      expect(row.destinationName, 'Air University');
      expect(row.destinationLatitude, 33.7138);
      expect(row.destinationLongitude, 73.0247);
      expect(row.plannedRoute, testRoute.encoded);
      expect(row.startedAt, testTime);
      expect(row.expectedArrivalAt, testTime.add(testRoute.travelTime));
      expect(row.endedAt, isNull);
      expect(row.status, JourneyStatus.active);
    });

    test('FR-13 FR-20 knows the journey of the user going on', () async {
      expect(await store.activeId(testUserId), isNull);

      await store.save(testUserId, _journey('journey-1'));

      expect(await store.activeId(testUserId), 'journey-1');
      expect(await store.activeId('someone-else'), isNull);
    });

    test('an ended journey no longer goes on', () async {
      await database
          .into(database.journeys)
          .insert(aJourney(endedAt: testTime));

      expect(await store.activeId(testUserId), isNull);
    });

    test('FR-20 each write to the journeys is told', () async {
      final changes = <void>[];
      final subscription = store.changes().listen(changes.add);
      addTearDown(subscription.cancel);

      await store.save(testUserId, _journey('journey-1'));
      await pumpEventQueue();

      expect(changes, hasLength(1));
    });
  });

  group('JourneyStore trail (FR-15, FR-20, SRS 4.4 JourneyLocation)', () {
    final fix = LocationFix(
      latitude: 33.7,
      longitude: 73.05,
      accuracyMeters: 8.5,
      recordedAt: testTime.add(const Duration(seconds: 15)),
    );

    Future<List<JourneyLocationRow>> kept() =>
        database.select(database.journeyLocations).get();

    test('FR-15 FR-20 keeps a reading of the journey going on', () async {
      await store.save(testUserId, _journey('journey-1'));

      await store.saveLocation(
        JourneyPoint(id: 'point-1', journeyId: 'journey-1', fix: fix),
      );

      final point = (await kept()).single;
      expect(point.id, 'point-1');
      expect(point.journeyId, 'journey-1');
      expect(point.latitude, 33.7);
      expect(point.longitude, 73.05);
      expect(point.accuracyMeters, 8.5);
      expect(point.recordedAt, fix.recordedAt);
    });

    test('a reading that comes once the journey has ended keeps '
        'nothing', () async {
      await database
          .into(database.journeys)
          .insert(aJourney(endedAt: testTime));

      await store.saveLocation(
        JourneyPoint(id: 'point-1', journeyId: 'journey-1', fix: fix),
      );

      expect(await kept(), isEmpty);
    });

    test('a reading of another journey than the one going on keeps '
        'nothing', () async {
      await store.save(testUserId, _journey('journey-1'));

      await store.saveLocation(
        JourneyPoint(id: 'point-1', journeyId: 'journey-2', fix: fix),
      );

      expect(await kept(), isEmpty);
    });
  });
}
