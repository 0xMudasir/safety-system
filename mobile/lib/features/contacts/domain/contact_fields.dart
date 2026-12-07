import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/platform/phone_contacts.dart';
import 'package:safetysystem/features/contacts/domain/contact_failure.dart';

final _e164PhoneNumber = RegExp(AppConstants.e164PhoneNumberPattern);
final _inviteCode = RegExp(AppConstants.inviteCodePattern);
final _whitespace = RegExp(r'\s');
final _nonDigit = RegExp('[^0-9]');

/// A number from the phone's contacts in E.164 form, or null when it isn't a
/// phone number (FR-52, CLAUDE.md §4.13). A local number, such as
/// 0300 1234567, is read as one in the country of the user's own number
/// (DECISIONS A3.15). Only the length is checked: a number range newer than
/// the library's list must still work.
String? internationalNumberOf(
  String phoneNumber, {
  required String ownPhoneNumber,
}) {
  try {
    final ownCountry = PhoneNumber.parse(ownPhoneNumber).isoCode;
    final parsed = PhoneNumber.parse(phoneNumber, callerCountry: ownCountry);
    final international = parsed.international;
    return parsed.isValidLength() && _e164PhoneNumber.hasMatch(international)
        ? international
        : null;
  } on PhoneNumberException {
    return null;
  }
}

/// The name a contact is saved under: the phone's name for them, or their
/// number when the phone has none, cut to what the backend keeps (D-013).
String contactNameOf(String name, {required String phoneNumber}) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) {
    return phoneNumber;
  }
  return trimmed.length > AppConstants.maximumNameLength
      ? trimmed.substring(0, AppConstants.maximumNameLength).trim()
      : trimmed;
}

/// An invite code as typed from the SMS, without spaces and in capitals.
/// Throws [ContactFailure.invalidCode] when it can't be one (A5.10).
String inviteCodeOf(String typed) {
  final code = typed.replaceAll(_whitespace, '').toUpperCase();
  if (!_inviteCode.hasMatch(code)) {
    throw ContactFailure.invalidCode;
  }
  return code;
}

/// Whether [contact] matches the search on SCR-17: by name, ignoring case, or
/// by the digits of the number.
bool matchesSearch(PhoneContact contact, String search) {
  final text = search.trim().toLowerCase();
  if (text.isEmpty) {
    return true;
  }
  if (contact.name.toLowerCase().contains(text)) {
    return true;
  }
  final digits = _digitsOf(text);
  return digits.isNotEmpty && _digitsOf(contact.phoneNumber).contains(digits);
}

String _digitsOf(String text) => text.replaceAll(_nonDigit, '');
