import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/emphasis_text.dart';

import '../../support/themed_app.dart';

List<TextSpan> _spansOf(WidgetTester tester) =>
    (tester.widget<Text>(find.byType(Text)).textSpan! as TextSpan).children!
        .cast<TextSpan>();

void main() {
  group('Emphasis text (UI-1, UI-6)', () {
    testWidgets('UI-6 picks out the part wherever the translation puts it', (
      tester,
    ) async {
      await pumpThemed(
        tester,
        const EmphasisText(
          text: 'ہم نے ayesha@example.com پر لنک بھیجا ہے',
          emphasis: 'ayesha@example.com',
          style: AppTextStyles.intro,
          emphasisStyle: AppTextStyles.introEmphasis,
        ),
      );

      final spans = _spansOf(tester);
      expect(spans.map((span) => span.text), [
        'ہم نے ',
        'ayesha@example.com',
        ' پر لنک بھیجا ہے',
      ]);
      expect(spans[1].style, AppTextStyles.introEmphasis);
      expect(spans[0].style, isNull);
    });

    testWidgets('UI-1 picks out the last time the part appears, where a link '
        'follows its question', (tester) async {
      await pumpThemed(
        tester,
        const EmphasisText(
          text: 'Sign in? Sign in',
          emphasis: 'Sign in',
          style: AppTextStyles.linkPrompt,
          emphasisStyle: AppTextStyles.link,
        ),
      );

      expect(_spansOf(tester).map((span) => span.text), [
        'Sign in? ',
        'Sign in',
        '',
      ]);
    });

    testWidgets('UI-1 shows the text plainly when the part is not in it', (
      tester,
    ) async {
      await pumpThemed(
        tester,
        const EmphasisText(
          text: 'We sent you a link.',
          emphasis: 'ayesha@example.com',
          style: AppTextStyles.intro,
          emphasisStyle: AppTextStyles.introEmphasis,
        ),
      );

      final text = tester.widget<Text>(find.byType(Text));
      expect(text.data, 'We sent you a link.');
      expect(text.style, AppTextStyles.intro);
    });
  });
}
