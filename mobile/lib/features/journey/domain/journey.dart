import 'package:safetysystem/core/geo/geo_point.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/domain/journey_summary.dart';
import 'package:safetysystem/features/journey/domain/planned_route.dart';

/// A monitored journey (SRS 4.4 Journey) while it goes on: where to, by which
/// route, and when the user is expected there.
final class Journey {
  const Journey({
    required this.id,
    required this.destination,
    required this.route,
    required this.startedAt,
    required this.expectedArrivalAt,
  });

  final String id;
  final Destination destination;
  final PlannedRoute route;

  /// UTC.
  final DateTime startedAt;

  /// UTC (FR-17).
  final DateTime expectedArrivalAt;

  /// What the backend receives of it as it starts (API-10).
  JourneySummary get summary => JourneySummary(
    id: id,
    destinationName: destination.name,
    destination: GeoPoint(destination.latitude, destination.longitude),
    startedAt: startedAt,
  );

  @override
  bool operator ==(Object other) =>
      other is Journey &&
      other.id == id &&
      other.destination == destination &&
      other.route == route &&
      other.startedAt == startedAt &&
      other.expectedArrivalAt == expectedArrivalAt;

  @override
  int get hashCode =>
      Object.hash(id, destination, route, startedAt, expectedArrivalAt);

  @override
  String toString() => 'Journey($id to ${destination.name})';
}
