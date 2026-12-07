import 'package:flutter/services.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/platform/phone_contacts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = MethodChannel('flutter_contacts');

  late List<MethodCall> calls;

  void phoneHas(List<Contact> contacts) =>
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return [for (final contact in contacts) contact.toJson()];
      });

  setUp(() => calls = []);
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  group('PluginPhoneContacts (FR-52, DECISIONS A3.9)', () {
    test('UC-13 step 3 gives one entry for each phone number', () async {
      phoneHas([
        const Contact(
          displayName: 'Bilal Ahmed',
          phones: [
            Phone(number: '0333 4567890'),
            Phone(number: '+92 42 1234567'),
          ],
        ),
        const Contact(
          displayName: 'Amna Tariq',
          phones: [Phone(number: '0301 2345678')],
        ),
      ]);

      expect(await const PluginPhoneContacts().all(), const [
        PhoneContact(name: 'Bilal Ahmed', phoneNumber: '0333 4567890'),
        PhoneContact(name: 'Bilal Ahmed', phoneNumber: '+92 42 1234567'),
        PhoneContact(name: 'Amna Tariq', phoneNumber: '0301 2345678'),
      ]);
    });

    test('FR-52 people without a phone number are left out', () async {
      phoneHas([
        const Contact(displayName: 'Saad Malik'),
        const Contact(
          displayName: 'Hina',
          phones: [Phone(number: '  ')],
        ),
      ]);

      expect(await const PluginPhoneContacts().all(), isEmpty);
    });

    test('FR-52 a person without a name has an empty name', () async {
      phoneHas([
        const Contact(phones: [Phone(number: '0301 2345678')]),
      ]);

      expect((await const PluginPhoneContacts().all()).single.name, isEmpty);
    });

    test('SEC-8 asks only for names and phone numbers', () async {
      phoneHas([]);

      await const PluginPhoneContacts().all();

      final properties =
          (calls.single.arguments as Map<Object?, Object?>)['properties'];
      expect(properties, unorderedEquals(['name', 'phone']));
    });
  });
}
