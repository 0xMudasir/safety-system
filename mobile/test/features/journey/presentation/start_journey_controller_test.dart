import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/geo/geo_point.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/app_texts.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/core/platform/map_view.dart';
import 'package:safetysystem/features/journey/data/journey_store.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/domain/destination_search.dart';
import 'package:safetysystem/features/journey/domain/journey_service.dart';
import 'package:safetysystem/features/journey/domain/place_search.dart';
import 'package:safetysystem/features/journey/domain/planned_route.dart';
import 'package:safetysystem/features/journey/domain/route_source.dart';
import 'package:safetysystem/features/journey/journey_providers.dart';
import 'package:safetysystem/features/journey/presentation/start_journey_controller.dart';

import '../../../support/counting_ids.dart';
import '../../../support/database_rows.dart';
import '../../../support/fake_auth_service.dart';
import '../../../support/fake_clock.dart';
import '../../../support/fake_location_source.dart';
import '../../../support/fake_place_search.dart';
import '../../../support/fake_route_source.dart';
import '../../../support/fake_timers.dart';
import '../../../support/recording_journey_sync.dart';
import '../../../support/recording_logger.dart';

const _airUniversity = Destination(
  name: 'Air University',
  address: 'Islamabad Capital Territory, Pakistan',
  latitude: 33.7138,
  longitude: 73.0247,
);

const _park = Destination(
  name: 'F-9 Park',
  address: 'Islamabad',
  latitude: 33.7,
  longitude: 73.02,
);

/// The route Mapbox gives at the start, a little shorter than the one shown.
final _routeAtStart = PlannedRoute(
  encoded: '??_ibE_ibE',
  distanceMeters: 12100,
  travelTime: const Duration(minutes: 23),
);

const _email = 'ayesha.khan@example.com';

LocationFix _fixAt(double latitude) => LocationFix(
  latitude: latitude,
  longitude: 73.0479,
  accuracyMeters: 20,
  recordedAt: DateTime.utc(2026, 12, 9, 10),
);

void main() {
  late FakePlaceSearch places;
  late FakeLocationSource location;
  late FakeTimers timers;
  late FakeRouteSource routes;
  late AppDatabase database;
  late FakeAuthService auth;
  late ProviderContainer container;
  late ProviderSubscription<StartJourneyState> subscription;

  StartJourneyController controller() =>
      container.read(startJourneyProvider.notifier);
  StartJourneyState state() => subscription.read();

  Future<void> pauseTyping() async {
    final timer = timers.active!;
    expect(timer.wait, AppConstants.destinationSearchPause);
    timer.fire();
    await pumpEventQueue();
  }

  setUp(() async {
    places = FakePlaceSearch()..places = const [_airUniversity];
    location = FakeLocationSource()
      ..lastKnownFix = _fixAt(33.6)
      ..fix = _fixAt(33.6844);
    timers = FakeTimers();
    routes = FakeRouteSource();
    database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    auth = FakeAuthService()
      ..addAccount(email: _email, password: 'safe-journey-26')
      ..restoreSignIn(_email);
    container = ProviderContainer(
      overrides: [
        journeyServiceProvider.overrideWithValue(
          JourneyService(
            auth: auth,
            local: JourneyStore(database),
            routes: routes,
            location: location,
            sync: RecordingJourneySync(),
            ids: CountingIds('journey'),
            clock: FakeClock(testTime),
            logger: RecordingLogger(),
          ),
        ),
        locationSourceProvider.overrideWithValue(location),
        timerStarterProvider.overrideWithValue(timers.start),
        appLanguageProvider.overrideWithValue(AppLanguage.urdu),
        destinationSearchProvider.overrideWithValue(
          DestinationSearch(
            places: places,
            location: location,
            logger: RecordingLogger(),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    subscription = container.listen(startJourneyProvider, (_, _) {});
    await pumpEventQueue();
  });

  group('SCR-10 Start journey (FR-13, UC-05)', () {
    test('FR-13 the map shows the phone\'s location now, after its last '
        'known one, without waiting more than 10 s', () async {
      expect(
        state().scene,
        const MapScene([
          MapMarker(MapMarkerKind.you, latitude: 33.6844, longitude: 73.0479),
        ]),
      );
      expect(location.timeLimits, [AppConstants.mapLocationTimeLimit]);
      expect(AppConstants.mapLocationTimeLimit, const Duration(seconds: 10));
    });

    test('the map keeps the last known location when the phone finds none '
        'now', () async {
      location.fix = null;
      container.invalidate(startJourneyProvider);
      await pumpEventQueue();

      expect(state().you, _fixAt(33.6));
    });

    test('FR-13 searches once the user stops typing, in the app language, '
        'and shows the places found', () async {
      controller().type('Air');
      controller().type('Air University');

      expect(state().status, DestinationSearchStatus.searching);
      expect(places.searches, isEmpty);

      await pauseTyping();

      expect(places.searches.map((search) => (search.$1, search.$2)), [
        ('Air University', AppLanguage.urdu),
      ]);
      expect(state().status, DestinationSearchStatus.found);
      expect(state().places, [_airUniversity]);
      expect(
        AppConstants.destinationSearchPause,
        const Duration(milliseconds: 400),
      );
    });

    test('the keyboard\'s search key searches at once', () async {
      controller().submit('Air University');
      await pumpEventQueue();

      expect(timers.active, isNull);
      expect(places.searches, hasLength(1));
      expect(state().status, DestinationSearchStatus.found);
    });

    test('text shorter than 3 letters is not searched', () async {
      controller().type('Air');
      controller().type('Ai');

      expect(timers.active, isNull);
      expect(state().status, DestinationSearchStatus.idle);

      controller().submit('  A  ');
      await pumpEventQueue();

      expect(places.searches, isEmpty);
      expect(state().status, DestinationSearchStatus.idle);
    });

    test('3 letters are searched', () async {
      controller().type('Air');

      expect(timers.active, isNotNull);
      expect(state().status, DestinationSearchStatus.searching);
      expect(AppConstants.destinationSearchMinLength, 3);
    });

    test(
      'a search waiting for the pause stops when the screen closes',
      () async {
        controller().type('Air University');
        subscription.close();
        await pumpEventQueue();

        expect(timers.active, isNull);
      },
    );

    test('a location found after the screen closed is dropped', () async {
      final answer = Completer<void>();
      location.holdAnswer = answer;
      container.invalidate(startJourneyProvider);
      state();
      subscription.close();
      await pumpEventQueue();

      answer.complete();
      await pumpEventQueue();

      expect(location.timeLimits, hasLength(2));
    });

    test('the location found later keeps the places found', () async {
      final answer = Completer<void>();
      location.holdAnswer = answer;
      container.invalidate(startJourneyProvider);
      state();
      controller().submit('Air University');
      await pumpEventQueue();

      answer.complete();
      await pumpEventQueue();

      expect(state().you, _fixAt(33.6844));
      expect(state().status, DestinationSearchStatus.found);
      expect(state().places, [_airUniversity]);
    });

    test('the location found later keeps the chosen destination', () async {
      final answer = Completer<void>();
      location.holdAnswer = answer;
      container.invalidate(startJourneyProvider);
      state();
      controller().choose(_airUniversity);

      answer.complete();
      await pumpEventQueue();

      expect(state().you, _fixAt(33.6844));
      expect(state().destination, _airUniversity);
    });

    test('the answer to an older search is dropped', () async {
      final older = Completer<void>();
      places.holdAnswer = older;
      controller().submit('Air University');
      await pumpEventQueue();
      places
        ..holdAnswer = null
        ..places = const [_park];
      controller().submit('F-9 Park');
      await pumpEventQueue();
      older.complete();
      await pumpEventQueue();

      expect(state().places, [_park]);

      final cleared = Completer<void>();
      places.holdAnswer = cleared;
      controller().submit('Air University');
      await pumpEventQueue();
      controller().clear();
      cleared.complete();
      await pumpEventQueue();

      expect(state().status, DestinationSearchStatus.idle);
      expect(state().places, isEmpty);
    });

    for (final (failure, status) in [
      (null, DestinationSearchStatus.nothingFound),
      (
        PlaceSearchUnreachable(Exception('offline')),
        DestinationSearchStatus.unreachable,
      ),
      (const PlaceSearchUnavailable(401), DestinationSearchStatus.unavailable),
    ]) {
      test('FR-13 says what went wrong when the search gives no place: '
          '${status.name}', () async {
        places
          ..places = const []
          ..failure = failure;

        controller().submit('Nowhere at all');
        await pumpEventQueue();

        expect(state().status, status);
        expect(state().places, isEmpty);
        expect(state().destination, isNull);
      });
    }

    test('FR-13 a chosen place becomes the destination on the map, with the '
        'user', () async {
      controller().submit('Air University');
      await pumpEventQueue();

      controller().choose(_airUniversity);

      expect(state().destination, _airUniversity);
      expect(state().status, DestinationSearchStatus.idle);
      expect(state().places, isEmpty);
      expect(
        state().scene,
        const MapScene([
          MapMarker(MapMarkerKind.you, latitude: 33.6844, longitude: 73.0479),
          MapMarker(
            MapMarkerKind.destination,
            latitude: 33.7138,
            longitude: 73.0247,
          ),
        ]),
      );
    });

    test(
      'FR-13 typing again or clearing the field drops the destination',
      () async {
        controller().choose(_airUniversity);
        controller().type('F-9 Park');

        expect(state().destination, isNull);

        controller()
          ..choose(_airUniversity)
          ..clear();

        expect(state().destination, isNull);
        expect(state().you, isNotNull);
      },
    );

    test('choosing a place while a search waits stops the search', () async {
      controller().type('Air University');
      controller().choose(_airUniversity);

      expect(timers.active, isNull);
      expect(state().destination, _airUniversity);
    });
  });

  group('Route at journey start (FR-13, FR-17, ADR-9)', () {
    Future<List<JourneyRow>> journeys() =>
        database.select(database.journeys).get();

    Future<void> chooseWithRoute() async {
      controller().choose(_airUniversity);
      await pumpEventQueue();
      expect(state().routeStatus, RouteStatus.found);
    }

    test('FR-13 FR-17 a chosen destination shows the driving route from the '
        'user, on the map', () async {
      controller().choose(_airUniversity);

      expect(state().routeStatus, RouteStatus.finding);
      expect(state().canStart, isFalse);

      await pumpEventQueue();

      expect(routes.requests, [
        (const GeoPoint(33.6844, 73.0479), const GeoPoint(33.7138, 73.0247)),
      ]);
      expect(state().routeStatus, RouteStatus.found);
      expect(state().route, testRoute);
      expect(state().canStart, isTrue);
      expect(
        state().scene,
        MapScene(const [
          MapMarker(MapMarkerKind.you, latitude: 33.6844, longitude: 73.0479),
          MapMarker(
            MapMarkerKind.destination,
            latitude: 33.7138,
            longitude: 73.0247,
          ),
        ], route: testRoute.path),
      );
    });

    for (final (failure, status) in [
      (const RouteUnreachable('offline'), RouteStatus.unreachable),
      (const RouteUnavailable(401), RouteStatus.unavailable),
      (const RouteNotFound(), RouteStatus.notFound),
    ]) {
      test('FR-13 USE-6 says why there is no route: ${status.name}, and '
          'Start monitoring tries again', () async {
        routes.failure = failure;

        controller().choose(_airUniversity);
        await pumpEventQueue();

        expect(state().routeStatus, status);
        expect(state().route, isNull);
        expect(state().destination, _airUniversity);
        expect(state().scene.route, isEmpty);
        expect(state().canStart, isTrue);
      });
    }

    test('FR-13 the route starts where the user is found now when the phone '
        'knew no location', () async {
      location
        ..lastKnownFix = null
        ..fix = null;
      container.invalidate(startJourneyProvider);
      state();
      await pumpEventQueue();
      location.fix = _fixAt(33.65);

      controller().choose(_airUniversity);
      await pumpEventQueue();

      expect(location.timeLimits.last, AppConstants.mapLocationTimeLimit);
      expect(state().you, _fixAt(33.65));
      expect(routes.requests.single.$1, const GeoPoint(33.65, 73.0479));
      expect(state().routeStatus, RouteStatus.found);
    });

    test('USE-6 without the user\'s location, no route is asked for and the '
        'user is told', () async {
      location
        ..lastKnownFix = null
        ..fix = null;
      container.invalidate(startJourneyProvider);
      state();
      await pumpEventQueue();

      controller().choose(_airUniversity);
      await pumpEventQueue();

      expect(routes.requests, isEmpty);
      expect(state().routeStatus, RouteStatus.noLocation);
      expect(state().canStart, isTrue);
      expect(await controller().startMonitoring(), isFalse);
      expect(state().routeStatus, RouteStatus.noLocation);
      expect(await journeys(), isEmpty);
    });

    test('the location found later keeps the route and its start', () async {
      final answer = Completer<void>();
      location.holdAnswer = answer;
      container.invalidate(startJourneyProvider);
      state();
      await pumpEventQueue();
      await chooseWithRoute();
      final routeAnswer = Completer<void>();
      routes.holdAnswer = routeAnswer;
      final started = controller().startMonitoring();
      await pumpEventQueue();

      answer.complete();
      await pumpEventQueue();

      expect(state().you, _fixAt(33.6844));
      expect(state().route, testRoute);
      expect(state().routeStatus, RouteStatus.found);
      expect(state().starting, isTrue);
      routeAnswer.complete();
      expect(await started, isTrue);
    });

    test(
      'a location found after the screen closed asks for no route',
      () async {
        location.lastKnownFix = null;
        final answer = Completer<void>();
        location.holdAnswer = answer;
        container.invalidate(startJourneyProvider);
        state();
        await pumpEventQueue();
        controller().choose(_airUniversity);
        await pumpEventQueue();
        subscription.close();
        await pumpEventQueue();

        answer.complete();
        await pumpEventQueue();

        expect(routes.requests, isEmpty);
      },
    );

    test('FR-13 typing again or clearing the field drops the route', () async {
      await chooseWithRoute();
      controller().type('F-9 Park');

      expect(state().route, isNull);
      expect(state().routeStatus, RouteStatus.none);

      await chooseWithRoute();
      controller().clear();

      expect(state().route, isNull);
      expect(state().routeStatus, RouteStatus.none);
      expect(state().canStart, isFalse);
    });

    test('the route to an earlier destination is dropped', () async {
      final older = Completer<void>();
      routes.holdAnswer = older;
      controller().choose(_park);
      await pumpEventQueue();
      routes
        ..holdAnswer = null
        ..route = _routeAtStart;
      controller().choose(_airUniversity);
      await pumpEventQueue();
      older.complete();
      await pumpEventQueue();

      expect(state().destination, _airUniversity);
      expect(state().route, _routeAtStart);

      final cleared = Completer<void>();
      routes.holdAnswer = cleared;
      controller().choose(_park);
      await pumpEventQueue();
      controller().clear();
      cleared.complete();
      await pumpEventQueue();

      expect(state().route, isNull);
      expect(state().routeStatus, RouteStatus.none);
    });

    test('a route found after the screen closed is dropped', () async {
      final answer = Completer<void>();
      routes.holdAnswer = answer;
      controller().choose(_airUniversity);
      await pumpEventQueue();
      subscription.close();
      await pumpEventQueue();

      answer.complete();
      await pumpEventQueue();

      expect(routes.requests, hasLength(1));
    });

    test('FR-13 ADR-9 Start monitoring takes the route again and starts the '
        'journey with it, kept on the phone', () async {
      await chooseWithRoute();
      routes.route = _routeAtStart;

      expect(await controller().startMonitoring(), isTrue);

      expect(routes.requests, hasLength(2));
      final journey = (await journeys()).single;
      expect(journey.userId, auth.currentUser!.id);
      expect(journey.destinationName, 'Air University');
      expect(journey.plannedRoute, _routeAtStart.encoded);
      expect(journey.expectedArrivalAt, testTime.add(_routeAtStart.travelTime));
    });

    test('FR-13 USE-6 without internet at the start, the journey doesn\'t '
        'start and the user is told to connect', () async {
      await chooseWithRoute();
      routes.failure = const RouteUnreachable('offline');

      expect(await controller().startMonitoring(), isFalse);

      expect(await journeys(), isEmpty);
      expect(state().routeStatus, RouteStatus.unreachable);
      expect(state().route, isNull);
      expect(state().starting, isFalse);
      expect(state().destination, _airUniversity);
      expect(state().canStart, isTrue);
    });

    test('FR-13 Start monitoring after a route failed tries again', () async {
      routes.failure = const RouteUnreachable('offline');
      controller().choose(_airUniversity);
      await pumpEventQueue();
      routes.failure = null;

      expect(await controller().startMonitoring(), isTrue);

      expect(await journeys(), hasLength(1));
    });

    test('Start monitoring does nothing without a destination or while the '
        'route is found', () async {
      expect(state().canStart, isFalse);
      expect(await controller().startMonitoring(), isFalse);

      routes.holdAnswer = Completer<void>();
      controller().choose(_airUniversity);
      await pumpEventQueue();

      expect(state().canStart, isFalse);
      expect(await controller().startMonitoring(), isFalse);
      expect(routes.requests, hasLength(1));
      expect(await journeys(), isEmpty);
    });

    test('FR-13 pressing Start monitoring again while the journey starts '
        'starts no other', () async {
      await chooseWithRoute();
      final answer = Completer<void>();
      routes.holdAnswer = answer;

      final first = controller().startMonitoring();
      await pumpEventQueue();

      expect(state().starting, isTrue);
      expect(state().route, testRoute);
      expect(state().canStart, isFalse);
      expect(await controller().startMonitoring(), isFalse);

      answer.complete();

      expect(await first, isTrue);
      expect(routes.requests, hasLength(2));
      expect(await journeys(), hasLength(1));
    });

    test('typing again while the journey starts stops it', () async {
      await chooseWithRoute();
      final answer = Completer<void>();
      routes.holdAnswer = answer;

      final started = controller().startMonitoring();
      await pumpEventQueue();
      controller().type('F-9 Park');
      answer.complete();

      expect(await started, isFalse);
      expect(await journeys(), isEmpty);
      expect(state().routeStatus, RouteStatus.none);
    });

    test('a journey doesn\'t start once the screen closed', () async {
      await chooseWithRoute();
      final answer = Completer<void>();
      routes.holdAnswer = answer;

      final started = controller().startMonitoring();
      await pumpEventQueue();
      subscription.close();
      await pumpEventQueue();
      answer.complete();

      expect(await started, isFalse);
      expect(await journeys(), isEmpty);
    });

    test('FR-13 with a journey already going on, Start monitoring starts no '
        'other, and the user goes to it', () async {
      await database
          .into(database.journeys)
          .insert(aJourney().copyWith(userId: Value(auth.currentUser!.id)));
      await chooseWithRoute();

      expect(await controller().startMonitoring(), isTrue);

      expect(await journeys(), hasLength(1));
    });
  });
}
