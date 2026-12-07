import 'package:flutter_contacts/flutter_contacts.dart';

/// One phone number of a person in the phone's contacts.
final class PhoneContact {
  const PhoneContact({required this.name, required this.phoneNumber});

  final String name;

  /// As saved on the phone: local, such as 0300 1234567, or international.
  final String phoneNumber;

  @override
  bool operator ==(Object other) =>
      other is PhoneContact &&
      other.name == name &&
      other.phoneNumber == phoneNumber;

  @override
  int get hashCode => Object.hash(name, phoneNumber);
}

/// The people in the phone's contacts, from which the user picks a trusted
/// contact (FR-52, UC-13 step 3).
abstract interface class PhoneContacts {
  /// One entry for each phone number, in the phone's order; a person with two
  /// numbers comes twice. People without a number are left out (FR-52).
  Future<List<PhoneContact>> all();
}

/// [PhoneContacts] over flutter_contacts (DECISIONS A3.9). The contacts
/// permission is given during onboarding (FR-50).
final class PluginPhoneContacts implements PhoneContacts {
  const PluginPhoneContacts();

  @override
  Future<List<PhoneContact>> all() async {
    final contacts = await FlutterContacts.getAll(
      properties: {ContactProperty.name, ContactProperty.phone},
    );
    return [
      for (final contact in contacts)
        for (final phone in contact.phones)
          if (phone.number.trim().isNotEmpty)
            PhoneContact(
              name: contact.displayName ?? '',
              phoneNumber: phone.number,
            ),
    ];
  }
}
