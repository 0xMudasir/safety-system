import 'package:safetysystem/core/geo/geo_point.dart';

/// The journey going on, as SCR-11 Active journey and Home show it (FR-14):
/// where to, along which route, and when the user was expected there as it
/// started (FR-17).
final class JourneyOverview {
  const JourneyOverview({
    required this.id,
    required this.destinationName,
    required this.destination,
    required this.path,
    required this.expectedArrivalAt,
  });

  final String id;
  final String destinationName;
  final GeoPoint destination;

  /// The route kept at the start, from the start to the destination.
  final List<GeoPoint> path;

  /// UTC.
  final DateTime expectedArrivalAt;

  @override
  String toString() => 'JourneyOverview($id to $destinationName)';
}
