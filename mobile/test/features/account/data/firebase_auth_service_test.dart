import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/features/account/data/firebase_auth_service.dart';
import 'package:safetysystem/features/account/domain/account_failure.dart';

void main() {
  group('accountFailureOf (FR-53)', () {
    test('FR-53 E1 every "email and password don\'t match" code gives the '
        'same failure, so the message never says which was wrong', () {
      for (final code in [
        'invalid-credential',
        'INVALID_LOGIN_CREDENTIALS',
        'wrong-password',
        'user-not-found',
      ]) {
        expect(
          accountFailureOf(code),
          AccountFailure.wrongCredentials,
          reason: code,
        );
      }
    });

    test('FR-53 E3 no internet asks the user to connect and try again', () {
      expect(
        accountFailureOf('network-request-failed'),
        AccountFailure.noConnection,
      );
    });

    test('FR-53 the other sign-up and sign-in problems each have their own '
        'failure', () {
      expect(
        accountFailureOf('email-already-in-use'),
        AccountFailure.emailInUse,
      );
      expect(accountFailureOf('invalid-email'), AccountFailure.invalidEmail);
      expect(accountFailureOf('weak-password'), AccountFailure.weakPassword);
      expect(
        accountFailureOf('too-many-requests'),
        AccountFailure.tooManyAttempts,
      );
      expect(
        accountFailureOf('user-disabled'),
        AccountFailure.accountSuspended,
      );
    });

    test('FR-53 a code the app does not know is unexpected', () {
      expect(accountFailureOf('internal-error'), AccountFailure.unexpected);
    });
  });
}
