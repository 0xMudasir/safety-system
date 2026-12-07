import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/platform/sms_sender.dart';

import '../../support/recording_logger.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late RecordingLogger logger;
  late PlatformSmsSender sender;
  late List<MethodCall> calls;

  /// The platform code answers each send with [answer].
  void answerWith(Object? Function() answer) =>
      messenger.setMockMethodCallHandler(smsChannel, (call) async {
        calls.add(call);
        return answer();
      });

  setUp(() {
    logger = RecordingLogger();
    sender = PlatformSmsSender(logger: logger);
    calls = [];
  });
  tearDown(() => messenger.setMockMethodCallHandler(smsChannel, null));

  group('PlatformSmsSender (DEP-5, DECISIONS A3.16)', () {
    test(
      'DEP-5 asks the platform code to send the text to the number',
      () async {
        answerWith(() => 'sent');

        final outcome = await sender.send(
          phoneNumber: '+923334567890',
          text: 'Invite',
        );

        expect(outcome, SmsOutcome.sent);
        expect(calls.single.method, SmsMethod.send);
        expect(calls.single.arguments, {
          SmsArgument.phoneNumber: '+923334567890',
          SmsArgument.text: 'Invite',
        });
      },
    );

    test('FR-52 passes on a failed or, on iOS, cancelled message', () async {
      answerWith(() => 'failed');
      expect(
        await sender.send(phoneNumber: '+923334567890', text: 'Invite'),
        SmsOutcome.failed,
      );

      answerWith(() => 'cancelled');
      expect(
        await sender.send(phoneNumber: '+923334567890', text: 'Invite'),
        SmsOutcome.cancelled,
      );
      expect(logger.entries, isEmpty);
    });

    test(
      'FR-52 an answer it does not know counts as failed, with a warning',
      () async {
        answerWith(() => null);

        expect(
          await sender.send(phoneNumber: '+923334567890', text: 'Invite'),
          SmsOutcome.failed,
        );
        expect(logger.entries.single.$1, LogLevel.warn);
      },
    );

    test(
      'FR-52 an error in the platform code counts as failed and is logged',
      () async {
        answerWith(() => throw PlatformException(code: 'missing_argument'));

        expect(
          await sender.send(phoneNumber: '+923334567890', text: 'Invite'),
          SmsOutcome.failed,
        );
        expect(logger.entries.single.$1, LogLevel.error);
      },
    );

    test(
      'FR-52 a phone without the platform code counts as failed and is logged',
      () async {
        expect(
          await sender.send(phoneNumber: '+923334567890', text: 'Invite'),
          SmsOutcome.failed,
        );
        expect(logger.entries.single.$1, LogLevel.error);
      },
    );
  });

  group('The SMS platform code is wired on both platforms (A3.16)', () {
    String read(String path) => File(path).readAsStringSync();

    test('A3.16 Android registers SmsChannel on the same channel name', () {
      expect(
        read(
          'android/app/src/main/kotlin/com/fyp/safetysystem/MainActivity.kt',
        ),
        contains('SmsChannel(applicationContext).register(messenger)'),
      );
      expect(
        read('android/app/src/main/kotlin/com/fyp/safetysystem/SmsChannel.kt'),
        contains('"${smsChannel.name}"'),
      );
      expect(
        read('android/app/src/main/AndroidManifest.xml'),
        contains('android.permission.SEND_SMS'),
      );
    });

    test(
      'CLAUDE.md §7 iOS registers SmsChannel, which is in the Runner target',
      () {
        expect(
          read('ios/Runner/AppDelegate.swift'),
          contains('smsChannel.register(with: registrar.messenger())'),
        );
        expect(
          read('ios/Runner/SmsChannel.swift'),
          contains('"${smsChannel.name}"'),
        );
        expect(
          read('ios/Runner.xcodeproj/project.pbxproj'),
          contains('SmsChannel.swift in Sources'),
        );
      },
    );
  });
}
