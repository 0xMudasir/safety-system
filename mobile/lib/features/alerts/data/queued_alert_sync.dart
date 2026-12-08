import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/network/api_paths.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/sync/sync_queue.dart';
import 'package:safetysystem/features/alerts/domain/alert_sources.dart';
import 'package:safetysystem/features/alerts/domain/emergency_alert.dart';

/// [AlertSync] through the queue, as emergency operations (FR-48). They are
/// queued after the incident they belong to, and the queue keeps that order,
/// so the backend has the incident first. Each request names the alert by
/// the ID the phone made, so sending it again does no harm (BR-13).
final class QueuedAlertSync implements AlertSync {
  const QueuedAlertSync(this._queue);

  final SyncQueue _queue;

  /// A later result of the same alert takes the place of one still waiting
  /// (FR-44).
  @override
  Future<void> smsAlertChanged(EmergencyAlert alert) => _queue.enqueue(
    id: alertOperationId(alert.id),
    type: OperationType.sendAlert,
    priority: OperationPriority.emergency,
    request: smsAlertRequest(alert),
  );
}

/// The queue holds one operation per record (FR-44).
String alertOperationId(String alertId) => 'alert:$alertId';

/// API-19 `PUT /emergency-alerts/{id}`: the SMS alert as the phone keeps it.
ApiRequest smsAlertRequest(EmergencyAlert alert) =>
    ApiRequest.put(ApiPath.emergencyAlert(alert.id), {
      _Field.incidentId: alert.incidentId,
      _Field.trustedContactId: alert.trustedContactId,
      _Field.channel: _smsChannel,
      _Field.status: _wireNameOf(alert.status),
      _Field.attemptCount: alert.attemptCount,
      _Field.lastAttemptAt: alert.lastAttemptAt?.toUtc().toIso8601String(),
      _Field.failureReason: alert.failureReason,
    });

/// SRS 4.4 EmergencyAlert.status as the backend names it (SRS 5.3).
String _wireNameOf(AlertStatus status) => switch (status) {
  AlertStatus.pending => 'pending',
  AlertStatus.successful => 'successful',
  AlertStatus.failed => 'failed',
  AlertStatus.retrying => 'retrying',
};

/// SRS 4.4 EmergencyAlert.channel of an SMS: the only channel API-19 takes.
const _smsChannel = 'sms';

/// The JSON fields of API-19.
abstract final class _Field {
  static const incidentId = 'incidentId';
  static const trustedContactId = 'trustedContactId';
  static const channel = 'channel';
  static const status = 'status';
  static const attemptCount = 'attemptCount';
  static const lastAttemptAt = 'lastAttemptAt';
  static const failureReason = 'failureReason';
}
