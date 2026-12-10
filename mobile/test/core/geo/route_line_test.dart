import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/geo/geo_point.dart';
import 'package:safetysystem/core/geo/route_line.dart';

import '../../support/fake_route_source.dart';
import '../../support/journey_traces.dart';

/// Within a metre of the distance on the sphere (FR-16).
Matcher _aboutMeters(double meters) => closeTo(meters, 1);

void main() {
  final route = RouteLine(testRoutePath);

  group('Measuring a place against the route (FR-16, FR-17)', () {
    test('FR-17 the length of the route is the sum of its stretches', () {
      expect(route.lengthMeters, _aboutMeters(4327.9));
      expect(route.isUsable, isTrue);
    });

    test('FR-16 a place beside a stretch is measured square to it, with how '
        'far along the route that is', () {
      final position = route.locate(const GeoPoint(33.69, 73.0506));

      expect(position.distanceFromRouteMeters, _aboutMeters(249.8));
      expect(position.distanceAlongMeters, _aboutMeters(622.7));
    });

    test('FR-16 the same distance on the other side of the route', () {
      final position = route.locate(const GeoPoint(33.69, 73.047));

      expect(position.distanceFromRouteMeters, _aboutMeters(83.3));
      expect(position.distanceAlongMeters, _aboutMeters(622.7));
    });

    test('FR-16 a place beside the second stretch is measured along both '
        'stretches', () {
      final position = route.locate(const GeoPoint(33.706, 73.0365));

      expect(position.distanceFromRouteMeters, _aboutMeters(24.1));
      expect(position.distanceAlongMeters, _aboutMeters(2933.9));
    });

    test('FR-16 a place outside a bend is measured to the bend', () {
      final position = route.locate(const GeoPoint(33.7, 73.05));

      expect(position.distanceFromRouteMeters, _aboutMeters(223.8));
      expect(position.distanceAlongMeters, _aboutMeters(1623.4));
    });

    test('FR-16 a place before the start is measured to the start', () {
      final position = route.locate(const GeoPoint(33.68, 73.0479));

      expect(position.distanceFromRouteMeters, _aboutMeters(489.3));
      expect(position.distanceAlongMeters, 0);
    });

    test('FR-17 at the destination, the whole route is behind', () {
      final position = route.locate(testRoutePath.last);

      expect(position.distanceFromRouteMeters, _aboutMeters(0));
      expect(position.distanceAlongMeters, _aboutMeters(4327.9));
    });

    test('FR-16 a recorded GPS trace on the route stays within 5 m of it, '
        'moving along it', () {
      final positions = [for (final place in onRouteTrace) route.locate(place)];

      expect(
        positions.map((position) => position.distanceFromRouteMeters),
        everyElement(lessThan(5)),
      );
      expect(positions.first.distanceAlongMeters, _aboutMeters(1.3));
      expect(positions.last.distanceAlongMeters, _aboutMeters(1167.2));
    });

    test('FR-16 a recorded GPS trace leaving the route is measured as it '
        'goes', () {
      const sphere = [2.9, 3.5, 4.4, 2.4, 92.5, 249.8, 251.6, 247.9, 253.5];

      expect(
        [
          for (final place in offRouteTrace)
            route.locate(place).distanceFromRouteMeters,
        ],
        [for (final meters in sphere) _aboutMeters(meters)],
      );
    });

    test('a stretch of no length, as where a route repeats a point, is '
        'measured as that point', () {
      final repeated = RouteLine(const [
        GeoPoint(33.6844, 73.0479),
        GeoPoint(33.6844, 73.0479),
        GeoPoint(33.699, 73.0479),
      ]);

      final position = repeated.locate(const GeoPoint(33.69, 73.0506));

      expect(repeated.lengthMeters, _aboutMeters(1623.4));
      expect(position.distanceFromRouteMeters, _aboutMeters(249.8));
      expect(position.distanceAlongMeters, _aboutMeters(622.7));
    });
  });

  group('A route that can\'t be measured (UC-06 E2)', () {
    for (final (name, path) in const [
      ('no point', <GeoPoint>[]),
      ('one point', [GeoPoint(33.6844, 73.0479)]),
      (
        'the same point twice',
        [GeoPoint(33.6844, 73.0479), GeoPoint(33.6844, 73.0479)],
      ),
    ]) {
      test('UC-06 E2 a route of $name has no length', () {
        final line = RouteLine(path);

        expect(line.lengthMeters, 0);
        expect(line.isUsable, isFalse);
      });
    }
  });

  test('two positions are equal only with the same distances', () {
    const position = RoutePosition(
      distanceFromRouteMeters: 12,
      distanceAlongMeters: 300,
    );

    expect(
      position,
      const RoutePosition(
        distanceFromRouteMeters: 12,
        distanceAlongMeters: 300,
      ),
    );
    expect(
      position.hashCode,
      const RoutePosition(
        distanceFromRouteMeters: 12,
        distanceAlongMeters: 300,
      ).hashCode,
    );
    expect(
      position,
      isNot(
        const RoutePosition(
          distanceFromRouteMeters: 13,
          distanceAlongMeters: 300,
        ),
      ),
    );
    expect(
      position,
      isNot(
        const RoutePosition(
          distanceFromRouteMeters: 12,
          distanceAlongMeters: 301,
        ),
      ),
    );
    expect(position.toString(), 'RoutePosition(12 m off, 300 m along)');
  });
}
