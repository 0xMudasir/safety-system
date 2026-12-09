import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/platform/ongoing_notice.dart';
import 'package:safetysystem/core/platform/power_button.dart';

const _notice = OngoingNotice(
  title: 'Power-button SOS is on',
  text: 'Press the power button 3 times within 3 seconds to start SOS.',
  channelName: 'Power-button SOS',
  channelDescription: 'Shows while PINGO listens for the power button.',
);

const _kotlin = 'android/app/src/main/kotlin/com/fyp/safetysystem';

String _read(String path) => File(path).readAsStringSync();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const button = PlatformPowerButton();

  late List<MethodCall> calls;

  /// The platform code answers each call with [answer].
  void answerWith(Object? Function() answer) =>
      messenger.setMockMethodCallHandler(powerButtonChannel, (call) async {
        calls.add(call);
        return answer();
      });

  setUp(() => calls = []);
  tearDown(() {
    messenger.setMockMethodCallHandler(powerButtonChannel, null);
    messenger.setMockStreamHandler(powerButtonPressChannel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  group('PlatformPowerButton (FR-2, HI-2, DECISIONS A5.9)', () {
    test('HI-2 only Android reports the power button (CLAUDE.md §7)', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(button.isAvailable, isTrue);

      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(button.isAvailable, isFalse);
    });

    test('FR-2 reads the switch from the platform code', () async {
      answerWith(() => true);
      expect(await button.isOn(), isTrue);

      answerWith(() => false);
      expect(await button.isOn(), isFalse);
      expect(calls.map((call) => call.method), [
        PowerButtonMethod.isOn,
        PowerButtonMethod.isOn,
      ]);
    });

    test('FR-2 turning on and listening again send the notice', () async {
      answerWith(() => null);

      await button.turnOn(_notice);
      await button.keepListening(_notice);
      await button.turnOff();

      expect(calls.map((call) => call.method), [
        PowerButtonMethod.turnOn,
        PowerButtonMethod.keepListening,
        PowerButtonMethod.turnOff,
      ]);
      const arguments = {
        OngoingNoticeArgument.title: 'Power-button SOS is on',
        OngoingNoticeArgument.text:
            'Press the power button 3 times within 3 seconds to start SOS.',
        OngoingNoticeArgument.channelName: 'Power-button SOS',
        OngoingNoticeArgument.channelDescription:
            'Shows while PINGO listens for the power button.',
      };
      expect(calls[0].arguments, arguments);
      expect(calls[1].arguments, arguments);
      expect(calls[2].arguments, isNull);
    });

    test('FR-2 a refusal of the platform code is a PowerButtonFailure', () {
      answerWith(() => throw PlatformException(code: 'not_started'));

      expect(button.turnOn(_notice), throwsA(isA<PowerButtonFailure>()));
    });

    test('HI-2 a phone without the platform code is a PowerButtonFailure '
        '(UC-03 E1)', () {
      expect(button.isOn(), throwsA(isA<PowerButtonFailure>()));
    });

    test('UC-03 step 2 each press arrives as the time since the phone '
        'started', () async {
      messenger.setMockStreamHandler(
        powerButtonPressChannel,
        MockStreamHandler.inline(
          onListen: (arguments, events) {
            events
              ..success(120500)
              ..success(121000)
              ..endOfStream();
          },
        ),
      );

      expect(await button.presses.toList(), [
        const Duration(milliseconds: 120500),
        const Duration(milliseconds: 121000),
      ]);
    });
  });

  group('The power-button platform code is wired on Android (D-037)', () {
    test('D-037 the app engine registers PowerButtonChannel on the same '
        'channel names', () {
      expect(
        _read('$_kotlin/AppEngine.kt'),
        contains('PowerButtonChannel(context).register(messenger)'),
      );
      final channel = _read('$_kotlin/PowerButtonChannel.kt');
      expect(channel, contains('"${powerButtonChannel.name}"'));
      expect(channel, contains('"${powerButtonPressChannel.name}"'));
      for (final method in [
        PowerButtonMethod.isOn,
        PowerButtonMethod.turnOn,
        PowerButtonMethod.keepListening,
        PowerButtonMethod.turnOff,
      ]) {
        expect(channel, contains('"$method"'), reason: method);
      }
      expect(channel, contains('OngoingNotice.of(call)'));
    });

    test('D-037 the screen shows the engine the service keeps running', () {
      final activity = _read('$_kotlin/MainActivity.kt');
      expect(activity, contains('AppEngine.get(context)'));
      expect(
        activity,
        contains('shouldDestroyEngineWithHost(): Boolean = false'),
      );
    });

    test('D-037 the manifest declares the service, its permissions and the '
        'restart after a reboot', () {
      final manifest = _read('android/app/src/main/AndroidManifest.xml');
      for (final permission in [
        'android.permission.FOREGROUND_SERVICE',
        'android.permission.FOREGROUND_SERVICE_SPECIAL_USE',
        'android.permission.RECEIVE_BOOT_COMPLETED',
      ]) {
        expect(manifest, contains('"$permission"'), reason: permission);
      }
      expect(manifest, contains('android:name=".PowerButtonService"'));
      expect(manifest, contains('android:foregroundServiceType="specialUse"'));
      expect(manifest, contains('android:name=".BootReceiver"'));
      expect(
        _read('$_kotlin/BootReceiver.kt'),
        contains('start(context, PowerButtonService::class.java)'),
      );
      expect(manifest, contains('android.intent.action.BOOT_COMPLETED'));
      expect(manifest, contains('android.intent.action.MY_PACKAGE_REPLACED'));
    });
  });
}
