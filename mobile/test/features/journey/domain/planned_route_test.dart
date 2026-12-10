import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/geo/geo_point.dart';
import 'package:safetysystem/features/journey/domain/planned_route.dart';

import '../../../support/fake_route_source.dart';

PlannedRoute _route({
  String encoded = r'_p~iF~ps|U_ulLnnqC_mqNvxq`@',
  double distanceMeters = 12431.7,
  Duration travelTime = const Duration(minutes: 24, seconds: 57),
}) => PlannedRoute(
  encoded: encoded,
  distanceMeters: distanceMeters,
  travelTime: travelTime,
);

void main() {
  group('Planned routes (FR-13, FR-17, SRS 4.4 Journey.plannedRoute)', () {
    test('FR-13 the path is read from the route kept on the phone', () {
      expect(_route().path, const [
        GeoPoint(3.85, -12.02),
        GeoPoint(4.07, -12.095),
        GeoPoint(4.3252, -12.6453),
      ]);
      expect(testRoute.path, testRoutePath);
    });

    test('two routes are equal only with the same path, distance and '
        'travel time', () {
      expect(_route(), _route());
      expect(_route().hashCode, _route().hashCode);
      expect(_route(encoded: '??'), isNot(_route()));
      expect(_route(distanceMeters: 12000), isNot(_route()));
      expect(_route(travelTime: const Duration(minutes: 25)), isNot(_route()));
    });
  });
}
