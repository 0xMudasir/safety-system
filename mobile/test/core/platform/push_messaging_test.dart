import 'dart:async';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/platform/push_messaging.dart';

import '../../support/recording_logger.dart';

/// Stands in for `FirebaseMessaging`: registering fails with [failure] when
/// one is set.
final class _Messaging implements FirebaseMessaging {
  final _registered = StreamController<String>.broadcast(sync: true);
  Exception? failure;
  int registerCalls = 0;
  int unregisterCalls = 0;

  @override
  Future<void> register({
    String? vapidKey,
    String? serviceWorkerScriptPath,
  }) async {
    registerCalls++;
    final failure = this.failure;
    if (failure != null) {
      throw failure;
    }
    _registered.add('installation-id-1');
  }

  @override
  Future<void> unregister() async {
    unregisterCalls++;
    final failure = this.failure;
    if (failure != null) {
      throw failure;
    }
  }

  @override
  Stream<String> get onRegistered => _registered.stream;

  @override
  Object? noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

void main() {
  late _Messaging messaging;
  late RecordingLogger logger;
  late FirebasePushMessaging push;

  setUp(() {
    messaging = _Messaging();
    logger = RecordingLogger();
    push = FirebasePushMessaging(logger: logger, messaging: messaging);
  });

  group('FirebasePushMessaging (SI-2)', () {
    test('SI-2 registering gives the Firebase installation ID', () async {
      final pushIds = <String>[];
      push.registrations.listen(pushIds.add);

      expect(await push.register(), isTrue);

      expect(pushIds, ['installation-id-1']);
    });

    test(
      'SI-2 a phone that cannot register now says so, and it is logged',
      () async {
        messaging.failure = PlatformException(code: 'SERVICE_NOT_AVAILABLE');

        expect(await push.register(), isFalse);

        expect(logger.entries, [(LogLevel.error, 'Push registration failed')]);
      },
    );

    test('SI-2 unregistering stops pushes; a failure is logged', () async {
      await push.unregister();
      messaging.failure = PlatformException(code: 'SERVICE_NOT_AVAILABLE');
      await push.unregister();

      expect(messaging.unregisterCalls, 2);
      expect(logger.entries, [(LogLevel.error, 'Push unregistration failed')]);
    });
  });

  group('pushDataOf (CI-4, D-016)', () {
    test('CI-4 reads the push data as text', () {
      final data = pushDataOf(
        const RemoteMessage(
          data: {
            'event': 'emergency_alert',
            'incidentId': 'incident-1',
            'ownerName': 'Ayesha Khan',
            'accuracyMeters': 12,
          },
        ),
      );

      expect(data, {
        'event': 'emergency_alert',
        'incidentId': 'incident-1',
        'ownerName': 'Ayesha Khan',
        'accuracyMeters': '12',
      });
    });
  });

  group('Platform setup (SI-2, D-030)', () {
    test('SI-2 Android and iOS let the app register by its installation ID, '
        'which Firebase refuses otherwise', () {
      final manifest = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync();
      final infoPlist = File('ios/Runner/Info.plist').readAsStringSync();

      expect(
        manifest,
        matches(
          RegExp(
            r'android:name="firebase_messaging_installation_id_enabled"\s*'
            r'android:value="true"',
          ),
        ),
      );
      expect(
        infoPlist,
        matches(
          RegExp(
            r'<key>FirebaseMessagingInstallationIdEnabled</key>\s*<true/>',
          ),
        ),
      );
    });
  });
}
