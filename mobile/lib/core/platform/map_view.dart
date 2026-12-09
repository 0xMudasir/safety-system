import 'package:flutter/widgets.dart';
import 'package:safetysystem/core/geo/geo_point.dart';

/// What a marker on a map stands for, each drawn as in the Figma.
enum MapMarkerKind {
  /// The user's own position: a black dot with a white ring.
  you,

  /// The journey's destination: a hollow black ring.
  destination,

  /// The location shared during an emergency: a black pin.
  sharedLocation,
}

/// A place marked on a map.
final class MapMarker {
  const MapMarker(this.kind, {required this.latitude, required this.longitude});

  final MapMarkerKind kind;

  /// Degrees.
  final double latitude;
  final double longitude;

  GeoPoint get point => GeoPoint(latitude, longitude);

  @override
  bool operator ==(Object other) =>
      other is MapMarker &&
      other.kind == kind &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(kind, latitude, longitude);

  @override
  String toString() => 'MapMarker(${kind.name}, $latitude, $longitude)';
}

/// What a map shows: its markers and a route drawn as a line under them,
/// framed so all of it is in view. With nothing, the map stays where it is.
final class MapScene {
  const MapScene(this.markers, {this.route = const []});

  final List<MapMarker> markers;

  /// A driving route, from its start to its end; empty when there is none.
  final List<GeoPoint> route;

  /// Every place the map shows.
  List<GeoPoint> get points => [
    for (final marker in markers) marker.point,
    ...route,
  ];

  @override
  bool operator ==(Object other) =>
      other is MapScene &&
      _samePoints(other.markers, markers) &&
      _samePoints(other.route, route);

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(markers), Object.hashAll(route));

  @override
  String toString() => 'MapScene($markers, route of ${route.length} points)';
}

bool _samePoints<T>(List<T> first, List<T> second) {
  if (first.length != second.length) {
    return false;
  }
  for (final (index, marker) in first.indexed) {
    if (second[index] != marker) {
      return false;
    }
  }
  return true;
}

/// Builds the map that shows [scene]: Mapbox in the app (SRS 5.2), a fake in
/// widget tests, which can't show a native map.
typedef MapViewBuilder = Widget Function(MapScene scene);
