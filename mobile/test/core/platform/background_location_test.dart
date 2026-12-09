import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/platform/background_location.dart';
import 'package:safetysystem/core/platform/ongoing_notice.dart';

const _notice = OngoingNotice(
  title: 'PINGO is running',
  text: 'Tap to open the app.',
  channelName: 'Background activity',
  channelDescription: 'Shows while PINGO works in the background.',
);

const _kotlin = 'android/app/src/main/kotlin/com/fyp/safetysystem';

String _read(String path) => File(path).readAsStringSync();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const location = PlatformBackgroundLocation();

  late List<MethodCall> calls;

  void answerWith(Object? Function() answer) => messenger
      .setMockMethodCallHandler(backgroundLocationChannel, (call) async {
        calls.add(call);
        return answer();
      });

  setUp(() => calls = []);
  tearDown(() {
    messenger.setMockMethodCallHandler(backgroundLocationChannel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  group('PlatformBackgroundLocation (FR-24, ADR-13, D-043)', () {
    test('D-034 only Android has it for now (iOS is paused)', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(location.isAvailable, isTrue);

      for (final other in [TargetPlatform.iOS, TargetPlatform.linux]) {
        debugDefaultTargetPlatformOverride = other;
        expect(location.isAvailable, isFalse, reason: other.name);
      }
    });

    test(
      'ADR-13 starting sends the notice, and stopping sends nothing',
      () async {
        answerWith(() => null);

        await location.start(_notice);
        await location.stop();

        expect(calls.map((call) => call.method), [
          BackgroundLocationMethod.start,
          BackgroundLocationMethod.stop,
        ]);
        expect(calls[0].arguments, {
          OngoingNoticeArgument.title: 'PINGO is running',
          OngoingNoticeArgument.text: 'Tap to open the app.',
          OngoingNoticeArgument.channelName: 'Background activity',
          OngoingNoticeArgument.channelDescription:
              'Shows while PINGO works in the background.',
        });
        expect(calls[1].arguments, isNull);
      },
    );

    test('D-043 a refusal of the platform code is a '
        'BackgroundLocationFailure', () {
      answerWith(() => throw PlatformException(code: 'not_allowed'));

      expect(
        location.start(_notice),
        throwsA(isA<BackgroundLocationFailure>()),
      );
    });

    test('D-043 a phone without the platform code is a '
        'BackgroundLocationFailure', () {
      expect(location.stop(), throwsA(isA<BackgroundLocationFailure>()));
    });
  });

  group('Background location is wired on Android (ADR-13, D-043)', () {
    test('D-043 the app engine registers BackgroundLocationChannel on the '
        'same channel name and methods', () {
      expect(
        _read('$_kotlin/AppEngine.kt'),
        contains('BackgroundLocationChannel(context).register(messenger)'),
      );
      final channel = _read('$_kotlin/BackgroundLocationChannel.kt');
      expect(channel, contains('"${backgroundLocationChannel.name}"'));
      for (final method in [
        BackgroundLocationMethod.start,
        BackgroundLocationMethod.stop,
      ]) {
        expect(channel, contains('"$method"'), reason: method);
      }
      expect(channel, contains('OngoingNotice.of(call)'));
    });

    test('D-043 the notice reaches the platform code by the same argument '
        'names', () {
      final notice = _read('$_kotlin/OngoingNotice.kt');
      for (final argument in _notice.arguments.keys) {
        expect(notice, contains('"$argument"'), reason: argument);
      }
    });

    test('ADR-13 the manifest declares the location service and its '
        'permission, and it starts again after a restart', () {
      final manifest = _read('android/app/src/main/AndroidManifest.xml');
      expect(
        manifest,
        contains('"android.permission.FOREGROUND_SERVICE_LOCATION"'),
      );
      expect(manifest, contains('android:name=".LocationService"'));
      expect(manifest, contains('android:foregroundServiceType="location"'));
      expect(
        _read('$_kotlin/LocationService.kt'),
        contains('ServiceInfo.FOREGROUND_SERVICE_TYPE_LOCATION'),
      );
      expect(
        _read('$_kotlin/BootReceiver.kt'),
        contains('start(context, LocationService::class.java)'),
      );
    });
  });
}
