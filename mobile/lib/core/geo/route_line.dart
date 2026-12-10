import 'dart:math' as math;

import 'package:safetysystem/core/geo/geo_point.dart';

/// Where a place is against a route (FR-16, FR-17).
final class RoutePosition {
  const RoutePosition({
    required this.distanceFromRouteMeters,
    required this.distanceAlongMeters,
  });

  /// From the place to the nearest point of the route.
  final double distanceFromRouteMeters;

  /// Along the route, from its start to that nearest point.
  final double distanceAlongMeters;

  @override
  bool operator ==(Object other) =>
      other is RoutePosition &&
      other.distanceFromRouteMeters == distanceFromRouteMeters &&
      other.distanceAlongMeters == distanceAlongMeters;

  @override
  int get hashCode => Object.hash(distanceFromRouteMeters, distanceAlongMeters);

  @override
  String toString() =>
      'RoutePosition(${distanceFromRouteMeters.round()} m off, '
      '${distanceAlongMeters.round()} m along)';
}

/// A route's path, to measure where a place is against it (FR-16, FR-17).
/// Each stretch between two points of the path is a straight line on a flat
/// map around the place measured; over the few hundred metres of a stretch
/// of road, that is within a metre of the distance on the Earth.
final class RouteLine {
  RouteLine(List<GeoPoint> path)
    : _path = List.unmodifiable(path),
      _starts = _startsOf(path);

  final List<GeoPoint> _path;

  /// How far along the route each point of the path is.
  final List<double> _starts;

  /// The mean radius of the Earth.
  static const _earthRadiusMeters = 6371008.8;

  /// The length of one degree of latitude.
  static const _metersPerDegree = _earthRadiusMeters * math.pi / 180;

  /// From the start of the route to its end, along it.
  double get lengthMeters => _starts.isEmpty ? 0 : _starts.last;

  /// Whether places can be measured against it: a path with some length,
  /// so of two points at least.
  bool get isUsable => lengthMeters > 0;

  /// Where [place] is against the route: the nearest point of the route, and
  /// how far along it that point is. The path must have a point.
  RoutePosition locate(GeoPoint place) {
    var nearest = _distance(_flat(_path.first, around: place));
    var along = 0.0;
    for (var index = 1; index < _path.length; index++) {
      final from = _flat(_path[index - 1], around: place);
      final to = _flat(_path[index], around: place);
      final stretch = to - from;
      final lengthSquared = stretch.dot(stretch);
      final share = lengthSquared == 0
          ? 0.0
          : (-from.dot(stretch) / lengthSquared).clamp(0.0, 1.0);
      final distance = _distance(from + stretch * share);
      if (distance < nearest) {
        nearest = distance;
        along =
            _starts[index - 1] + (_starts[index] - _starts[index - 1]) * share;
      }
    }
    return RoutePosition(
      distanceFromRouteMeters: nearest,
      distanceAlongMeters: along,
    );
  }

  static List<double> _startsOf(List<GeoPoint> path) {
    final starts = <double>[];
    for (final point in path) {
      starts.add(
        starts.isEmpty
            ? 0
            : starts.last +
                  _distance(_flat(point, around: path[starts.length - 1])),
      );
    }
    return starts;
  }

  /// [point] on a flat map in metres, with [around] at its centre.
  static _Flat _flat(GeoPoint point, {required GeoPoint around}) {
    return _Flat(
      (point.longitude - around.longitude) *
          _metersPerDegree *
          math.cos(around.latitude * math.pi / 180),
      (point.latitude - around.latitude) * _metersPerDegree,
    );
  }

  static double _distance(_Flat point) => math.sqrt(point.dot(point));
}

/// A point on a flat map, in metres east and north of its centre.
final class _Flat {
  const _Flat(this.east, this.north);

  final double east;
  final double north;

  _Flat operator -(_Flat other) =>
      _Flat(east - other.east, north - other.north);

  _Flat operator +(_Flat other) =>
      _Flat(east + other.east, north + other.north);

  _Flat operator *(double factor) => _Flat(east * factor, north * factor);

  double dot(_Flat other) => east * other.east + north * other.north;
}
