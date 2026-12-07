import 'package:phone_numbers_parser/phone_numbers_parser.dart';

/// An E.164 number spaced for reading, such as +92 300 7654321 (DECISIONS
/// A3.15); the number unchanged when it can't be read.
String readablePhoneNumber(String phoneNumber) {
  try {
    final parsed = PhoneNumber.parse(phoneNumber);
    return parsed.isValidLength() ? parsed.format() : phoneNumber;
  } on PhoneNumberException {
    return phoneNumber;
  }
}
