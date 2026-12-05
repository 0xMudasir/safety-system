import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';

/// The message names of a language's ARB file, metadata (`@...`) aside.
Set<String> _messageNames(AppLanguage language) {
  final file = File('lib/core/l10n/arb/app_${language.code}.arb');
  final entries = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
  return entries.keys.where((name) => !name.startsWith('@')).toSet();
}

void main() {
  group('Localization files (UI-6)', () {
    test('UI-6 every text exists in English and in Urdu', () {
      final english = _messageNames(AppLanguage.english);

      expect(english, isNotEmpty);
      expect(_messageNames(AppLanguage.urdu), english);
    });

    test('UI-6 the app offers exactly the languages it has texts for', () {
      expect(
        AppLocalizations.supportedLocales.map((locale) => locale.languageCode),
        unorderedEquals(AppLanguage.values.map((language) => language.code)),
      );
    });
  });
}
