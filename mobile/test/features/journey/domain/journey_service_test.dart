import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/geo/geo_point.dart';
import 'package:safetysystem/features/journey/data/journey_store.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/domain/journey.dart';
import 'package:safetysystem/features/journey/domain/journey_service.dart';
import 'package:safetysystem/features/journey/domain/route_source.dart';

import '../../../support/counting_ids.dart';
import '../../../support/fake_auth_service.dart';
import '../../../support/fake_clock.dart';
import '../../../support/fake_route_source.dart';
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
    clock = FakeClock(DateTime.utc(2026, 12, 9, 17, 30));
    logger = RecordingLogger();
    service = JourneyService(
      auth: auth,
      local: JourneyStore(database),
      routes: routes,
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

    test('FR-17 the times are kept in UTC', () async {
      clock = FakeClock(DateTime(2026, 12, 9, 22, 30));
      service = JourneyService(
        auth: auth,
        local: JourneyStore(database),
        routes: routes,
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
}
