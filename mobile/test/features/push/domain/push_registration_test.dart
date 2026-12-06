import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/features/push/domain/push_registration.dart';

import '../../../support/account_harness.dart';
import '../../../support/fake_auth_service.dart';
import '../../../support/fake_push_messaging.dart';
import '../../../support/recording_device_registration.dart';
import '../../../support/recording_logger.dart';

void main() {
  late FakePushMessaging messaging;
  late RecordingDeviceRegistration devices;
  late FakeAuthService auth;
  late RecordingLogger logger;
  late PushRegistration registration;

  setUp(() {
    messaging = FakePushMessaging();
    devices = RecordingDeviceRegistration();
    auth = FakeAuthService();
    logger = RecordingLogger();
    registration = PushRegistration(
      messaging: messaging,
      devices: devices,
      auth: auth,
      logger: logger,
    );
  });
  tearDown(() => messaging.close());

  Future<String> signIn() async {
    auth.addAccount(email: testEmail, password: testPassword);
    final user = await auth.signIn(email: testEmail, password: testPassword);
    return user.id;
  }

  group('PushRegistration (SI-2, API-03)', () {
    test('SI-2 registering gives the phone its push ID', () async {
      final pushIds = <String>[];
      registration.pushIds.listen(pushIds.add);

      await registration.register();

      expect(messaging.registerCalls, 1);
      expect(pushIds, [testPushId]);
    });

    test('SI-2 API-03 the push ID is sent for the signed-in user', () async {
      final userId = await signIn();

      await registration.send(testPushId);

      expect(devices.sent, [(userId: userId, pushId: testPushId)]);
    });

    test('SI-2 with no one signed in, the push ID is not sent', () async {
      await registration.send(testPushId);

      expect(devices.sent, isEmpty);
    });

    test('FR-44 a push ID the queue cannot keep is logged', () async {
      await signIn();
      devices.failNext();

      await registration.send(testPushId);

      expect(devices.sent, isEmpty);
      expect(logger.entries, [
        (LogLevel.error, 'Push ID not kept for the backend'),
      ]);
    });

    test('SI-2 unregistering stops pushes to the phone', () async {
      await registration.unregister();

      expect(messaging.unregisterCalls, 1);
    });
  });
}
