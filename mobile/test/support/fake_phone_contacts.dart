import 'package:safetysystem/core/platform/phone_contacts.dart';

/// Stands in for the phone's contacts.
final class FakePhoneContacts implements PhoneContacts {
  FakePhoneContacts([List<PhoneContact>? contacts])
    : contacts = contacts ?? [...testPhoneContacts];

  final List<PhoneContact> contacts;

  /// While true, reading the contacts fails, as without the permission.
  bool unreadable = false;

  @override
  Future<List<PhoneContact>> all() async {
    if (unreadable) {
      throw StateError('The contacts permission is off.');
    }
    return contacts;
  }
}

/// People in the test phone's contacts, saved with local Pakistani numbers.
const testPhoneContacts = [
  PhoneContact(name: 'Amna Tariq', phoneNumber: '0301 2345678'),
  PhoneContact(name: 'Bilal Ahmed', phoneNumber: '0333 4567890'),
  PhoneContact(name: 'Fatima Noor', phoneNumber: '+92 321 9876543'),
];
