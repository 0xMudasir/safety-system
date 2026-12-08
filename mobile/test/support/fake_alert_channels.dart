import 'dart:async';

import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/core/platform/sms_sender.dart';
import 'package:safetysystem/features/alerts/domain/alert_sources.dart';
import 'package:safetysystem/features/alerts/domain/emergency_alert.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';

/// The backend's answer for one contact the push reached: its alert ID is
/// `server-` and the contact's ID.
PushAlertResult pushedTo(
  String trustedContactId, {
  AlertStatus status = AlertStatus.successful,
}) => PushAlertResult(
  trustedContactId: trustedContactId,
  alertId: 'server-$trustedContactId',
  status: status,
);

/// One push request the app made.
typedef PushAttempt = ({
  Incident incident,
  String attemptId,
  LocationFix? location,
  List<EmergencyAlert> reachedBySms,
});

/// Stands in for the backend's push alerts (API-18): answers [results], or
/// throws [failure].
final class FakePushAlertChannel implements PushAlertChannel {
  /// What the backend answers.
  List<PushAlertResult> results = const [];

  /// Each request throws this, as when the backend can't be reached.
  Exception? failure;

  /// Every request, in order.
  final attempts = <PushAttempt>[];

  @override
  Future<List<PushAlertResult>> send(
    Incident incident, {
    required String attemptId,
    required LocationFix? location,
    required List<EmergencyAlert> reachedBySms,
  }) async {
    attempts.add((
      incident: incident,
      attemptId: attemptId,
      location: location,
      reachedBySms: reachedBySms,
    ));
    final failure = this.failure;
    if (failure != null) {
      throw failure;
    }
    return results;
  }
}

/// Stands in for the SMS alerts: each is sent unless [outcomeOf] or
/// [failureOf] says otherwise for its contact.
final class FakeSmsAlertChannel implements SmsAlertChannel {
  /// Whether the phone can send SMS now.
  bool available = true;

  /// Asking whether the phone can send SMS throws this.
  Exception? availabilityFailure;

  /// What the phone answers, by contact ID; sent for the others.
  final outcomeOf = <String, SmsOutcome>{};

  /// Sending to these contacts throws, by contact ID.
  final failureOf = <String, Exception>{};

  /// Every contact an SMS was asked for, in order.
  final sentTo = <AlertRecipient>[];

  /// Runs while an SMS is being sent, before the phone answers.
  Future<void> Function(AlertRecipient recipient)? whileSending;

  @override
  Future<bool> isAvailable() async {
    final failure = availabilityFailure;
    if (failure != null) {
      throw failure;
    }
    return available;
  }

  @override
  Future<SmsOutcome> send(Incident incident, AlertRecipient recipient) async {
    sentTo.add(recipient);
    await whileSending?.call(recipient);
    final failure = failureOf[recipient.trustedContactId];
    if (failure != null) {
      throw failure;
    }
    return outcomeOf[recipient.trustedContactId] ?? SmsOutcome.sent;
  }
}
