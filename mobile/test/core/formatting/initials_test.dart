import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/formatting/initials.dart';

void main() {
  group('Initials for avatars (UI-1)', () {
    test('UI-1 takes the first letter of the first two words, in capitals', () {
      expect(initialsOf('Ayesha Khan'), 'AK');
      expect(initialsOf('ayesha bibi khan'), 'AB');
    });

    test('UI-1 a one-word name gives one letter', () {
      expect(initialsOf('Ali'), 'A');
    });

    test('UI-1 extra spaces are ignored, and a blank name gives none', () {
      expect(initialsOf('  Hina   Ahmed '), 'HA');
      expect(initialsOf('   '), isEmpty);
    });

    test('UI-6 works for Urdu names', () {
      expect(initialsOf('عائشہ خان'), 'عخ');
    });
  });
}
