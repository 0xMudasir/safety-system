import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/features/journey/data/journey_store.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/domain/journey.dart';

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

    test('FR-13 knows whether a journey of the user goes on', () async {
      expect(await store.hasActive(testUserId), isFalse);

      await store.save(testUserId, _journey('journey-1'));

      expect(await store.hasActive(testUserId), isTrue);
      expect(await store.hasActive('someone-else'), isFalse);
    });

    test('an ended journey no longer goes on', () async {
      await database
          .into(database.journeys)
          .insert(aJourney(endedAt: testTime));

      expect(await store.hasActive(testUserId), isFalse);
    });
  });
}
