import 'package:flutter/services.dart';
import 'package:safetysystem/core/logging/app_logger.dart';

/// What became of an SMS the app sent.
enum SmsOutcome {
  /// The phone's network took the message.
  sent,

  /// It could not be sent, for example with no service or no SMS on the
  /// phone.
  failed,

  /// On iOS, the user closed the pre-filled message without sending it.
  cancelled,
}

/// Sends SMS from the user's own phone, with no SMS gateway (DEP-5, DECISIONS
/// A3.16). Android sends the message straight away. iOS can't, so it opens a
/// pre-filled message that the user taps to send (CLAUDE.md §7).
abstract interface class SmsSender {
  Future<SmsOutcome> send({required String phoneNumber, required String text});
}

/// [SmsSender] over the app's own platform code: `SmsChannel.kt` on Android
/// and `SmsChannel.swift` on iOS, reached through [smsChannel].
final class PlatformSmsSender implements SmsSender {
  const PlatformSmsSender({required this._logger});

  final AppLogger _logger;

  @override
  Future<SmsOutcome> send({
    required String phoneNumber,
    required String text,
  }) async {
    try {
      final outcome = await smsChannel.invokeMethod<String>(SmsMethod.send, {
        SmsArgument.phoneNumber: phoneNumber,
        SmsArgument.text: text,
      });
      final known = SmsOutcome.values.asNameMap()[outcome];
      if (known == null) {
        _logger.warn('The phone answered an SMS with an unknown outcome');
        return SmsOutcome.failed;
      }
      return known;
    } on PlatformException catch (error, stackTrace) {
      _logger.error('The phone could not send an SMS', error, stackTrace);
      return SmsOutcome.failed;
    } on MissingPluginException catch (error, stackTrace) {
      _logger.error('This phone has no SMS code', error, stackTrace);
      return SmsOutcome.failed;
    }
  }
}

/// The app's platform code for sending SMS (DECISIONS A3.16).
const smsChannel = MethodChannel('com.fyp.safetysystem/sms');

/// The methods on [smsChannel].
abstract final class SmsMethod {
  /// Sends a text to a phone number and answers with an [SmsOutcome] name.
  static const send = 'send';
}

/// The arguments of [SmsMethod.send].
abstract final class SmsArgument {
  /// E.164 (CLAUDE.md §4.13).
  static const phoneNumber = 'phoneNumber';
  static const text = 'text';
}
