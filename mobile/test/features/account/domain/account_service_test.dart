import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/features/account/domain/account.dart';
import 'package:safetysystem/features/account/domain/account_failure.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';

import '../../../support/account_harness.dart';
import '../../../support/fake_account_backend.dart';

const _details = ProfileDetails(
  name: 'Ayesha Khan',
  phoneNumber: '+923001234567',
  language: AppLanguage.urdu,
);

void main() {
  late AccountHarness harness;

  setUp(() => harness = AccountHarness());
  tearDown(() => harness.close());

  group('AccountService (FR-53, UC-01)', () {
    test('UC-01 1a creating an account sends the verification link and asks '
        'to verify the email', () async {
      final stage = await harness.service.createAccount(
        email: testEmail,
        password: testPassword,
      );

      expect(stage, AccountStage.emailNotVerified);
      expect(harness.auth.verificationLinksSent, 1);
    });

    test('FR-53 E2 an account whose email is not verified is asked to verify '
        'it first', () async {
      harness.auth.addAccount(
        email: testEmail,
        password: testPassword,
        verified: false,
      );

      final stage = await harness.service.signIn(
        email: testEmail,
        password: testPassword,
      );

      expect(stage, AccountStage.emailNotVerified);
    });

    test(
      'FR-53 a verified account without a profile goes on to enter it',
      () async {
        harness.auth.addAccount(email: testEmail, password: testPassword);

        final stage = await harness.service.signIn(
          email: testEmail,
          password: testPassword,
        );

        expect(stage, AccountStage.profileMissing);
      },
    );

    test('FR-53 a returning user is signed in, and the account is kept on the '
        'phone (API-02)', () async {
      final user = harness.auth.addAccount(
        email: testEmail,
        password: testPassword,
      );
      harness.backend.addProfile(user);

      final stage = await harness.service.signIn(
        email: testEmail,
        password: testPassword,
      );

      expect(stage, AccountStage.signedIn);
      final row = await harness.database
          .select(harness.database.users)
          .getSingle();
      expect(row.id, user.id);
      expect(row.email, testEmail);
      expect(
        row.safetyCheckTimeoutSeconds,
        testPreferences.safetyCheckTimeoutSeconds,
      );
      expect(row.lowBatteryPercent, testPreferences.lowBatteryPercent);
    });

    test('FR-53 E1 a wrong email or password is refused with the same '
        'failure', () async {
      harness.auth.addAccount(email: testEmail, password: testPassword);

      await expectLater(
        harness.service.signIn(email: testEmail, password: 'wrong'),
        throwsA(AccountFailure.wrongCredentials),
      );
      await expectLater(
        harness.service.signIn(
          email: 'someone@example.com',
          password: testPassword,
        ),
        throwsA(AccountFailure.wrongCredentials),
      );
    });

    test('FR-53 E3 when the backend cannot be reached at sign-in, the user is '
        'told and stays signed out', () async {
      harness.auth.addAccount(email: testEmail, password: testPassword);
      harness.backend.failure = AccountFailure.noConnection;

      await expectLater(
        harness.service.signIn(email: testEmail, password: testPassword),
        throwsA(AccountFailure.noConnection),
      );
      expect(harness.auth.currentUser, isNull);
      expect(await harness.service.currentStage(), AccountStage.signedOut);
    });

    test('FR-53 E2 "I\'ve verified my email" before the link was opened is '
        'refused', () async {
      await harness.service.createAccount(
        email: testEmail,
        password: testPassword,
      );

      await expectLater(
        harness.service.confirmEmailVerified(),
        throwsA(AccountFailure.emailNotVerified),
      );
    });

    test('UC-01 1a once the link is opened, "I\'ve verified my email" moves on '
        'to the profile', () async {
      await harness.service.createAccount(
        email: testEmail,
        password: testPassword,
      );
      harness.auth.openVerificationLink(testEmail);

      expect(
        await harness.service.confirmEmailVerified(),
        AccountStage.profileMissing,
      );
    });

    test('API-03 saving the profile sends it with the phone\'s details, then '
        'the user is signed in', () async {
      final user = harness.auth.addAccount(
        email: testEmail,
        password: testPassword,
      );
      await harness.service.signIn(email: testEmail, password: testPassword);

      final stage = await harness.service.saveProfile(_details);

      expect(stage, AccountStage.signedIn);
      final saved = harness.backend.saved.single;
      expect(saved.details, same(_details));
      expect(saved.device, same(testDevice));
      expect(await harness.store.hasProfile(user.id), isTrue);
    });

    test('API-03 a profile that could not be saved leaves the user on the '
        'profile, to try again', () async {
      harness.auth.addAccount(email: testEmail, password: testPassword);
      await harness.service.signIn(email: testEmail, password: testPassword);
      harness.backend.failure = AccountFailure.noConnection;

      await expectLater(
        harness.service.saveProfile(_details),
        throwsA(AccountFailure.noConnection),
      );
      expect(await harness.service.currentStage(), AccountStage.profileMissing);
    });

    test('FR-53 a signed-in user stays signed in after a restart without the '
        'network', () async {
      final user = harness.auth.addAccount(
        email: testEmail,
        password: testPassword,
      );
      harness.backend.addProfile(user);
      await harness.service.signIn(email: testEmail, password: testPassword);
      harness.backend.failure = AccountFailure.noConnection;
      harness.auth.restoreSignIn(testEmail);

      expect(await harness.service.currentStage(), AccountStage.signedIn);
    });

    test(
      'FR-53 the stage at start-up follows the sign-in kept on the phone',
      () async {
        expect(await harness.service.currentStage(), AccountStage.signedOut);

        harness.auth.addAccount(
          email: testEmail,
          password: testPassword,
          verified: false,
        );
        harness.auth.restoreSignIn(testEmail);
        expect(
          await harness.service.currentStage(),
          AccountStage.emailNotVerified,
        );

        harness.auth.openVerificationLink(testEmail);
        harness.auth.restoreSignIn(testEmail);
        expect(
          await harness.service.currentStage(),
          AccountStage.profileMissing,
        );
      },
    );

    test('UC-01 2a a password reset is sent for the address entered', () async {
      await harness.service.sendPasswordReset(testEmail);

      expect(harness.auth.passwordResets, [testEmail]);
    });

    test('FR-53 signing out returns to the start', () async {
      harness.auth.addAccount(email: testEmail, password: testPassword);
      await harness.service.signIn(email: testEmail, password: testPassword);

      expect(await harness.service.signOut(), AccountStage.signedOut);
      expect(harness.auth.currentUser, isNull);
    });
  });
}
