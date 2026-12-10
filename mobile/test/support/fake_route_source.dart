import 'dart:async';

import 'package:safetysystem/core/geo/geo_point.dart';
import 'package:safetysystem/features/journey/domain/planned_route.dart';
import 'package:safetysystem/features/journey/domain/route_source.dart';

import 'polyline_encoding.dart';

/// A simplified path in Islamabad from the phone's test location
/// (`FakeLocationSource.fix`) toward Air University: 1,623 m north, then
/// 2,704 m north-west, 4,328 m in all.
const testRoutePath = [
  GeoPoint(33.6844, 73.0479),
  GeoPoint(33.699, 73.0479),
  GeoPoint(33.7138, 73.0247),
];

/// A route of 12.4 km and 25 minutes, as Mapbox gives them, along
/// [testRoutePath].
final testRoute = PlannedRoute(
  encoded: encodePolyline6(testRoutePath),
  distanceMeters: 12431.7,
  travelTime: const Duration(minutes: 24, seconds: 57),
);

/// A route source that answers with [route], or throws [failure], and keeps
/// what it was asked. While [holdAnswer] is set, an answer waits for it.
final class FakeRouteSource implements RouteSource {
  PlannedRoute route = testRoute;
  RouteFailure? failure;
  Completer<void>? holdAnswer;
  final requests = <(GeoPoint, GeoPoint)>[];

  @override
  Future<PlannedRoute> drivingRoute({
    required GeoPoint from,
    required GeoPoint to,
  }) async {
    requests.add((from, to));
    final answer = route;
    final failure = this.failure;
    await holdAnswer?.future;
    if (failure != null) {
      throw failure;
    }
    return answer;
  }
}
