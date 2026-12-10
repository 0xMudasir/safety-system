import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/geo/geo_point.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/features/journey/data/journey_store.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/domain/journey.dart';
import 'package:safetysystem/features/journey/domain/journey_overview.dart';
import 'package:safetysystem/features/journey/domain/journey_point.dart';
import 'package:safetysystem/features/journey/domain/journey_service.dart';
import 'package:safetysystem/features/journey/domain/journey_sources.dart';
import 'package:safetysystem/features/journey/domain/journey_summary.dart';
import 'package:safetysystem/features/journey/domain/monitored_journey.dart';
import 'package:safetysystem/features/journey/domain/route_source.dart';

import '../../../support/counting_ids.dart';
import '../../../support/database_rows.dart';
import '../../../support/fake_auth_service.dart';
import '../../../support/fake_clock.dart';
import '../../../support/fake_location_source.dart';
import '../../../support/fake_route_source.dart';
import '../../../support/recording_journey_sync.dart';
import '../../../support/recording_logger.dart';

const _airUniversity = Destination(
  name: 'Air University',
  address: 'Islamabad Capital Territory, Pakistan',
  latitude: 33.7138,
  longitude: 73.0247,
);

const _here = GeoPoint(33.6844, 73.0479);
const _email = 'ayesha.khan@example.com';

void main() {
  late FakeAuthService auth;
  late AppDatabase database;
  late FakeRouteSource routes;
  late FakeLocationSource location;
  late RecordingJourneySync sync;
  late FakeClock clock;
  late RecordingLogger logger;
  late JourneyService service;
  late String userId;

  setUp(() {
    auth = FakeAuthService()
      ..addAccount(email: _email, password: 'safe-journey-26')
      ..restoreSignIn(_email);
    userId = auth.currentUser!.id;
    database = AppDatabase(NativeDatabase.memory());
    routes = FakeRouteSource();
    location = FakeLocationSource();
    sync = RecordingJourneySync();
    clock = FakeClock(DateTime.utc(2026, 12, 9, 17, 30));
    logger = RecordingLogger();
    service = JourneyService(
      auth: auth,
      local: JourneyStore(database),
      routes: routes,
      location: location,
      sync: sync,
      ids: CountingIds('journey'),
      clock: clock,
      logger: logger,
    );
  });
  tearDown(() => database.close());

  group('Route at journey start (FR-13, FR-17, ADR-9)', () {
    test('FR-13 asks for the driving route from the user to the '
        'destination', () async {
      final route = await service.routeTo(_airUniversity, from: _here);

      expect(route, testRoute);
      expect(routes.requests, [(_here, const GeoPoint(33.7138, 73.0247))]);
    });

    test('FR-13 a route the service refuses is logged, and the user is '
        'told', () async {
      routes.failure = const RouteUnavailable(401);

      await expectLater(
        service.routeTo(_airUniversity, from: _here),
        throwsA(isA<RouteUnavailable>()),
      );
      expect(logger.entries, [
        (LogLevel.error, 'The driving route was refused'),
      ]);
    });

    for (final failure in const [
      RouteUnreachable('offline'),
      RouteNotFound(),
    ]) {
      test('USE-6 $failure is the user\'s to fix: nothing is logged', () async {
        routes.failure = failure;

        await expectLater(
          service.routeTo(_airUniversity, from: _here),
          throwsA(same(failure)),
        );
        expect(logger.entries, isEmpty);
      });
    }

    test('FR-13 FR-17 ADR-9 a started journey keeps its route on the phone, '
        'and the user is expected there after its travel time', () async {
      final journey = await service.start(_airUniversity, testRoute);

      final expected = Journey(
        id: 'journey-1',
        destination: _airUniversity,
        route: testRoute,
        startedAt: DateTime.utc(2026, 12, 9, 17, 30),
        expectedArrivalAt: DateTime.utc(2026, 12, 9, 17, 54, 57),
      );
      expect(journey, expected);
      final row = await database.select(database.journeys).getSingle();
      expect(row.id, 'journey-1');
      expect(row.userId, userId);
      expect(row.plannedRoute, testRoute.encoded);
      expect(row.expectedArrivalAt, expected.expectedArrivalAt);
      expect(row.status, JourneyStatus.active);
      expect(logger.entries, [(LogLevel.info, 'Journey started')]);
    });

    test('FR-21 API-11 a started journey\'s summary is queued for the '
        'backend at once, before any safety check it leads to', () async {
      final journey = await service.start(_airUniversity, testRoute);

      expect(sync.journeys, [journey!.summary]);
    });

    test('BR-14 a journey whose summary can\'t be queued still starts, and '
        'the failure is logged', () async {
      sync.failing = true;

      final journey = await service.start(_airUniversity, testRoute);

      expect(journey, isNotNull);
      expect(await service.activeJourneyId(), journey!.id);
      expect(logger.entries, [
        (LogLevel.info, 'Journey started'),
        (LogLevel.error, 'The journey could not be queued for the backend'),
      ]);
    });

    test('FR-17 the times are kept in UTC', () async {
      clock = FakeClock(DateTime(2026, 12, 9, 22, 30));
      service = JourneyService(
        auth: auth,
        local: JourneyStore(database),
        routes: routes,
        location: location,
        sync: sync,
        ids: CountingIds('journey'),
        clock: clock,
        logger: logger,
      );

      final journey = (await service.start(_airUniversity, testRoute))!;

      expect(journey.startedAt.isUtc, isTrue);
      expect(journey.startedAt, DateTime(2026, 12, 9, 22, 30).toUtc());
      expect(journey.expectedArrivalAt.isUtc, isTrue);
    });

    test('FR-13 while a journey goes on, no other starts', () async {
      await service.start(_airUniversity, testRoute);
      logger.entries.clear();

      expect(await service.start(_airUniversity, testRoute), isNull);
      expect(await database.select(database.journeys).get(), hasLength(1));
      expect(logger.entries, isEmpty);
    });

    test('a journey of another user doesn\'t stop the user\'s', () async {
      await JourneyStore(database).save(
        'someone-else',
        Journey(
          id: 'their-journey',
          destination: _airUniversity,
          route: testRoute,
          startedAt: clock.now(),
          expectedArrivalAt: clock.now(),
        ),
      );

      expect(await service.start(_airUniversity, testRoute), isNotNull);
    });

    test('no journey starts while signed out', () async {
      await auth.signOut();

      await expectLater(
        service.start(_airUniversity, testRoute),
        throwsStateError,
      );
      expect(await database.select(database.journeys).get(), isEmpty);
    });
  });

  group('Tracking the journey (FR-15, FR-20, UC-06)', () {
    Future<List<JourneyLocationRow>> kept() =>
        database.select(database.journeyLocations).get();

    test('FR-15 FR-20 a reading of the journey going on is kept on the '
        'phone, and its place given for the monitoring', () async {
      final journey = (await service.start(_airUniversity, testRoute))!;

      final place = await service.recordLocation(journey.id);

      expect(place, const GeoPoint(33.6844, 73.0479));

      final point = (await kept()).single;
      expect(point.id, 'journey-2');
      expect(point.journeyId, journey.id);
      expect(point.latitude, location.fix!.latitude);
      expect(point.longitude, location.fix!.longitude);
      expect(point.accuracyMeters, location.fix!.accuracyMeters);
      expect(point.recordedAt, location.fix!.recordedAt);
      expect(location.timeLimits, [AppConstants.journeyLocationTimeLimit]);
    });

    test('FR-15 PER-2 a reading takes at most 10 s, less than the 15 s '
        'between readings, itself within 30 s', () {
      expect(AppConstants.journeyLocationInterval, const Duration(seconds: 15));
      expect(
        AppConstants.journeyLocationTimeLimit,
        const Duration(seconds: 10),
      );
      expect(
        AppConstants.journeyLocationTimeLimit,
        lessThan(AppConstants.journeyLocationInterval),
      );
    });

    test('UC-06 E1 without a location in time, nothing is kept and nothing '
        'is logged', () async {
      final journey = (await service.start(_airUniversity, testRoute))!;
      location.fix = null;

      expect(await service.recordLocation(journey.id), isNull);
      expect(await kept(), isEmpty);
      expect(logger.entries, [(LogLevel.info, 'Journey started')]);
    });

    test('FR-15 a reading location services don\'t report as valid isn\'t '
        'used', () async {
      final journey = (await service.start(_airUniversity, testRoute))!;
      location.fix = LocationFix(
        latitude: 33.6844,
        longitude: 73.0479,
        accuracyMeters: 0,
        recordedAt: testTime,
      );

      expect(await service.recordLocation(journey.id), isNull);
      expect(await kept(), isEmpty);
    });

    test('FR-15 once the journey has ended, nothing is kept', () async {
      await database
          .into(database.journeys)
          .insert(aJourney(endedAt: testTime));

      expect(await service.recordLocation('journey-1'), isNull);
      expect(await kept(), isEmpty);
    });

    test('BR-14 a reading that can\'t be kept is logged, and tracking goes '
        'on', () async {
      service = JourneyService(
        auth: auth,
        local: _RefusingJourneys(),
        routes: routes,
        location: location,
        sync: sync,
        ids: CountingIds('journey'),
        clock: clock,
        logger: logger,
      );

      expect(await service.recordLocation('journey-1'), isNull);
      expect(logger.entries, [
        (LogLevel.error, 'The location of a journey could not be kept'),
      ]);
    });

    test('FR-20 the journey going on is read from the phone, so it goes on '
        'after a restart', () async {
      expect(await service.activeJourneyId(), isNull);

      final journey = (await service.start(_airUniversity, testRoute))!;

      expect(await service.activeJourneyId(), journey.id);
    });

    test('no journey goes on while signed out', () async {
      await service.start(_airUniversity, testRoute);
      await auth.signOut();

      expect(await service.activeJourneyId(), isNull);
    });

    test('FR-20 the journey going on is told after each change, in '
        'order', () async {
      final told = <String?>[];
      final subscription = service.activeJourneyIds().listen(told.add);
      addTearDown(subscription.cancel);

      final journey = (await service.start(_airUniversity, testRoute))!;
      await pumpEventQueue();
      await database
          .update(database.journeys)
          .write(const JourneysCompanion(status: Value(JourneyStatus.ended)));
      await pumpEventQueue();

      expect(told, [journey.id, null]);
    });

    test('BR-14 a read that fails is logged, and the next change reads it '
        'again', () async {
      final journeys = _RefusingJourneys()..failReads = true;
      service = JourneyService(
        auth: auth,
        local: journeys,
        routes: routes,
        location: location,
        sync: sync,
        ids: CountingIds('journey'),
        clock: clock,
        logger: logger,
      );
      final told = <String?>[];
      final subscription = service.activeJourneyIds().listen(told.add);
      addTearDown(subscription.cancel);
      addTearDown(journeys.close);

      journeys.change();
      await pumpEventQueue();
      journeys.failReads = false;
      journeys.change();
      await pumpEventQueue();

      expect(told, [null]);
      expect(logger.entries, [
        (LogLevel.error, 'The journey going on could not be read'),
      ]);
    });
  });

  group('Ending the journey (FR-14, FR-20, FR-21)', () {
    JourneyService refusingService() => JourneyService(
      auth: auth,
      local: _RefusingJourneys(),
      routes: routes,
      location: location,
      sync: sync,
      ids: CountingIds('journey'),
      clock: clock,
      logger: logger,
    );

    test('FR-14 FR-20 the end is kept on the phone, so the journey no '
        'longer goes on', () async {
      final journey = (await service.start(_airUniversity, testRoute))!;
      clock.advance(const Duration(minutes: 20));

      expect(await service.end(journey.id), isTrue);

      final row = await database.select(database.journeys).getSingle();
      expect(row.endedAt, DateTime.utc(2026, 12, 9, 17, 50));
      expect(row.status, JourneyStatus.ended);
      expect(await service.activeJourneyId(), isNull);
      expect(logger.entries.last, (LogLevel.info, 'Journey ended'));
    });

    test('FR-21 API-10 the ended summary is queued for the backend, with '
        'the end time in UTC', () async {
      final journey = (await service.start(_airUniversity, testRoute))!;
      clock.advance(const Duration(minutes: 20));

      await service.end(journey.id);

      expect(sync.journeys, [
        journey.summary,
        JourneySummary(
          id: journey.id,
          destinationName: 'Air University',
          destination: const GeoPoint(33.7138, 73.0247),
          startedAt: journey.startedAt,
          endedAt: DateTime.utc(2026, 12, 9, 17, 50),
        ),
      ]);
      expect(sync.journeys.last.endedAt!.isUtc, isTrue);
      expect(sync.journeys.last.status, JourneyStatus.ended);
    });

    test('FR-14 the end time is kept and sent in UTC', () async {
      clock = FakeClock(DateTime(2026, 12, 9, 22, 30));
      service = JourneyService(
        auth: auth,
        local: JourneyStore(database),
        routes: routes,
        location: location,
        sync: sync,
        ids: CountingIds('journey'),
        clock: clock,
        logger: logger,
      );
      final journey = (await service.start(_airUniversity, testRoute))!;

      await service.end(journey.id);

      final endedAt = sync.journeys.last.endedAt!;
      expect(endedAt.isUtc, isTrue);
      expect(endedAt, DateTime(2026, 12, 9, 22, 30).toUtc());
    });

    test('FR-14 a journey that has already ended counts as ended: its end '
        'is neither kept nor queued again', () async {
      final journey = (await service.start(_airUniversity, testRoute))!;
      await service.end(journey.id);
      clock.advance(const Duration(minutes: 1));
      logger.entries.clear();

      expect(await service.end(journey.id), isTrue);

      expect(sync.journeys, hasLength(2));
      final row = await database.select(database.journeys).getSingle();
      expect(row.endedAt, DateTime.utc(2026, 12, 9, 17, 30));
      expect(logger.entries, isEmpty);
    });

    test('BR-14 an end that can\'t be queued still ends the journey, and '
        'the failure is logged', () async {
      final journey = (await service.start(_airUniversity, testRoute))!;
      sync.failing = true;

      expect(await service.end(journey.id), isTrue);

      expect(await service.activeJourneyId(), isNull);
      expect(logger.entries.skip(1), [
        (LogLevel.info, 'Journey ended'),
        (
          LogLevel.error,
          'The end of a journey could not be queued for the backend',
        ),
      ]);
    });

    test('UI-5 an end that can\'t be kept leaves the journey going on, and '
        'is logged, so the user can try again', () async {
      service = refusingService();

      expect(await service.end('journey-1'), isFalse);

      expect(sync.journeys, isEmpty);
      expect(logger.entries, [
        (LogLevel.error, 'The end of a journey could not be kept'),
      ]);
    });

    test('FR-14 the journey going on is read as SCR-11 shows it', () async {
      final journey = (await service.start(_airUniversity, testRoute))!;

      final overview = await service.overviewOf(journey.id);

      expect(overview?.destinationName, 'Air University');
      expect(overview?.path, testRoutePath);
      expect(overview?.expectedArrivalAt, journey.expectedArrivalAt);
    });

    test('BR-14 a journey that can\'t be read has no overview, and the '
        'failure is logged', () async {
      service = refusingService();

      expect(await service.overviewOf('journey-1'), isNull);
      expect(logger.entries, [
        (LogLevel.error, 'The journey could not be read'),
      ]);
    });
  });

  group('Monitoring the journey (FR-16 to FR-18, UC-06)', () {
    test('FR-16 FR-17 the journey going on is monitored along its route, '
        'with the user\'s thresholds', () async {
      await database.into(database.users).insert(aUser(id: userId));
      final journey = (await service.start(_airUniversity, testRoute))!;

      final monitor = (await service.monitorOf(journey.id))!;

      expect(monitor.journeyId, journey.id);
      expect(monitor.progress.onRoute, isNull);
      expect(monitor.progress.distanceLeftMeters, closeTo(4327.9, 1));
      expect(monitor.progress.expectedArrival, journey.expectedArrivalAt);
    });

    test('FR-16 once the journey has ended, it isn\'t monitored', () async {
      await database.into(database.users).insert(aUser());
      await database
          .into(database.journeys)
          .insert(aJourney(endedAt: testTime));

      expect(await service.monitorOf('journey-1'), isNull);
    });

    test('BR-14 a journey that can\'t be read isn\'t monitored, and the '
        'failure is logged', () async {
      service = JourneyService(
        auth: auth,
        local: _RefusingJourneys(),
        routes: routes,
        location: location,
        sync: sync,
        ids: CountingIds('journey'),
        clock: clock,
        logger: logger,
      );

      expect(await service.monitorOf('journey-1'), isNull);
      expect(logger.entries, [
        (LogLevel.error, 'The journey could not be read for its monitoring'),
      ]);
    });
  });
}

/// A phone database that keeps no reading and can't read a journey for its
/// monitoring, and fails to read the journey going on while [failReads].
final class _RefusingJourneys implements LocalJourneys {
  bool failReads = false;
  final _changes = StreamController<void>.broadcast();

  /// A write to the journeys.
  void change() => _changes.add(null);

  Future<void> close() => _changes.close();

  @override
  Future<String?> activeId(String userId) async =>
      failReads ? throw Exception('disk busy') : null;

  @override
  Stream<void> changes() => _changes.stream;

  @override
  Future<void> save(String userId, Journey journey) async {}

  @override
  Future<JourneySummary?> end(String journeyId, DateTime endedAt) async =>
      throw Exception('disk full');

  @override
  Future<JourneyOverview?> overview(String journeyId) async =>
      throw Exception('disk busy');

  @override
  Future<bool> saveLocation(JourneyPoint point) async =>
      throw Exception('disk full');

  @override
  Future<MonitoredJourney?> monitored(String journeyId) async =>
      throw Exception('disk busy');
}
