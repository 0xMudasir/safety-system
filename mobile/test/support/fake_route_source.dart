import 'dart:async';

import 'package:safetysystem/core/geo/geo_point.dart';
import 'package:safetysystem/features/journey/domain/planned_route.dart';
import 'package:safetysystem/features/journey/domain/route_source.dart';

/// A 12.4 km route of 25 minutes, with Google's example path.
final testRoute = PlannedRoute(
  encoded: r'_p~iF~ps|U_ulLnnqC_mqNvxq`@',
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
