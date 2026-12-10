import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/geo/geo_point.dart';
import 'package:safetysystem/core/geo/route_line.dart';
import 'package:safetysystem/features/journey/domain/journey_monitor.dart';
import 'package:safetysystem/features/journey/domain/journey_progress.dart';
import 'package:safetysystem/features/journey/domain/monitored_journey.dart';

import '../../../support/fake_clock.dart';
import '../../../support/fake_route_source.dart';
import '../../../support/journey_traces.dart';

final _start = DateTime.utc(2026, 12, 9, 17, 30);
const _plannedTime = Duration(minutes: 24, seconds: 57);

/// The route's start, its bend and its end.
final _routeStart = testRoutePath.first;
final _bend = testRoutePath[1];
final _destination = testRoutePath.last;

/// 78 m before the destination, on the route.
const _nearDestination = GeoPoint(33.713375, 73.025367);

/// 250 m east of the first stretch.
const _offRoute = GeoPoint(33.69035, 73.0506);

/// Within a second of [time].
Matcher _about(DateTime time) => predicate<DateTime?>(
  (value) =>
      value != null && value.difference(time).inMilliseconds.abs() < 1000,
  'within a second of $time',
);

void main() {
  late FakeClock clock;

  setUp(() => clock = FakeClock(_start));

  JourneyMonitor monitorOf({
    List<GeoPoint> path = testRoutePath,
    Duration plannedTime = _plannedTime,
    double deviationThresholdMeters = 100,
    Duration delayThreshold = const Duration(minutes: 10),
    GeoPoint? lastPlace,
    List<GeoPoint> recentPlaces = const [],
    bool deviationAsked = false,
    bool delayAsked = false,
  }) => JourneyMonitor(
    MonitoredJourney(
      id: 'journey-1',
      path: path,
      startedAt: _start,
      expectedArrivalAt: _start.add(plannedTime),
      deviationThresholdMeters: deviationThresholdMeters,
      delayThreshold: delayThreshold,
      lastPlace: lastPlace,
      recentPlaces: recentPlaces,
      deviationAsked: deviationAsked,
      delayAsked: delayAsked,
    ),
    clock: clock,
  );

  List<RiskEventReason?> evaluateAll(
    JourneyMonitor monitor,
    List<GeoPoint?> places,
  ) => [for (final place in places) monitor.evaluate(place)];

  group('Route deviation (FR-16, BR-3, A5.2, A5.5)', () {
    test('A5.5 a deviation is confirmed after 3 readings in a row', () {
      expect(AppConstants.deviationConfirmationReadings, 3);
    });

    test('FR-16 BR-3 a recorded trace leaving the route is a deviation at '
        'its third reading beyond the threshold, and only then', () {
      final monitor = monitorOf();

      expect(evaluateAll(monitor, offRouteTrace), [
        ...List.filled(7, null),
        RiskEventReason.routeDeviation,
        null,
      ]);
    });

    test('FR-16 a recorded trace on the route is never one', () {
      final monitor = monitorOf();

      expect(evaluateAll(monitor, onRouteTrace), everyElement(isNull));
      expect(monitor.progress.onRoute, isTrue);
    });

    test('BR-3 a single reading beyond the threshold, as when GPS jumps, '
        'never counts', () {
      expect(evaluateAll(monitorOf(), gpsJumpTrace), everyElement(isNull));
    });

    test('BR-3 two readings beyond it, then one back, start the count '
        'again', () {
      final monitor = monitorOf();

      expect(
        evaluateAll(monitor, [
          _offRoute,
          _offRoute,
          _routeStart,
          _offRoute,
          _offRoute,
        ]),
        everyElement(isNull),
      );
      expect(monitor.evaluate(_offRoute), RiskEventReason.routeDeviation);
    });

    test('A5.2 the threshold is the user\'s', () {
      final monitor = monitorOf(deviationThresholdMeters: 300);

      expect(evaluateAll(monitor, offRouteTrace), everyElement(isNull));
    });

    test('A5.2 a place exactly at the threshold is on the route', () {
      final distance = RouteLine(testRoutePath)
          .locate(_offRoute)
          .distanceFromRouteMeters;
      final monitor = monitorOf(deviationThresholdMeters: distance);

      expect(
        evaluateAll(monitor, List.filled(4, _offRoute)),
        everyElement(isNull),
      );
    });

    test('UC-06 E1 a reading without a place counts neither way', () {
      final monitor = monitorOf();

      expect(evaluateAll(monitor, [_offRoute, _offRoute, null, _offRoute]), [
        null,
        null,
        null,
        RiskEventReason.routeDeviation,
      ]);
    });

    test('FR-19 staying off the route starts no second safety check; '
        'leaving it again after coming back does', () {
      final monitor = monitorOf();
      evaluateAll(monitor, List.filled(3, _offRoute));

      expect(
        evaluateAll(monitor, [_offRoute, _offRoute, _routeStart]),
        everyElement(isNull),
      );
      expect(evaluateAll(monitor, List.filled(3, _offRoute)), [
        null,
        null,
        RiskEventReason.routeDeviation,
      ]);
    });

    test('FR-16 the user is shown off the route once a deviation is '
        'identified, and on it again when back', () {
      final monitor = monitorOf();
      expect(monitor.progress.onRoute, isNull);

      monitor.evaluate(_offRoute);
      monitor.evaluate(_offRoute);
      expect(monitor.progress.onRoute, isTrue);

      monitor.evaluate(_offRoute);
      expect(monitor.progress.onRoute, isFalse);

      monitor.evaluate(_routeStart);
      expect(monitor.progress.onRoute, isTrue);
    });
  });

  group('The user\'s place (FR-14, SCR-11)', () {
    test('FR-14 before any place is kept, none shows', () {
      expect(monitorOf().progress.place, isNull);
    });

    test('FR-14 FR-15 each place kept shows where the user is', () {
      final monitor = monitorOf()..evaluate(_bend);

      expect(monitor.progress.place, _bend);

      monitor.evaluate(_offRoute);

      expect(monitor.progress.place, _offRoute);
    });

    test('UC-06 E1 a reading without a place leaves the last one '
        'shown', () {
      final monitor = monitorOf()
        ..evaluate(_bend)
        ..evaluate(null);

      expect(monitor.progress.place, _bend);
    });

    test('FR-20 after a restart, the last place kept shows at once', () {
      expect(monitorOf(lastPlace: _bend).progress.place, _bend);
    });
  });

  group('Arrival time (FR-17)', () {
    test('FR-17 before the first place, the whole route is left and the '
        'user is expected when planned', () {
      final progress = monitorOf().progress;

      expect(progress.onRoute, isNull);
      expect(progress.distanceLeftMeters, closeTo(4327.9, 1));
      expect(progress.expectedArrival, _start.add(_plannedTime));
    });

    test('FR-17 the arrival time is the rest of the route at the pace '
        'planned, from now', () {
      final monitor = monitorOf();
      clock.advance(const Duration(minutes: 10));

      monitor.evaluate(_bend);

      // 2,704 m of 4,328 m left: 935 s of the 1,497 s planned.
      expect(monitor.progress.distanceLeftMeters, closeTo(2704.4, 1));
      expect(
        monitor.progress.expectedArrival,
        _about(DateTime.utc(2026, 12, 9, 17, 55, 35)),
      );
    });

    test('FR-17 at the destination, the user is expected now', () {
      final monitor = monitorOf();
      clock.advance(const Duration(minutes: 20));

      monitor.evaluate(_destination);

      expect(monitor.progress.distanceLeftMeters, closeTo(0, 1));
      expect(monitor.progress.expectedArrival, _about(clock.now()));
    });

    test('UC-06 E1 without a new place, the arrival time moves on from the '
        'last place, as the clock does', () {
      final monitor = monitorOf();
      monitor.evaluate(_bend);
      final before = monitor.progress.expectedArrival!;

      clock.advance(const Duration(minutes: 3));
      monitor.evaluate(null);

      expect(
        monitor.progress.expectedArrival,
        before.add(const Duration(minutes: 3)),
      );
    });

    test('FR-20 after a restart, the last place kept on the trail is where '
        'the user is', () {
      final monitor = monitorOf(lastPlace: _bend);

      expect(monitor.progress.onRoute, isTrue);
      expect(monitor.progress.distanceLeftMeters, closeTo(2704.4, 1));
    });

    test('FR-17 the arrival time is in UTC', () {
      clock = FakeClock(DateTime(2026, 12, 9, 22, 30));

      expect(monitorOf().progress.expectedArrival!.isUtc, isTrue);
    });
  });

  group('Significant delay (FR-18, BR-4, A5.3)', () {
    test('FR-18 BR-4 stuck near the start, the user is late beyond the '
        'threshold after 10 minutes', () {
      final monitor = monitorOf();
      clock.advance(const Duration(minutes: 9));
      expect(monitor.evaluate(_routeStart), isNull);

      clock.advance(const Duration(minutes: 2));

      expect(monitor.evaluate(_routeStart), RiskEventReason.journeyDelay);
    });

    test('BR-4 a delay of exactly the threshold isn\'t beyond it', () {
      final monitor = monitorOf();
      clock.advance(const Duration(minutes: 10));

      expect(monitor.evaluate(_routeStart), isNull);
    });

    test('A5.3 the threshold is the user\'s', () {
      final monitor = monitorOf(delayThreshold: const Duration(minutes: 30));
      clock.advance(const Duration(minutes: 25));

      expect(monitor.evaluate(_routeStart), isNull);
    });

    test('FR-19 a delay starts one safety check per journey', () {
      final monitor = monitorOf();
      clock.advance(const Duration(minutes: 11));
      monitor.evaluate(_routeStart);

      clock.advance(const Duration(minutes: 30));

      expect(evaluateAll(monitor, [_routeStart, null]), [null, null]);
    });

    test('UC-06 E1 a delay is found without a location', () {
      final monitor = monitorOf();
      clock.advance(const Duration(minutes: 11));

      expect(monitor.evaluate(null), RiskEventReason.journeyDelay);
    });

    test('FR-18 at the destination, a late user isn\'t delayed', () {
      final monitor = monitorOf();
      clock.advance(const Duration(hours: 1));

      expect(monitor.evaluate(_destination), isNull);
      expect(monitor.evaluate(_nearDestination), isNull);
    });

    test('FR-19 a deviation comes before a delay; the delay follows at the '
        'next reading', () {
      final monitor = monitorOf();
      clock.advance(const Duration(minutes: 1));
      evaluateAll(monitor, [_offRoute, _offRoute]);
      clock.advance(const Duration(minutes: 40));

      expect(evaluateAll(monitor, [_offRoute, null]), [
        RiskEventReason.routeDeviation,
        RiskEventReason.journeyDelay,
      ]);
    });
  });

  group('After a restart (FR-20, UC-06 E3)', () {
    test('FR-19 a deviation already asked, with the user off the route '
        'since, isn\'t asked again', () {
      final monitor = monitorOf(
        lastPlace: _offRoute,
        recentPlaces: [_offRoute],
        deviationAsked: true,
      );

      expect(monitor.progress.onRoute, isFalse);
      expect(
        evaluateAll(monitor, List.filled(4, _offRoute)),
        everyElement(isNull),
      );
    });

    test('FR-19 a deviation already asked, with no place kept since, '
        'isn\'t asked again', () {
      final monitor = monitorOf(lastPlace: _offRoute, deviationAsked: true);

      expect(monitor.progress.onRoute, isFalse);
      expect(monitor.evaluate(_offRoute), isNull);
    });

    test('FR-16 after a deviation asked, a place back on the route since '
        'lets the next one be asked', () {
      final monitor = monitorOf(
        lastPlace: _offRoute,
        recentPlaces: [_routeStart, _offRoute],
        deviationAsked: true,
      );

      expect(monitor.progress.onRoute, isTrue);
      expect(evaluateAll(monitor, [_offRoute, _offRoute]), [
        null,
        RiskEventReason.routeDeviation,
      ]);
    });

    test('BR-3 readings off the route before the restart count towards a '
        'deviation', () {
      final monitor = monitorOf(
        lastPlace: _offRoute,
        recentPlaces: [_routeStart, _offRoute, _offRoute],
      );

      expect(monitor.evaluate(_offRoute), RiskEventReason.routeDeviation);
    });

    test('BR-3 three readings off the route not asked yet are asked at the '
        'next one off it', () {
      final monitor = monitorOf(
        lastPlace: _offRoute,
        recentPlaces: List.filled(3, _offRoute),
      );

      expect(monitor.progress.onRoute, isFalse);
      expect(monitor.evaluate(_offRoute), RiskEventReason.routeDeviation);
    });

    test('FR-19 a delay already asked isn\'t asked again', () {
      final monitor = monitorOf(delayAsked: true);
      clock.advance(const Duration(minutes: 30));

      expect(monitor.evaluate(_routeStart), isNull);
    });
  });

  group('A route that can\'t be measured (UC-06 E2)', () {
    test('UC-06 E2 a route without length finds no anomaly, and nothing is '
        'worked out: only the user\'s place shows', () {
      final monitor = monitorOf(path: [_routeStart]);
      clock.advance(const Duration(hours: 1));

      expect(
        evaluateAll(monitor, List.filled(4, _offRoute)),
        everyElement(isNull),
      );
      expect(
        monitor.progress,
        const JourneyProgress(
          place: _offRoute,
          onRoute: null,
          distanceLeftMeters: null,
          expectedArrival: null,
        ),
      );
    });

    test('UC-06 E2 after a restart on a route without points, nothing is '
        'measured: only the user\'s place shows', () {
      final monitor = monitorOf(
        path: const [],
        lastPlace: _offRoute,
        recentPlaces: [_offRoute, _offRoute],
        deviationAsked: true,
      );

      expect(
        monitor.progress,
        const JourneyProgress(
          place: _offRoute,
          onRoute: null,
          distanceLeftMeters: null,
          expectedArrival: null,
        ),
      );
      expect(monitor.evaluate(_offRoute), isNull);
    });

    test('UC-06 E2 without a planned travel time, there is no arrival time '
        'and no delay, and a deviation is still found', () {
      final monitor = monitorOf(plannedTime: Duration.zero);
      clock.advance(const Duration(hours: 1));

      expect(evaluateAll(monitor, List.filled(3, _offRoute)), [
        null,
        null,
        RiskEventReason.routeDeviation,
      ]);
      expect(monitor.evaluate(_routeStart), isNull);
      expect(monitor.progress.expectedArrival, isNull);
    });
  });

  test('two progress reports are equal only with the same values', () {
    final progress = JourneyProgress(
      onRoute: true,
      distanceLeftMeters: 2704,
      expectedArrival: DateTime.utc(2026, 12, 9, 17, 55),
    );

    expect(
      progress,
      JourneyProgress(
        onRoute: true,
        distanceLeftMeters: 2704,
        expectedArrival: DateTime.utc(2026, 12, 9, 17, 55),
      ),
    );
    expect(
      progress.hashCode,
      JourneyProgress(
        onRoute: true,
        distanceLeftMeters: 2704,
        expectedArrival: DateTime.utc(2026, 12, 9, 17, 55),
      ).hashCode,
    );
    for (final other in [
      JourneyProgress(
        onRoute: false,
        distanceLeftMeters: 2704,
        expectedArrival: DateTime.utc(2026, 12, 9, 17, 55),
      ),
      JourneyProgress(
        onRoute: true,
        distanceLeftMeters: 2705,
        expectedArrival: DateTime.utc(2026, 12, 9, 17, 55),
      ),
      JourneyProgress(
        onRoute: true,
        distanceLeftMeters: 2704,
        expectedArrival: DateTime.utc(2026, 12, 9, 17, 56),
      ),
    ]) {
      expect(progress, isNot(other));
    }
  });
}
