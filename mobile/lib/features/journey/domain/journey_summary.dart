import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/geo/geo_point.dart';

/// All the backend receives of a journey (API-10, FR-21, CLAUDE.md §4.6):
/// where to, when it started and, once it has, when it ended. The route and
/// the trail never leave the phone.
final class JourneySummary {
  const JourneySummary({
    required this.id,
    required this.destinationName,
    required this.destination,
    required this.startedAt,
    this.endedAt,
  });

  final String id;
  final String destinationName;
  final GeoPoint destination;

  /// UTC.
  final DateTime startedAt;

  /// UTC; null while the journey goes on.
  final DateTime? endedAt;

  JourneyStatus get status =>
      endedAt == null ? JourneyStatus.active : JourneyStatus.ended;

  @override
  bool operator ==(Object other) =>
      other is JourneySummary &&
      other.id == id &&
      other.destinationName == destinationName &&
      other.destination == destination &&
      other.startedAt == startedAt &&
      other.endedAt == endedAt;

  @override
  int get hashCode =>
      Object.hash(id, destinationName, destination, startedAt, endedAt);

  @override
  String toString() => 'JourneySummary($id, ${status.name})';
}
