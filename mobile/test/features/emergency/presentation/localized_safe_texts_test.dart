import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/features/emergency/presentation/localized_safe_texts.dart';

void main() {
  group('The "is safe" SMS (FR-1, CLAUDE.md §4.16)', () {
    const texts = LocalizedSafeTexts();

    test('FR-1 it names the person and says they ended their emergency', () {
      expect(
        texts.userSafe(language: AppLanguage.english, userName: 'Sara Owner'),
        'Sara Owner is safe. They ended their emergency on PINGO.',
      );
    });

    test("UI-6 in Urdu, the user's language, the name, even in English "
        'letters, does not turn the message around', () {
      expect(
        texts.userSafe(language: AppLanguage.urdu, userName: 'Sara Owner'),
        '\u2068Sara Owner\u2069 محفوظ ہیں۔ انہوں نے PINGO پر اپنی ایمرجنسی ختم '
        'کر دی ہے۔',
      );
    });
  });
}
