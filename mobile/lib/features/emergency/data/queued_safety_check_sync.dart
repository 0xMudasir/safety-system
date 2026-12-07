import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/network/api_paths.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/sync/sync_queue.dart';
import 'package:safetysystem/features/emergency/domain/safety_check.dart';
import 'package:safetysystem/features/emergency/domain/safety_check_sources.dart';

/// [SafetyCheckSync] through the queue. A safety-check outcome is part of the
/// journey summary that is synced (CLAUDE.md §4.6), so it waits behind the
/// emergency operations: an incident it led to reaches the backend first.
/// The request names the check by the ID the phone made, and the latest
/// outcome replaces an unsent one, so sending it again does no harm (BR-13).
final class QueuedSafetyCheckSync implements SafetyCheckSync {
  const QueuedSafetyCheckSync(this._queue);

  final SyncQueue _queue;

  @override
  Future<void> putRiskEvent(SafetyCheck check) => _queue.enqueue(
    id: riskEventOperationId(check.id),
    type: OperationType.syncJourney,
    priority: OperationPriority.normal,
    request: ApiRequest.put(ApiPath.riskEvent(check.id), {
      _Field.journeyId: check.journeyId,
      _Field.incidentId: check.incidentId,
      _Field.reason: _reasonOf(check.reason),
      _Field.occurredAt: _utc(check.occurredAt),
      _Field.outcome: _outcomeOf(check.outcome),
      _Field.respondedAt: check.respondedAt?.toUtc().toIso8601String(),
    }),
  );
}

/// The queue holds one operation per record (FR-44).
String riskEventOperationId(String riskEventId) => 'riskEvent:$riskEventId';

/// SRS 4.4 RiskEvent.reason as the backend names it (SRS 5.3).
String _reasonOf(RiskEventReason reason) => switch (reason) {
  RiskEventReason.riskThreshold => 'risk_threshold',
  RiskEventReason.routeDeviation => 'route_deviation',
  RiskEventReason.journeyDelay => 'journey_delay',
};

/// SRS 4.4 RiskEvent.outcome as the backend names it (SRS 5.3).
String _outcomeOf(SafetyCheckOutcome outcome) => switch (outcome) {
  SafetyCheckOutcome.pending => 'pending',
  SafetyCheckOutcome.safe => 'safe',
  SafetyCheckOutcome.help => 'help',
  SafetyCheckOutcome.noResponse => 'no_response',
};

String _utc(DateTime time) => time.toUtc().toIso8601String();

/// The JSON fields of API-11.
abstract final class _Field {
  static const journeyId = 'journeyId';
  static const incidentId = 'incidentId';
  static const reason = 'reason';
  static const occurredAt = 'occurredAt';
  static const outcome = 'outcome';
  static const respondedAt = 'respondedAt';
}
