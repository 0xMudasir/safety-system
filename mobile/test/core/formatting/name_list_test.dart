import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/formatting/name_list.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';

void main() {
  final english = lookupAppLocalizations(AppLanguage.english.locale);
  final urdu = lookupAppLocalizations(AppLanguage.urdu.locale);

  group('nameListOf (UI-6)', () {
    test('UI-6 one, two or more names read as one phrase', () {
      expect(nameListOf([], english), '');
      expect(nameListOf(['Ali'], english), 'Ali');
      expect(nameListOf(['Ali', 'Hina'], english), 'Ali and Hina');
      expect(
        nameListOf(['Ali', 'Hina', 'Sara'], english),
        'Ali, Hina and Sara',
      );
    });

    test('UI-6 in Urdu, with the Urdu comma and "and"', () {
      expect(nameListOf(['Ali', 'Hina', 'Sara'], urdu), 'Ali، Hina اور Sara');
    });
  });
}
