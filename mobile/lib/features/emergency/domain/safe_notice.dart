import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/core/platform/connectivity_monitor.dart';
import 'package:safetysystem/core/platform/sms_sender.dart';
import 'package:safetysystem/features/emergency/domain/emergency_sources.dart';

/// Tells the contacts selected for SOS sharing that the user is safe, once
/// the user has ended the emergency (FR-1, UC-02 7b, BR-5).
///
/// With internet, the backend tells them with a push when the ended incident
/// reaches it (API-12), so the phone sends nothing more. Without internet, or
/// when the phone can't tell, the phone sends each of them an SMS in the
/// user's language. The ended incident still waits in the queue, so they are
/// also told by push once the phone is back online.
final class SafeNotice {
  const SafeNotice({
    required this._connectivity,
    required this._audience,
    required this._sms,
    required this._texts,
    required this._logger,
  });

  final ConnectivityMonitor _connectivity;
  final LocalSafeAudience _audience;
  final SmsSender _sms;
  final SafeTexts _texts;
  final AppLogger _logger;

  Future<void> send(String userId) async {
    if (await _isOnline()) {
      return;
    }
    final audience = await _audience.of(userId);
    if (audience == null) {
      _logger.warn('No profile on the phone to tell the contacts by SMS');
      return;
    }
    final text = _texts.userSafe(
      language: audience.language,
      userName: audience.userName,
    );
    var notSent = 0;
    for (final phoneNumber in audience.phoneNumbers) {
      final outcome = await _sms.send(phoneNumber: phoneNumber, text: text);
      if (outcome != SmsOutcome.sent) {
        notSent++;
      }
    }
    if (notSent > 0) {
      _logger.warn(
        '$notSent of ${audience.phoneNumbers.length} "user is safe" SMS '
        'were not sent',
      );
    }
  }

  /// A connection the phone can't read counts as none, so the contacts are
  /// told by SMS.
  Future<bool> _isOnline() async {
    try {
      return await _connectivity.isConnected();
    } on Exception catch (error, stackTrace) {
      _logger.error(
        'The phone could not tell if it is online',
        error,
        stackTrace,
      );
      return false;
    }
  }
}
