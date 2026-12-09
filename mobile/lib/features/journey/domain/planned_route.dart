import 'package:safetysystem/core/geo/geo_point.dart';
import 'package:safetysystem/core/geo/polyline.dart';

/// The driving route of a journey, taken when it starts and kept on the
/// phone, so monitoring works without internet (FR-13, ADR-9).
final class PlannedRoute {
  PlannedRoute({
    required this.encoded,
    required this.distanceMeters,
    required this.travelTime,
  });

  /// The route's path in Mapbox's `polyline6` format, as kept on the phone
  /// (SRS 4.4 Journey.plannedRoute).
  final String encoded;

  /// Metres, along the road.
  final double distanceMeters;

  /// How long the drive takes, by Mapbox's estimate (FR-17).
  final Duration travelTime;

  /// The route's path, from its start to the destination.
  late final List<GeoPoint> path = decodePolyline6(encoded);

  @override
  bool operator ==(Object other) =>
      other is PlannedRoute &&
      other.encoded == encoded &&
      other.distanceMeters == distanceMeters &&
      other.travelTime == travelTime;

  @override
  int get hashCode => Object.hash(encoded, distanceMeters, travelTime);

  @override
  String toString() => 'PlannedRoute($distanceMeters m, $travelTime)';
}
