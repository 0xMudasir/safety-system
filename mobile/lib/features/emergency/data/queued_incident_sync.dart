import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/network/api_paths.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/sync/sync_queue.dart';
import 'package:safetysystem/features/emergency/domain/emergency_sources.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';

/// [IncidentSync] through the queue, as emergency operations, which go before
/// everything else (FR-48). Each request names its record by the ID the phone
/// made, so sending it again does no harm (BR-13). The incident is queued
/// before its evidence, so the backend has it first.
final class QueuedIncidentSync implements IncidentSync {
  const QueuedIncidentSync(this._queue);

  final SyncQueue _queue;

  @override
  Future<void> putIncident(Incident incident) => _queue.enqueue(
    id: incidentOperationId(incident.id),
    type: OperationType.syncIncident,
    priority: OperationPriority.emergency,
    request: incidentRequest(incident),
  );

  @override
  Future<void> putLocation(LocationEvidence evidence) {
    final fix = evidence.fix;
    return _queue.enqueue(
      id: evidenceOperationId(evidence.id),
      type: OperationType.syncIncident,
      priority: OperationPriority.emergency,
      request: ApiRequest.put(
        ApiPath.incidentEvidence(evidence.incidentId, evidence.id),
        {
          _Field.type: _locationType,
          _Field.locationAvailable: evidence.isAvailable,
          _Field.latitude: fix?.latitude,
          _Field.longitude: fix?.longitude,
          _Field.accuracyMeters: fix?.accuracyMeters,
          _Field.recordedAt: _utc(evidence.recordedAt),
        },
      ),
    );
  }
}

/// API-12 `PUT /incidents/{id}`. The backend keeps an end time once it has
/// one, so sending an earlier copy of the incident never clears it (D-016).
ApiRequest incidentRequest(Incident incident) =>
    ApiRequest.put(ApiPath.incident(incident.id), {
      _Field.trigger: _wireNameOf(incident.trigger),
      _Field.startedAt: _utc(incident.startedAt),
      _Field.endedAt: incident.endedAt?.toUtc().toIso8601String(),
    });

/// The queue holds one operation per record (FR-44).
String incidentOperationId(String incidentId) => 'incident:$incidentId';

String evidenceOperationId(String evidenceId) => 'evidence:$evidenceId';

/// SRS 4.4 Incident.trigger as the backend names it (SRS 5.3).
String _wireNameOf(IncidentTrigger trigger) => switch (trigger) {
  IncidentTrigger.manual => 'manual',
  IncidentTrigger.hardware => 'hardware',
  IncidentTrigger.discreet => 'discreet',
  IncidentTrigger.risk => 'risk',
  IncidentTrigger.safetyCheck => 'safety_check',
};

/// SRS 4.4 Evidence.type of a location.
const _locationType = 'location';

String _utc(DateTime time) => time.toUtc().toIso8601String();

/// The JSON fields of API-12 and API-13.
abstract final class _Field {
  static const trigger = 'trigger';
  static const startedAt = 'startedAt';
  static const endedAt = 'endedAt';
  static const type = 'type';
  static const locationAvailable = 'locationAvailable';
  static const latitude = 'latitude';
  static const longitude = 'longitude';
  static const accuracyMeters = 'accuracyMeters';
  static const recordedAt = 'recordedAt';
}
