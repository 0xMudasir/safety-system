import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/platform/phone_contacts.dart';
import 'package:safetysystem/features/contacts/domain/contact_failure.dart';
import 'package:safetysystem/features/contacts/domain/contact_fields.dart';

const _pakistan = '+923001234567';
const _unitedStates = '+15555215554';

void main() {
  group('Phone numbers from the phone\'s contacts (FR-52, A3.15)', () {
    test('CLAUDE.md §4.13 a local number is read in the country of the user\'s own number', () {
      expect(
        internationalNumberOf('0300 7654321', ownPhoneNumber: _pakistan),
        '+923007654321',
      );
      expect(
        internationalNumberOf('555-521-5556', ownPhoneNumber: _unitedStates),
        '+15555215556',
      );
    });

    test('CLAUDE.md §4.13 an international number keeps its own country', () {
      expect(
        internationalNumberOf('+1 555 521 5556', ownPhoneNumber: _pakistan),
        '+15555215556',
      );
      expect(
        internationalNumberOf(
          '+92 (333) 456-7890',
          ownPhoneNumber: _unitedStates,
        ),
        '+923334567890',
      );
    });

    test('FR-52 UC-13 E1 an entry that is not a phone number gives none', () {
      for (final number in [
        '',
        '12',
        'call me',
        '#31#',
        '0300 12345678901234',
      ]) {
        expect(
          internationalNumberOf(number, ownPhoneNumber: _pakistan),
          isNull,
          reason: number,
        );
      }
    });
  });

  group('Contact names (FR-52, D-013)', () {
    test('FR-52 the name is trimmed', () {
      expect(contactNameOf('  Hina ', phoneNumber: _pakistan), 'Hina');
    });

    test('FR-52 an entry without a name is named by its number', () {
      expect(contactNameOf('  ', phoneNumber: _pakistan), _pakistan);
    });

    test('D-013 a long name is cut to what the backend keeps', () {
      final name = contactNameOf('A' * 150, phoneNumber: _pakistan);

      expect(name, hasLength(AppConstants.maximumNameLength));
    });
  });

  group('Invite codes (A5.10)', () {
    test('A5.10 a typed code loses its spaces and becomes capitals', () {
      expect(inviteCodeOf(' k7mp 2xq9\n'), 'K7MP2XQ9');
    });

    test('A5.10 a code of the wrong length or with look-alikes is refused', () {
      for (final code in ['', 'K7MP2XQ', 'K7MP2XQ99', 'O7MP2XQ9', 'K1MP2XQ9']) {
        expect(
          () => inviteCodeOf(code),
          throwsA(ContactFailure.invalidCode),
          reason: code,
        );
      }
    });

    test('A5.10 the phone checks the same pattern as the backend', () {
      expect(
        AppConstants.inviteCodePattern,
        r'^[ABCDEFGHJKLMNPQRSTUVWXYZ23456789]{8}$',
      );
    });
  });

  group('Searching the phone\'s contacts on SCR-17 (FR-52)', () {
    const amna = PhoneContact(name: 'Amna Tariq', phoneNumber: '0301 2345678');

    test('SCR-17 an empty search shows everyone', () {
      expect(matchesSearch(amna, '  '), isTrue);
    });

    test('SCR-17 the name matches whatever its case', () {
      expect(matchesSearch(amna, 'TARIQ'), isTrue);
      expect(matchesSearch(amna, 'bilal'), isFalse);
    });

    test('SCR-17 the number matches by its digits', () {
      expect(matchesSearch(amna, '301-234'), isTrue);
      expect(matchesSearch(amna, '999'), isFalse);
    });
  });
}
