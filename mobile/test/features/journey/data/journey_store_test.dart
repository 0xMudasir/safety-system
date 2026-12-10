import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/geo/geo_point.dart';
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

      final saved = await store.saveLocation(
        JourneyPoint(id: 'point-1', journeyId: 'journey-1', fix: fix),
      );

      expect(saved, isTrue);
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

      final saved = await store.saveLocation(
        JourneyPoint(id: 'point-1', journeyId: 'journey-1', fix: fix),
      );

      expect(saved, isFalse);
      expect(await kept(), isEmpty);
    });

    test('a reading of another journey than the one going on keeps '
        'nothing', () async {
      await store.save(testUserId, _journey('journey-1'));

      final saved = await store.saveLocation(
        JourneyPoint(id: 'point-1', journeyId: 'journey-2', fix: fix),
      );

      expect(saved, isFalse);
      expect(await kept(), isEmpty);
    });
  });

  group('JourneyStore monitoring (FR-16 to FR-18, BR-2)', () {
    setUp(() async {
      await database.into(database.users).insert(aUser());
      await store.save(testUserId, _journey('journey-1'));
    });

    test('FR-16 FR-17 gives the journey\'s route and times, with the user\'s '
        'thresholds', () async {
      await database
          .update(database.users)
          .write(
            const UsersCompanion(
              routeDeviationMeters: Value(250),
              delayThresholdMinutes: Value(20),
            ),
          );

      final journey = (await store.monitored('journey-1'))!;

      expect(journey.id, 'journey-1');
      expect(journey.path, testRoutePath);
      expect(journey.startedAt, testTime);
      expect(journey.expectedArrivalAt, testTime.add(testRoute.travelTime));
      expect(journey.deviationThresholdMeters, 250);
      expect(journey.delayThreshold, const Duration(minutes: 20));
      expect(journey.lastPlace, isNull);
    });

    test('FR-20 gives the newest place on the trail', () async {
      await database
          .into(database.journeyLocations)
          .insert(
            JourneyLocationsCompanion.insert(
              id: 'point-2',
              journeyId: 'journey-1',
              latitude: 33.699,
              longitude: 73.0479,
              accuracyMeters: 9,
              recordedAt: testTime.add(const Duration(seconds: 30)),
            ),
          );
      await database
          .into(database.journeyLocations)
          .insert(aJourneyLocation(id: 'point-1'));

      final journey = (await store.monitored('journey-1'))!;

      expect(journey.lastPlace, const GeoPoint(33.699, 73.0479));
    });

    /// A point of journey-1 [seconds] after [testTime].
    Future<void> keepPoint(String id, int seconds, GeoPoint place) => database
        .into(database.journeyLocations)
        .insert(
          JourneyLocationsCompanion.insert(
            id: id,
            journeyId: 'journey-1',
            latitude: place.latitude,
            longitude: place.longitude,
            accuracyMeters: 9,
            recordedAt: testTime.add(Duration(seconds: seconds)),
          ),
        );

    Future<void> asked(
      String id,
      RiskEventReason reason,
      int seconds, {
      String journeyId = 'journey-1',
    }) => database
        .into(database.riskEvents)
        .insert(
          RiskEventsCompanion.insert(
            id: id,
            userId: testUserId,
            journeyId: Value(journeyId),
            reason: reason,
            occurredAt: testTime.add(Duration(seconds: seconds)),
            outcome: SafetyCheckOutcome.safe,
          ),
        );

    test('FR-20 A5.5 before any check, gives the newest 3 places, oldest '
        'first', () async {
      const places = [
        GeoPoint(33.69, 73.0479),
        GeoPoint(33.691, 73.0479),
        GeoPoint(33.692, 73.0479),
        GeoPoint(33.693, 73.0479),
        GeoPoint(33.694, 73.0479),
      ];
      for (final (index, place) in places.indexed) {
        await keepPoint('point-$index', index * 15, place);
      }

      final journey = (await store.monitored('journey-1'))!;

      expect(journey.recentPlaces, const [
        GeoPoint(33.692, 73.0479),
        GeoPoint(33.693, 73.0479),
        GeoPoint(33.694, 73.0479),
      ]);
      expect(journey.lastPlace, const GeoPoint(33.694, 73.0479));
      expect(journey.deviationAsked, isFalse);
      expect(journey.delayAsked, isFalse);
    });

    test('FR-20 FR-19 gives the checks already started for the journey, and '
        'the places kept since its last deviation check', () async {
      await keepPoint('point-1', 15, const GeoPoint(33.691, 73.0479));
      await asked('check-1', RiskEventReason.routeDeviation, 20);
      await keepPoint('point-2', 30, const GeoPoint(33.692, 73.0479));
      await asked('check-2', RiskEventReason.routeDeviation, 40);
      await keepPoint('point-3', 45, const GeoPoint(33.693, 73.0479));
      await keepPoint('point-4', 60, const GeoPoint(33.694, 73.0479));
      await asked('check-3', RiskEventReason.journeyDelay, 70);

      final journey = (await store.monitored('journey-1'))!;

      expect(journey.deviationAsked, isTrue);
      expect(journey.delayAsked, isTrue);
      expect(journey.recentPlaces, const [
        GeoPoint(33.693, 73.0479),
        GeoPoint(33.694, 73.0479),
      ]);
      expect(journey.lastPlace, const GeoPoint(33.694, 73.0479));
    });

    test('FR-20 with no place kept since the deviation check, there is none '
        'to count again; the one that confirmed it isn\'t counted '
        'twice', () async {
      await keepPoint('point-1', 20, const GeoPoint(33.691, 73.0479));
      await asked('check-1', RiskEventReason.routeDeviation, 20);

      final journey = (await store.monitored('journey-1'))!;

      expect(journey.recentPlaces, isEmpty);
      expect(journey.lastPlace, const GeoPoint(33.691, 73.0479));
      expect(journey.deviationAsked, isTrue);
      expect(journey.delayAsked, isFalse);
    });

    test('FR-20 the places of another journey don\'t count', () async {
      await keepPoint('point-1', 15, const GeoPoint(33.691, 73.0479));
      await database
          .into(database.journeys)
          .insert(aJourney(id: 'journey-2', endedAt: testTime));
      await database
          .into(database.journeyLocations)
          .insert(
            JourneyLocationsCompanion.insert(
              id: 'their-point',
              journeyId: 'journey-2',
              latitude: 33.7,
              longitude: 73.05,
              accuracyMeters: 9,
              recordedAt: testTime.add(const Duration(minutes: 5)),
            ),
          );

      final journey = (await store.monitored('journey-1'))!;

      expect(journey.lastPlace, const GeoPoint(33.691, 73.0479));
      expect(journey.recentPlaces, const [GeoPoint(33.691, 73.0479)]);
    });

    test('the checks of another journey, or of none, don\'t count', () async {
      await database
          .into(database.journeys)
          .insert(aJourney(id: 'journey-2', endedAt: testTime));
      await asked(
        'check-1',
        RiskEventReason.routeDeviation,
        20,
        journeyId: 'journey-2',
      );
      await asked(
        'check-2',
        RiskEventReason.journeyDelay,
        20,
        journeyId: 'journey-2',
      );
      await database
          .into(database.riskEvents)
          .insert(
            RiskEventsCompanion.insert(
              id: 'check-3',
              userId: testUserId,
              reason: RiskEventReason.riskThreshold,
              occurredAt: testTime,
              outcome: SafetyCheckOutcome.safe,
            ),
          );

      final journey = (await store.monitored('journey-1'))!;

      expect(journey.deviationAsked, isFalse);
      expect(journey.delayAsked, isFalse);
    });

    test('FR-16 an ended journey or another one isn\'t monitored', () async {
      await database
          .update(database.journeys)
          .write(
            JourneysCompanion(
              status: const Value(JourneyStatus.ended),
              endedAt: Value(testTime),
            ),
          );

      expect(await store.monitored('journey-1'), isNull);
      expect(await store.monitored('journey-2'), isNull);
    });
  });
}
