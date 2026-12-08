import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/features/alerts/domain/alert_sources.dart';
import 'package:safetysystem/features/alerts/domain/emergency_alert.dart';

/// Stands in for the alerts kept on the phone: answers [recipients] and
/// [sender], keeps every save in order, and answers the latest of each
/// contact as their alert.
final class RecordingLocalAlerts implements LocalAlerts {
  /// The user whose emergency it is; null when their profile isn't kept.
  AlertSender? sender = const AlertSender(
    userName: 'Sara Owner',
    language: AppLanguage.english,
  );

  /// The contacts selected for SOS sharing.
  List<AlertRecipient> recipients = const [];

  /// The latest location the phone has for the incident.
  LocationFix? location;

  /// Reading the location throws, as when the database can't be read.
  bool failLocation = false;

  /// Reading the contacts or the alerts throws, as when the database can't
  /// be read.
  bool failReads = false;

  /// Every alert saved, in order.
  final saved = <EmergencyAlert>[];

  /// Each save throws, as when storage is full.
  bool failSaves = false;

  /// Each contact's alert as the phone keeps it: the latest saved.
  Map<String, EmergencyAlert> get kept => {
    for (final alert in saved) alert.trustedContactId: alert,
  };

  @override
  Future<AlertSender?> senderOf(String incidentId) async => sender;

  @override
  Future<List<AlertRecipient>> recipientsOf(String incidentId) async {
    if (failReads) {
      throw Exception('Database locked.');
    }
    return recipients;
  }

  @override
  Future<LocationFix?> latestLocationOf(String incidentId) async {
    if (failLocation) {
      throw Exception('Database locked.');
    }
    return location;
  }

  @override
  Future<List<EmergencyAlert>> alertsOf(String incidentId) async {
    if (failReads) {
      throw Exception('Database locked.');
    }
    return [
      for (final alert in kept.values)
        if (alert.incidentId == incidentId) alert,
    ];
  }

  @override
  Future<void> save(EmergencyAlert alert) async {
    if (failSaves) {
      throw Exception('Storage full.');
    }
    saved.add(alert);
  }
}
