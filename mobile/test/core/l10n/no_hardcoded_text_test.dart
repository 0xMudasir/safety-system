import 'package:flutter_test/flutter_test.dart';

import '../../support/widget_code.dart';

const _directives = ['import ', 'export ', 'part ', 'library '];
final _quote = RegExp('[\'"]');

/// Whether a line of code holds a string literal, directives aside. Texts
/// belong in the ARB files, so widget code needs no string literals at all.
bool _holdsText(String code) =>
    !_directives.any(code.startsWith) && _quote.hasMatch(code);

void main() {
  group('Texts come only from the localization files (UI-6)', () {
    test('UI-6 widget code holds no text of its own', () {
      expect(widgetCode(), isNotEmpty);
      expect(
        findInWidgetCode(_holdsText),
        isEmpty,
        reason: 'Move these texts to lib/core/l10n/arb.',
      );
    });

    test(
      'UI-6 the check finds text in code, and skips comments and imports',
      () {
        const source = '''
import 'package:flutter/material.dart';
/// A comment with 'quotes'.
/* A block comment
   with "quotes". */
Widget build() => const Text('Hello'); // a 'comment'
Widget title() => Text(context.l10n.appTitle);
Widget greeting() => Text("\${context.l10n.appTitle}!");
''';

        expect(linesWhere(source, _holdsText), [5, 7]);
      },
    );
  });
}
