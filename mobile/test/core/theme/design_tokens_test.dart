import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_theme.dart';

import '../../support/widget_code.dart';

/// Colours and font sizes written into code instead of taken from the tokens.
final _hardcodedStyle = RegExp(r'\bColors?\s*[.(]|\bfontSize\s*:');

bool _holdsStyle(String code) => _hardcodedStyle.hasMatch(code);

void main() {
  group('Design tokens (UI-1, SRS 4.5)', () {
    test('UI-1 widget code takes colours and font sizes only from the '
        'design tokens', () {
      expect(
        findInWidgetCode(_holdsStyle),
        isEmpty,
        reason: 'Use AppColors and AppTextStyles from lib/core/theme.',
      );
    });

    test('UI-1 the check finds colours and font sizes in code', () {
      const source = '''
final a = Color(0xFF000000);
final b = Colors.red;
const c = TextStyle(fontSize: 12);
final d = AppColors.ink;
// Color(0xFF000000) in a comment
''';

      expect(linesWhere(source, _holdsStyle), [1, 2, 3]);
    });

    test("D-027 the text styles name no font, so the phone's own font is "
        'used', () {
      expect(
        File('lib/core/theme/app_text_styles.dart').readAsStringSync(),
        isNot(contains('fontFamily')),
      );
    });

    test('SRS 4.5 screens are white and the accent is jet black', () {
      final theme = buildAppTheme();

      expect(theme.scaffoldBackgroundColor, const Color(0xFFFFFFFF));
      expect(theme.colorScheme.surface, AppColors.background);
      expect(theme.colorScheme.primary, const Color(0xFF111111));
      expect(theme.colorScheme.onSurface, AppColors.ink);
    });

    test('D-027 field errors are black, never red', () {
      expect(buildAppTheme().colorScheme.error, AppColors.ink);
    });
  });
}
