import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/formatting/phone_number.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/features/contacts/presentation/localized_invite_texts.dart';

void main() {
  group('The SMS invite (CI-6, CLAUDE.md §4.16)', () {
    const texts = LocalizedInviteTexts();

    test('CI-6 the invite names the inviter, says how to accept and holds the code', () {
      final text = texts.invite(
        language: AppLanguage.english,
        ownerName: 'Ayesha Khan',
        inviteCode: 'K7MP2XQ9',
      );

      expect(text, startsWith('Ayesha Khan wants you as a trusted contact'));
      expect(text, contains('Install PINGO, sign in'));
      expect(text, endsWith('enter the code K7MP2XQ9.'));
    });

    test('CLAUDE.md §4.16 the invite is written in the user\'s language', () {
      final text = texts.invite(
        language: AppLanguage.urdu,
        ownerName: 'Ayesha Khan',
        inviteCode: 'K7MP2XQ9',
      );

      expect(text, contains('قابلِ اعتماد رابطہ'));
      // Isolated, so a name in English letters doesn't turn the right-to-left
      // message around (UI-6).
      expect(text, startsWith('\u2068Ayesha Khan\u2069 '));
      expect(text, contains('K7MP2XQ9'));
    });
  });

  group('Phone numbers on screen (CLAUDE.md §4.13)', () {
    test('SCR-18 an E.164 number is spaced for reading', () {
      expect(readablePhoneNumber('+923007654321'), '+92 300 7654321');
    });

    test('SCR-18 a number that cannot be read is shown as it is', () {
      expect(readablePhoneNumber('12'), '12');
    });
  });
}
