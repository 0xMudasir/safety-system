import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/geo/geo_point.dart';
import 'package:safetysystem/core/geo/polyline.dart';

import '../../support/polyline_encoding.dart';

/// Google's example of the encoded polyline format: at Mapbox's 6 decimal
/// places, its points are a tenth of Google's.
const _example = r'_p~iF~ps|U_ulLnnqC_mqNvxq`@';

void main() {
  group('polyline6 routes (SRS 4.4 Journey.plannedRoute)', () {
    test('FR-13 reads every point of the route, in order', () {
      expect(decodePolyline6(_example), const [
        GeoPoint(3.85, -12.02),
        GeoPoint(4.07, -12.095),
        GeoPoint(4.3252, -12.6453),
      ]);
    });

    test('an empty route has no points', () {
      expect(decodePolyline6(''), isEmpty);
    });

    test('a route cut short in the middle of a value is refused', () {
      expect(() => decodePolyline6('_p~iF~ps|'), throwsFormatException);
    });

    test('a point without its longitude is refused', () {
      expect(() => decodePolyline6('_p~iF'), throwsFormatException);
      // A last latitude of one character, after a whole point.
      expect(() => decodePolyline6('???'), throwsFormatException);
    });

    test('a route with a character outside the format is refused', () {
      expect(() => decodePolyline6('_p~iF ps|U'), throwsFormatException);
      // Just below "?" and just above "~", where the route could end.
      expect(() => decodePolyline6('?>'), throwsFormatException);
      expect(() => decodePolyline6('?\u007f'), throwsFormatException);
    });

    test('the lowest and highest characters of the format are read', () {
      // "?" carries 0 and "~" carries 31 with the "more" bit.
      expect(decodePolyline6('??'), const [GeoPoint(0, 0)]);
      expect(decodePolyline6('~??'), const [GeoPoint(-0.000016, 0)]);
    });

    test('a route encoded as Mapbox does is read back the same, also going '
        'south and west', () {
      const path = [
        GeoPoint(33.6844, 73.0479),
        GeoPoint(33.7138, 73.0247),
        GeoPoint(-33.868820, -151.209295),
      ];

      expect(decodePolyline6(encodePolyline6(path)), path);
    });
  });

  group('places', () {
    test('two places with the same latitude and longitude are equal', () {
      expect(
        const GeoPoint(33.6844, 73.0479),
        const GeoPoint(33.6844, 73.0479),
      );
      expect(
        const GeoPoint(33.6844, 73.0479).hashCode,
        const GeoPoint(33.6844, 73.0479).hashCode,
      );
      expect(
        const GeoPoint(33.6844, 73.0479),
        isNot(const GeoPoint(33.6844, 73.0247)),
      );
      expect(
        const GeoPoint(33.6844, 73.0479),
        isNot(const GeoPoint(33.7138, 73.0479)),
      );
    });
  });
}
