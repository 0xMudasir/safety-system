import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/geo/geo_point.dart';
import 'package:safetysystem/features/journey/domain/journey_progress.dart';

final _arrival = DateTime.utc(2026, 12, 10, 17, 55);

JourneyProgress _progressAt(GeoPoint? place) => JourneyProgress(
  onRoute: false,
  distanceLeftMeters: 2705,
  expectedArrival: _arrival,
  place: place,
);

void main() {
  group('JourneyProgress (FR-14, FR-17, SCR-11)', () {
    test('SCR-11 the same figures at another place are another progress, so '
        'the map follows the user', () {
      const here = GeoPoint(33.69035, 73.0506);
      const there = GeoPoint(33.6915, 73.0512);

      expect(_progressAt(here), _progressAt(here));
      expect(_progressAt(here).hashCode, _progressAt(here).hashCode);
      expect(_progressAt(here), isNot(_progressAt(there)));
      expect(_progressAt(here), isNot(_progressAt(null)));
    });
  });
}
