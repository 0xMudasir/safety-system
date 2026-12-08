import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/network/api_client.dart';
import 'package:safetysystem/core/network/api_paths.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/features/alerts/data/queued_alert_sync.dart';
import 'package:safetysystem/features/alerts/domain/alert_sources.dart';
import 'package:safetysystem/features/alerts/domain/emergency_alert.dart';
import 'package:safetysystem/features/emergency/data/queued_incident_sync.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';

/// [PushAlertChannel] over the REST API (API-18). It goes straight to the
/// backend rather than through the queue, because its answer decides who
/// gets an SMS instead (FR-22).
final class PushAlertApi implements PushAlertChannel {
  const PushAlertApi(this._client);

  final ApiClient _client;

  /// The backend answers API-18 with 404 for an incident it doesn't have
  /// yet. The queue sends the incident too, but it may not have done so yet,
  /// so it is sent here first as well: the backend stores it once (BR-13)
  /// and keeps its end time if it already has one (D-016). The SMS alerts
  /// that reached their contacts follow (API-19), for the same reason: the
  /// queue may still hold them, and the backend pushes to no contact an SMS
  /// it knows of has reached (FR-25).
  @override
  Future<List<PushAlertResult>> send(
    Incident incident, {
    required String attemptId,
    required LocationFix? location,
    required List<EmergencyAlert> reachedBySms,
  }) async {
    await _client.send(incidentRequest(incident));
    for (final alert in reachedBySms) {
      await _client.send(smsAlertRequest(alert));
    }
    final answer = await _client.send(
      ApiRequest.post(ApiPath.incidentAlerts(incident.id), {
        _Field.alertId: attemptId,
        _Field.latitude: location?.latitude,
        _Field.longitude: location?.longitude,
        _Field.accuracyMeters: location?.accuracyMeters,
      }),
    );
    return pushAlertResultsOf(answer);
  }
}

/// Reads API-18's answer: one result per contact. Throws a
/// [FormatException] for anything else.
List<PushAlertResult> pushAlertResultsOf(Object? json) {
  if (json is! List<Object?>) {
    throw const FormatException('Not an API-18 answer.');
  }
  return [for (final entry in json) _resultOf(entry)];
}

PushAlertResult _resultOf(Object? json) {
  if (json case {
    _Field.trustedContactId: final String trustedContactId,
    _Field.emergencyAlertId: final String alertId,
    _Field.status: final String status,
  }) {
    return PushAlertResult(
      trustedContactId: trustedContactId,
      alertId: alertId,
      status: _statusOf(status),
    );
  }
  throw const FormatException('Not an API-18 contact result.');
}

AlertStatus _statusOf(String wireName) => switch (wireName) {
  _Status.pending => AlertStatus.pending,
  _Status.successful => AlertStatus.successful,
  _Status.failed => AlertStatus.failed,
  _Status.retrying => AlertStatus.retrying,
  _ => throw FormatException('Not an alert status: $wireName'),
};

/// SRS 4.4 EmergencyAlert.status as the backend names it.
abstract final class _Status {
  static const pending = 'pending';
  static const successful = 'successful';
  static const failed = 'failed';
  static const retrying = 'retrying';
}

/// The JSON fields of API-18.
abstract final class _Field {
  static const alertId = 'alertId';
  static const latitude = 'latitude';
  static const longitude = 'longitude';
  static const accuracyMeters = 'accuracyMeters';
  static const trustedContactId = 'trustedContactId';
  static const emergencyAlertId = 'emergencyAlertId';
  static const status = 'status';
}
