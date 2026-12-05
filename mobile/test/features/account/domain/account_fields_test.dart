import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/features/account/domain/account_fields.dart';

void main() {
  group('account fields (FR-53, SCR-02 to SCR-06)', () {
    test('FR-53 an email address is required and must look like one', () {
      expect(checkEmail(''), FieldProblem.missing);
      expect(checkEmail('   '), FieldProblem.missing);
      expect(checkEmail('ayesha'), FieldProblem.invalidEmail);
      expect(checkEmail('ayesha@example'), FieldProblem.invalidEmail);
      expect(checkEmail('ayesha @example.com'), FieldProblem.invalidEmail);
      expect(checkEmail(' ayesha.khan@example.com '), isNull);
    });

    test('FR-53 E1 signing in only checks that a password was typed', () {
      expect(checkPassword(''), FieldProblem.missing);
      expect(checkPassword('a'), isNull);
    });

    test('FR-53 a new password has at least the minimum length', () {
      final shortest = 'a' * AppConstants.minimumPasswordLength;

      expect(checkNewPassword(''), FieldProblem.missing);
      expect(
        checkNewPassword(shortest.substring(1)),
        FieldProblem.passwordTooShort,
      );
      expect(checkNewPassword(shortest), isNull);
    });

    test('SCR-06 the full name is required and at most the maximum length', () {
      final longest = 'a' * AppConstants.maximumNameLength;

      expect(checkName(' '), FieldProblem.missing);
      expect(checkName('$longest a'), FieldProblem.nameTooLong);
      expect(checkName(' $longest '), isNull);
    });

    test('SCR-06 the phone number is required, in international format', () {
      expect(checkPhoneNumber(''), FieldProblem.missing);
      expect(checkPhoneNumber('03001234567'), FieldProblem.invalidPhoneNumber);
      expect(checkPhoneNumber('+0300123'), FieldProblem.invalidPhoneNumber);
      expect(checkPhoneNumber('+92 300 1234567'), isNull);
    });

    test('CLAUDE.md 4.13 a phone number is kept in E.164 form', () {
      expect(e164PhoneNumberOf('+92 300 1234567'), '+923001234567');
      expect(e164PhoneNumberOf('+92 (300) 123-45.67'), '+923001234567');
      expect(e164PhoneNumberOf('+1234567890123456'), isNull);
      expect(e164PhoneNumberOf('92 300 1234567'), isNull);
      expect(e164PhoneNumberOf('+92 300 12345x7'), isNull);
    });
  });
}
