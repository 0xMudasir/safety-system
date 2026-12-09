import 'package:flutter/widgets.dart';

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

/// What a map shows: its markers, framed so every one is in view. With none,
/// the map shows the whole world.
final class MapScene {
  const MapScene(this.markers);

  final List<MapMarker> markers;

  @override
  bool operator ==(Object other) =>
      other is MapScene && _sameMarkers(other.markers, markers);

  @override
  int get hashCode => Object.hashAll(markers);

  @override
  String toString() => 'MapScene($markers)';
}

bool _sameMarkers(List<MapMarker> first, List<MapMarker> second) {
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
