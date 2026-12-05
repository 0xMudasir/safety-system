import 'package:safetysystem/core/constants.dart';

/// What is wrong with a value typed on an account screen. The screen shows a
/// message for it under the field.
enum FieldProblem {
  missing,
  invalidEmail,
  passwordTooShort,
  nameTooLong,
  invalidPhoneNumber,
}

final _emailAddress = RegExp(AppConstants.emailAddressPattern);
final _e164PhoneNumber = RegExp(AppConstants.e164PhoneNumberPattern);

/// What people put between the digits of a phone number.
final _phoneNumberSeparators = RegExp(r'[\s\-().]');

/// An email address (FR-53).
FieldProblem? checkEmail(String value) {
  final email = value.trim();
  if (email.isEmpty) {
    return FieldProblem.missing;
  }
  return _emailAddress.hasMatch(email) ? null : FieldProblem.invalidEmail;
}

/// The password of an existing account: only that there is one, so nothing
/// hints at what the password is (FR-53).
FieldProblem? checkPassword(String value) =>
    value.isEmpty ? FieldProblem.missing : null;

/// The password for a new account.
FieldProblem? checkNewPassword(String value) {
  if (value.isEmpty) {
    return FieldProblem.missing;
  }
  return value.length < AppConstants.minimumPasswordLength
      ? FieldProblem.passwordTooShort
      : null;
}

/// The full name on SCR-06 Profile.
FieldProblem? checkName(String value) {
  final name = value.trim();
  if (name.isEmpty) {
    return FieldProblem.missing;
  }
  return name.length > AppConstants.maximumNameLength
      ? FieldProblem.nameTooLong
      : null;
}

/// The phone number on SCR-06 Profile, in international format (SRS 5.4).
FieldProblem? checkPhoneNumber(String value) {
  if (value.trim().isEmpty) {
    return FieldProblem.missing;
  }
  return e164PhoneNumberOf(value) == null
      ? FieldProblem.invalidPhoneNumber
      : null;
}

/// [value] in E.164 form, such as +923001234567, without the spaces, dashes,
/// brackets and dots people type; null when it isn't an international number
/// (CLAUDE.md §4.13).
String? e164PhoneNumberOf(String value) {
  final phoneNumber = value.replaceAll(_phoneNumberSeparators, '');
  return _e164PhoneNumber.hasMatch(phoneNumber) ? phoneNumber : null;
}
