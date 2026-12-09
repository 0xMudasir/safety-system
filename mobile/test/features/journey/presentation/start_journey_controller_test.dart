import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/app_texts.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/core/platform/map_view.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/domain/destination_search.dart';
import 'package:safetysystem/features/journey/domain/place_search.dart';
import 'package:safetysystem/features/journey/journey_providers.dart';
import 'package:safetysystem/features/journey/presentation/start_journey_controller.dart';

import '../../../support/fake_location_source.dart';
import '../../../support/fake_place_search.dart';
import '../../../support/fake_timers.dart';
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
    container = ProviderContainer(
      overrides: [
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
}
