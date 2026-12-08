import 'package:safetysystem/core/platform/sms_sender.dart';

/// One SMS the app asked the phone to send.
typedef SentSms = ({String phoneNumber, String text});

/// Stands in for the phone's SMS: keeps each message and answers [outcome].
final class FakeSmsSender implements SmsSender {
  /// What the phone answers for the next messages.
  SmsOutcome outcome = SmsOutcome.sent;

  /// Every message the app asked to send, in order.
  final sent = <SentSms>[];

  /// Runs while a message is being sent, before the phone answers.
  Future<void> Function()? whileSending;

  /// Whether the phone can send SMS now.
  bool available = true;

  /// Asking whether the phone can send SMS throws this.
  Exception? availabilityFailure;

  @override
  Future<bool> canSend() async {
    final failure = availabilityFailure;
    if (failure != null) {
      throw failure;
    }
    return available;
  }

  @override
  Future<SmsOutcome> send({
    required String phoneNumber,
    required String text,
  }) async {
    sent.add((phoneNumber: phoneNumber, text: text));
    await whileSending?.call();
    return outcome;
  }
}
