import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/prompt_link.dart';

import '../../support/themed_app.dart';

void main() {
  group('Prompt link (UI-1, UI-7)', () {
    testWidgets('UI-7 the whole line is one button with a full-size touch '
        'area, read as one label', (tester) async {
      final semantics = tester.ensureSemantics();
      var taps = 0;
      await pumpThemed(
        tester,
        PromptLink(
          prompt: 'New here?',
          link: 'Create account',
          onPressed: () => taps++,
        ),
      );

      expect(
        tester.getSize(find.byType(PromptLink)).height,
        greaterThanOrEqualTo(AppSizes.minTouchTarget),
      );
      expect(
        tester.getSemantics(find.byType(PromptLink)),
        isSemantics(
          label: 'New here? Create account',
          isButton: true,
          hasTapAction: true,
        ),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      await tester.tap(find.byType(PromptLink));
      expect(taps, 1);
      semantics.dispose();
    });

    testWidgets('UI-1 the link stands out from its question', (tester) async {
      await pumpThemed(
        tester,
        PromptLink(
          prompt: 'New here?',
          link: 'Create account',
          onPressed: () {},
        ),
      );

      final text = tester.widget<Text>(find.text('New here? Create account'));
      final spans = (text.textSpan! as TextSpan).children!.cast<TextSpan>();
      expect((text.textSpan! as TextSpan).style, AppTextStyles.linkPrompt);
      expect(spans[1].text, 'Create account');
      expect(spans[1].style, AppTextStyles.link);
    });
  });
}
