import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/core/platform/sms_sender.dart';
import 'package:safetysystem/features/alerts/domain/alert_sources.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';

/// The [SmsAlertChannel] of the user's own phone (FR-23, CI-5): an SMS in the
/// user's language saying they need help, with their location as coordinates
/// and a Google Maps link.
///
/// The SMS goes as soon as the alerts start (PER-4), so it never waits for a
/// new location. It carries the newest location the phone has kept for the
/// emergency, or else the last location the phone found, with its time, so
/// the contact can tell how old it is. Without either, it says the location
/// isn't available. A location the phone can't read never holds the SMS back
/// (BR-14).
final class AlertSms implements SmsAlertChannel {
  const AlertSms({
    required this._local,
    required this._location,
    required this._sms,
    required this._texts,
    required this._logger,
  });

  final LocalAlerts _local;
  final LocationSource _location;
  final SmsSender _sms;
  final AlertTexts _texts;
  final AppLogger _logger;

  @override
  Future<bool> isAvailable() => _sms.canSend();

  @override
  Future<SmsOutcome> send(Incident incident, AlertRecipient recipient) async {
    final sender = await _local.senderOf(incident.id);
    if (sender == null) {
      _logger.warn('No profile on the phone to write the alert SMS');
      return SmsOutcome.failed;
    }
    final text = _texts.emergency(
      language: sender.language,
      userName: sender.userName,
      location: await _keptLocationOf(incident) ?? await _location.lastKnown(),
    );
    return _sms.send(phoneNumber: recipient.phoneNumber, text: text);
  }

  Future<LocationFix?> _keptLocationOf(Incident incident) async {
    try {
      return await _local.latestLocationOf(incident.id);
    } on Exception catch (error, stackTrace) {
      _logger.error(
        'The location for the alert SMS could not be read',
        error,
        stackTrace,
      );
      return null;
    }
  }
}
