import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Widget code: the app itself, every feature's screens and the shared widgets.
const _widgetFiles = ['lib/app.dart'];
const _widgetFolders = ['/presentation/', 'lib/core/widgets/'];

const _directives = ['import ', 'export ', 'part ', 'library '];
final _blockComment = RegExp(r'/\*[\s\S]*?\*/');
final _quote = RegExp('[\'"]');

List<File> _widgetCode() {
  final files = Directory('lib').listSync(recursive: true).whereType<File>();
  return files.where((file) {
    final path = file.path.replaceAll(r'\', '/');
    return path.endsWith('.dart') &&
        (_widgetFiles.contains(path) || _widgetFolders.any(path.contains));
  }).toList();
}

/// The numbers (from 1) of the lines of [source] that hold a string literal,
/// comments and directives aside. Texts belong in the ARB files, so widget code
/// needs no string literals at all.
List<int> _linesWithText(String source) {
  final withoutBlockComments = source.replaceAllMapped(
    _blockComment,
    (comment) => '\n' * '\n'.allMatches(comment[0]!).length,
  );
  final lines = withoutBlockComments.split('\n');
  return [
    for (var index = 0; index < lines.length; index++)
      if (_holdsText(lines[index])) index + 1,
  ];
}

bool _holdsText(String line) {
  final code = line.split('//').first.trim();
  if (_directives.any(code.startsWith)) {
    return false;
  }
  return _quote.hasMatch(code);
}

void main() {
  group('Texts come only from the localization files (UI-6)', () {
    test('UI-6 widget code holds no text of its own', () {
      final files = _widgetCode();
      final found = [
        for (final file in files)
          for (final line in _linesWithText(file.readAsStringSync()))
            '${file.path}:$line',
      ];

      expect(files, isNotEmpty);
      expect(found, isEmpty, reason: 'Move these texts to lib/core/l10n/arb.');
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

        expect(_linesWithText(source), [5, 7]);
      },
    );
  });
}
