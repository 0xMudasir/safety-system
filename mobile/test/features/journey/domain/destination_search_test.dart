import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/domain/destination_search.dart';
import 'package:safetysystem/features/journey/domain/place_search.dart';

import '../../../support/fake_location_source.dart';
import '../../../support/fake_place_search.dart';
import '../../../support/recording_logger.dart';

const _airUniversity = Destination(
  name: 'Air University',
  address: 'Islamabad Capital Territory, Pakistan',
  latitude: 33.7138,
  longitude: 73.0247,
);

final _lastKnown = LocationFix(
  latitude: 33.6844,
  longitude: 73.0479,
  accuracyMeters: 20,
  recordedAt: DateTime.utc(2026, 12, 9, 10),
);

void main() {
  late FakePlaceSearch places;
  late FakeLocationSource location;
  late RecordingLogger logger;
  late DestinationSearch search;

  setUp(() {
    places = FakePlaceSearch()..places = const [_airUniversity];
    location = FakeLocationSource()..lastKnownFix = _lastKnown;
    logger = RecordingLogger();
    search = DestinationSearch(
      places: places,
      location: location,
      logger: logger,
    );
  });

  group('The destination search (FR-13, DECISIONS B-3)', () {
    test('FR-13 finds the places matching the typed text, in the app '
        'language, near the last known location', () async {
      final found = await search.find(
        '  Air University ',
        language: AppLanguage.urdu,
      );

      expect(found, [_airUniversity]);
      expect(places.searches, [
        ('Air University', AppLanguage.urdu, _lastKnown),
      ]);
      expect(location.timeLimits, isEmpty, reason: 'it never waits for a fix');
    });

    test('searches anywhere when the phone knows no location', () async {
      location.lastKnownFix = null;

      await search.find('Air', language: AppLanguage.english);

      expect(places.searches, [('Air', AppLanguage.english, null)]);
    });

    for (final short in ['', 'Ai', '  Ai  ']) {
      test('does not search for "$short", shorter than 3 letters', () async {
        expect(
          await search.find(short, language: AppLanguage.english),
          isEmpty,
        );
        expect(places.searches, isEmpty);
      });
    }

    test('a refused search is logged and passed on', () async {
      places.failure = const PlaceSearchUnavailable(401);

      await expectLater(
        search.find('Air University', language: AppLanguage.english),
        throwsA(isA<PlaceSearchUnavailable>()),
      );
      expect(logger.entries, [
        (LogLevel.error, 'The destination search was refused'),
      ]);
    });

    test('FR-13 a search without internet is passed on, not logged, as the '
        'user is told to connect', () async {
      places.failure = PlaceSearchUnreachable(Exception('offline'));

      await expectLater(
        search.find('Air University', language: AppLanguage.english),
        throwsA(isA<PlaceSearchUnreachable>()),
      );
      expect(logger.entries, isEmpty);
    });
  });
}
