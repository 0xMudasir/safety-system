import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/platform/location_source.dart';

/// SRS 4.4 Incident: the record of one emergency (FR-36, FR-37). Times are in
/// UTC.
final class Incident {
  const Incident({
    required this.id,
    required this.trigger,
    required this.startedAt,
    this.endedAt,
  });

  final String id;
  final IncidentTrigger trigger;
  final DateTime startedAt;

  /// Null while the emergency is active.
  final DateTime? endedAt;

  @override
  bool operator ==(Object other) =>
      other is Incident &&
      other.id == id &&
      other.trigger == trigger &&
      other.startedAt == startedAt &&
      other.endedAt == endedAt;

  @override
  int get hashCode => Object.hash(id, trigger, startedAt, endedAt);
}

/// SRS 4.4 Evidence of type location: where the user was during an emergency,
/// or that the phone couldn't tell (FR-36).
final class LocationEvidence {
  const LocationEvidence({
    required this.id,
    required this.incidentId,
    required this.fix,
    required this.recordedAt,
  });

  final String id;
  final String incidentId;

  /// Null when location services couldn't give a location.
  final LocationFix? fix;

  /// In UTC: when the location was taken, or when it was found unavailable.
  final DateTime recordedAt;

  bool get isAvailable => fix != null;

  @override
  bool operator ==(Object other) =>
      other is LocationEvidence &&
      other.id == id &&
      other.incidentId == incidentId &&
      other.fix == fix &&
      other.recordedAt == recordedAt;

  @override
  int get hashCode => Object.hash(id, incidentId, fix, recordedAt);
}
