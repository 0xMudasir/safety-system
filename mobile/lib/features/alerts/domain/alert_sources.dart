import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/core/platform/sms_sender.dart';
import 'package:safetysystem/features/alerts/domain/emergency_alert.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';

/// A trusted contact who gets the emergency alerts: active, and selected for
/// SOS sharing (BR-6, BR-18).
final class AlertRecipient {
  const AlertRecipient({
    required this.trustedContactId,
    required this.phoneNumber,
  });

  final String trustedContactId;

  /// E.164.
  final String phoneNumber;

  @override
  bool operator ==(Object other) =>
      other is AlertRecipient &&
      other.trustedContactId == trustedContactId &&
      other.phoneNumber == phoneNumber;

  @override
  int get hashCode => Object.hash(trustedContactId, phoneNumber);
}

/// The person whose emergency an alert SMS is about, as the SMS names them,
/// in their language (CI-5, CLAUDE.md §4.16).
final class AlertSender {
  const AlertSender({required this.userName, required this.language});

  final String userName;
  final AppLanguage language;
}

/// The emergency alerts as the phone keeps them, in the encrypted database
/// (FR-27).
abstract interface class LocalAlerts {
  /// The user whose emergency [incidentId] is, or null when the incident or
  /// their profile isn't on the phone.
  Future<AlertSender?> senderOf(String incidentId);

  /// The contacts who get the alerts about [incidentId], in the order they
  /// were added. Empty when its user has selected none, or the incident isn't
  /// on the phone.
  Future<List<AlertRecipient>> recipientsOf(String incidentId);

  /// The latest location the phone took for [incidentId], or null before it
  /// has one (FR-24).
  Future<LocationFix?> latestLocationOf(String incidentId);

  /// Each contact's alert about [incidentId], as kept so far (FR-27).
  Future<List<EmergencyAlert>> alertsOf(String incidentId);

  /// Keeps [alert] as its contact's alert for its incident, in place of any
  /// earlier one. Throws when the phone can't save it.
  Future<void> save(EmergencyAlert alert);
}

/// One contact's alert, as the backend answers a push request (API-18).
final class PushAlertResult {
  const PushAlertResult({
    required this.trustedContactId,
    required this.alertId,
    required this.status,
  });

  final String trustedContactId;

  /// The backend's ID of this contact's push alert.
  final String alertId;
  final AlertStatus status;
}

/// Alerts the contacts over the internet: the backend pushes the alert to
/// each contact the user selected for SOS sharing (FR-22, API-18).
abstract interface class PushAlertChannel {
  /// One request for all the contacts, with one result each, carrying
  /// [location] when the phone has one. [attemptId] names this attempt, so
  /// the backend never sends it twice (BR-13). The backend learns of
  /// [reachedBySms], the SMS alerts that reached their contacts, first, so it
  /// pushes to none of those contacts (FR-25). Throws when the backend can't
  /// be reached or refuses the request, for example once the emergency has
  /// ended.
  Future<List<PushAlertResult>> send(
    Incident incident, {
    required String attemptId,
    required LocationFix? location,
    required List<EmergencyAlert> reachedBySms,
  });
}

/// Alerts one contact by SMS from the user's phone (FR-23, DEP-5).
abstract interface class SmsAlertChannel {
  /// Whether an SMS can go now: cellular service, the SMS permission and a
  /// phone that sends SMS (FR-23).
  Future<bool> isAvailable();

  Future<SmsOutcome> send(Incident incident, AlertRecipient recipient);
}

/// The alert SMS, in the user's language (CI-5, CLAUDE.md §4.16).
abstract interface class AlertTexts {
  /// That [userName] needs help, with [location] as coordinates, its time and
  /// a Google Maps link, or saying it isn't available when null.
  String emergency({
    required AppLanguage language,
    required String userName,
    required LocationFix? location,
  });
}

/// Sends the SMS alerts' results to the backend, through the queue, so they
/// reach it once the phone is online (FR-23, FR-27, API-19).
abstract interface class AlertSync {
  Future<void> smsAlertChanged(EmergencyAlert alert);
}
