import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/di/sync_providers.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';

import '../../../support/account_harness.dart';

void main() {
  late AccountHarness harness;
  late ProviderContainer container;

  setUp(() {
    harness = AccountHarness();
    container = ProviderContainer(overrides: harness.overrides);
  });
  tearDown(() async {
    container.dispose();
    await harness.close();
  });

  AccountController controller() => container.read(accountProvider.notifier);

  group('AccountController (FR-53, UC-01)', () {
    test(
      'FR-53 starts signed out until the kept sign-in is restored',
      () async {
        final user = harness.auth.addAccount(
          email: testEmail,
          password: testPassword,
        );
        harness.backend.addProfile(user);
        await harness.service.signIn(email: testEmail, password: testPassword);

        expect(container.read(accountProvider), AccountStage.signedOut);

        await controller().restore();

        expect(container.read(accountProvider), AccountStage.signedIn);
        expect(controller().email, testEmail);
      },
    );

    test(
      'FR-53 returns to the start when Firebase signs the user out',
      () async {
        final user = harness.auth.addAccount(
          email: testEmail,
          password: testPassword,
        );
        harness.backend.addProfile(user);
        await controller().signIn(email: testEmail, password: testPassword);
        await controller().restore();
        expect(container.read(accountProvider), AccountStage.signedIn);

        harness.auth.signOutRemotely();
        await pumpEventQueue();

        expect(container.read(accountProvider), AccountStage.signedOut);
      },
    );

    test('UC-01 1a each step moves the user to its next stage', () async {
      await controller().createAccount(
        email: testEmail,
        password: testPassword,
      );
      expect(container.read(accountProvider), AccountStage.emailNotVerified);

      harness.auth.openVerificationLink(testEmail);
      await controller().confirmEmailVerified();
      expect(container.read(accountProvider), AccountStage.profileMissing);

      await controller().signOut();
      expect(container.read(accountProvider), AccountStage.signedOut);
    });

    test(
      'SEC-1 requests to the backend carry the signed-in user\'s token',
      () async {
        final user = harness.auth.addAccount(
          email: testEmail,
          password: testPassword,
        );
        final tokens = container.read(idTokenSourceProvider);

        expect(await tokens.idToken(), isNull);

        await harness.auth.signIn(email: testEmail, password: testPassword);

        expect(await tokens.idToken(), 'token-of-${user.id}');
      },
    );
  });
}
