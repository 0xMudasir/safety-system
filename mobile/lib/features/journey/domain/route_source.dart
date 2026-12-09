import 'package:safetysystem/core/geo/geo_point.dart';
import 'package:safetysystem/features/journey/domain/planned_route.dart';

/// Where driving routes come from: Mapbox's Directions API, driving profile
/// only (SRS 5.2, ADR-9).
abstract interface class RouteSource {
  /// The driving route [from] the user's location [to] the destination.
  /// Throws a [RouteFailure] when there is none.
  Future<PlannedRoute> drivingRoute({
    required GeoPoint from,
    required GeoPoint to,
  });
}

/// Why no route came (FR-13: the journey doesn't start, and the user is told
/// what to do).
sealed class RouteFailure implements Exception {
  const RouteFailure();
}

/// The route service can't be reached: no internet (USE-6).
final class RouteUnreachable extends RouteFailure {
  const RouteUnreachable(this.cause);

  final Object cause;

  @override
  String toString() => 'RouteUnreachable($cause)';
}

/// The route service answered with an error, or with an answer the app
/// can't read.
final class RouteUnavailable extends RouteFailure {
  const RouteUnavailable(this.statusCode);

  /// The HTTP status of the answer, when there was one.
  final int? statusCode;

  @override
  String toString() => 'RouteUnavailable($statusCode)';
}

/// No road leads to the destination, or it is too far to drive: the user
/// chooses another one.
final class RouteNotFound extends RouteFailure {
  const RouteNotFound();

  @override
  String toString() => 'RouteNotFound()';
}
