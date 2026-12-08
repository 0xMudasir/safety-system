import 'package:safetysystem/core/domain/enums.dart';

/// SRS 4.4 EmergencyAlert: the latest attempt to alert one trusted contact
/// about one incident (FR-27). The phone keeps one per contact and incident
/// (DECISIONS D-017), so an SMS sent after a failed push takes its place.
/// Times are in UTC.
final class EmergencyAlert {
  const EmergencyAlert({
    required this.id,
    required this.incidentId,
    required this.trustedContactId,
    required this.channel,
    required this.status,
    required this.attemptCount,
    required this.createdAt,
    this.lastAttemptAt,
    this.failureReason,
  });

  /// The backend's ID for a push alert (API-18), the phone's for an SMS alert
  /// (API-19).
  final String id;
  final String incidentId;
  final String trustedContactId;
  final AlertChannel channel;
  final AlertStatus status;

  /// 0 exactly when [lastAttemptAt] is null.
  final int attemptCount;
  final DateTime createdAt;
  final DateTime? lastAttemptAt;

  /// Why it failed; only for a failed or retrying alert.
  final String? failureReason;

  @override
  bool operator ==(Object other) =>
      other is EmergencyAlert &&
      other.id == id &&
      other.incidentId == incidentId &&
      other.trustedContactId == trustedContactId &&
      other.channel == channel &&
      other.status == status &&
      other.attemptCount == attemptCount &&
      other.createdAt == createdAt &&
      other.lastAttemptAt == lastAttemptAt &&
      other.failureReason == failureReason;

  @override
  int get hashCode => Object.hash(
    id,
    incidentId,
    trustedContactId,
    channel,
    status,
    attemptCount,
    createdAt,
    lastAttemptAt,
    failureReason,
  );
}

/// Why an SMS alert failed (FR-23, FR-27). The backend names the push
/// failures itself (DECISIONS D-017).
abstract final class SmsFailureReason {
  /// The phone could not send it, for example with no service or an invalid
  /// number.
  static const notSent = 'sms_not_sent';

  /// On iOS, the user closed the pre-filled message without sending it.
  static const cancelled = 'sms_cancelled';
}
