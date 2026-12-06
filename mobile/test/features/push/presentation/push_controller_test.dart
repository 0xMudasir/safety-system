import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/features/account/account_providers.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';
import 'package:safetysystem/features/account/domain/auth_service.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';
import 'package:safetysystem/features/push/presentation/push_controller.dart';

import '../../../support/account_harness.dart';
import '../../../support/account_stage.dart';
import '../../../support/fake_push_messaging.dart';
import '../../../support/recording_device_registration.dart';
import '../../../support/recording_notifications.dart';

const _alert = {
  'event': 'emergency_alert',
  'incidentId': 'incident-1',
  'ownerName': 'Ayesha Khan',
  'latitude': '33.6844',
  'longitude': '73.0479',
  'accuracyMeters': '12',
};

void main() {
  late AccountHarness harness;
  late FakePushMessaging messaging;
  late RecordingDeviceRegistration devices;
  late RecordingNotifications notifications;
  late AuthUser user;
  ProviderContainer? container;

  setUp(() {
    harness = AccountHarness();
    messaging = FakePushMessaging();
    devices = RecordingDeviceRegistration();
    notifications = RecordingNotifications();
    user = harness.auth.addAccount(email: testEmail, password: testPassword);
    harness.backend.addProfile(user);
  });
  tearDown(() async {
    container?.dispose();
    container = null;
    await messaging.close();
    await harness.close();
  });

  /// The app's container, with the push controller running as in
  /// `bootstrap.dart`; [stage] starts the user there.
  ProviderContainer startApp({AccountStage? stage}) {
    final app = ProviderContainer(
      overrides: [
        ...harness.overrides,
        pushMessagingProvider.overrideWithValue(messaging),
        localNotificationsProvider.overrideWithValue(notifications),
        deviceRegistrationProvider.overrideWithValue(devices),
        if (stage != null) accountAt(stage),
      ],
    )..listen(pushProvider, (_, _) {});
    container = app;
    return app;
  }

  AccountController account() => container!.read(accountProvider.notifier);

  Future<void> signIn() async {
    await account().signIn(email: testEmail, password: testPassword);
    await pumpEventQueue();
  }

  group('PushController (SI-2, FR-22, CI-4)', () {
    test('SI-2 the phone registers when the user signs in, and its push ID '
        'is sent for them', () async {
      startApp();
      expect(messaging.registerCalls, 0);

      await signIn();

      expect(messaging.registerCalls, 1);
      expect(devices.sent, [(userId: user.id, pushId: testPushId)]);
    });

    test(
      'SI-2 at start-up, the phone of a signed-in user registers again',
      () async {
        await harness.auth.signIn(email: testEmail, password: testPassword);
        final app = startApp(stage: AccountStage.signedIn);

        await app.read(pushProvider.notifier).start();
        await pumpEventQueue();

        expect(messaging.registerCalls, 1);
        expect(devices.sent, [(userId: user.id, pushId: testPushId)]);
      },
    );

    test('SI-2 at start-up, a phone no one is signed in on does not '
        'register', () async {
      final app = startApp(stage: AccountStage.signedOut);

      await app.read(pushProvider.notifier).start();

      expect(messaging.registerCalls, 0);
    });

    test('SI-2 a new push ID from the push service is sent while the user is '
        'signed in', () async {
      startApp();
      await signIn();

      messaging.renew('installation-id-2');
      await pumpEventQueue();

      expect(devices.sent.last, (userId: user.id, pushId: 'installation-id-2'));
    });

    test('SI-2 a push ID given before the user finishes signing up is not '
        'sent', () async {
      startApp();
      await account().createAccount(
        email: 'new.user@example.com',
        password: testPassword,
      );
      await pumpEventQueue();

      messaging.renew('installation-id-2');
      await pumpEventQueue();

      expect(messaging.registerCalls, 0);
      expect(messaging.unregisterCalls, 0);
      expect(devices.sent, isEmpty);
    });

    test(
      'SI-2 signing out unregisters the phone, so it gets no alerts',
      () async {
        startApp();
        await signIn();

        await account().signOut();
        await pumpEventQueue();

        expect(messaging.unregisterCalls, 1);
      },
    );

    test(
      'FR-22 a push that arrives while the app is on screen is shown',
      () async {
        startApp();

        messaging.receive(_alert);
        await pumpEventQueue();

        expect(notifications.shown.single.title, 'Ayesha Khan needs help');
      },
    );
  });
}
