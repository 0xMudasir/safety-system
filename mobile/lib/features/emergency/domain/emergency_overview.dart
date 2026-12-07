import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';

/// What SCR-13 Emergency active shows about the emergency going on: who gets
/// the alerts and sees the location, each alert's status, and the latest
/// location (USE-2, FR-27).
final class EmergencyOverview {
  const EmergencyOverview({required this.alerts, this.location});

  /// One for each active trusted contact selected for SOS sharing, in the
  /// order they were added (BR-6, BR-18). They get the user's alerts and see
  /// the user's location.
  final List<ContactAlert> alerts;

  /// The latest location recorded for the emergency; null until the first is
  /// recorded (FR-36).
  final LocationEvidence? location;
}

/// One contact's alert for the emergency going on (FR-27).
final class ContactAlert {
  const ContactAlert({
    required this.contactName,
    this.channel,
    this.status = AlertStatus.pending,
  });

  final String contactName;

  /// How the alert goes; null before it is first sent.
  final AlertChannel? channel;

  /// Pending until its result is known (FR-27).
  final AlertStatus status;

  @override
  bool operator ==(Object other) =>
      other is ContactAlert &&
      other.contactName == contactName &&
      other.channel == channel &&
      other.status == status;

  @override
  int get hashCode => Object.hash(contactName, channel, status);
}
