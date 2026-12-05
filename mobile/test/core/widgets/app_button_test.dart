import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/widgets/app_button.dart';

import '../../support/themed_app.dart';

Finder _button(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(AppButton));

BorderSide _borderOf(WidgetTester tester, String label) {
  final material = tester.widget<Material>(
    find.descendant(of: _button(label), matching: find.byType(Material)).first,
  );
  return (material.shape! as OutlinedBorder).side;
}

void main() {
  group('Buttons (UI-1, UI-2, UI-7)', () {
    testWidgets('UI-2 SRS 4.5 red is only for emergency actions and green '
        'only for "I\'m safe"; the rest are black or white', (tester) async {
      await pumpThemed(
        tester,
        Column(
          children: [
            AppButton(label: 'Sign in', onPressed: () {}),
            AppButton(
              kind: AppButtonKind.outline,
              label: 'Resend link',
              onPressed: () {},
            ),
            AppButton(
              kind: AppButtonKind.emergency,
              label: 'Hold to talk',
              onPressed: () {},
            ),
            AppButton(
              kind: AppButtonKind.safe,
              label: "I'm safe",
              onPressed: () {},
            ),
          ],
        ),
      );

      expect(materialColorOf(tester, _button('Sign in')), AppColors.ink);
      expect(
        materialColorOf(tester, _button('Resend link')),
        AppColors.background,
      );
      expect(_borderOf(tester, 'Resend link').color, AppColors.ink);
      expect(
        materialColorOf(tester, _button('Hold to talk')),
        const Color(0xFFDC2626),
      );
      expect(
        materialColorOf(tester, _button("I'm safe")),
        const Color(0xFF15803D),
      );
    });

    testWidgets('UI-1 a button shows its icon before its label and acts when '
        'tapped', (tester) async {
      var taps = 0;
      await pumpThemed(
        tester,
        AppButton(
          kind: AppButtonKind.emergency,
          icon: TablerIcons.microphone,
          label: 'Hold to talk',
          onPressed: () => taps++,
        ),
      );

      expect(
        tester.getCenter(find.byIcon(TablerIcons.microphone)).dx,
        lessThan(tester.getCenter(find.text('Hold to talk')).dx),
      );
      await tester.tap(find.text('Hold to talk'));
      expect(taps, 1);
    });

    testWidgets('UI-1 a button that cannot be used yet is grey and does '
        'nothing', (tester) async {
      await pumpThemed(
        tester,
        const AppButton(label: 'Continue', onPressed: null),
      );

      expect(materialColorOf(tester, _button('Continue')), AppColors.disabled);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).enabled,
        isFalse,
      );
    });

    testWidgets('UI-7 a regular button fills the width and is 52 high; a '
        'small one still has a full-size touch area', (tester) async {
      await pumpThemed(
        tester,
        Column(
          children: [
            AppButton(label: 'Sign in', onPressed: () {}),
            AppButton(
              size: AppButtonSize.small,
              label: 'Turn off',
              onPressed: () {},
            ),
          ],
        ),
      );

      final regular = tester.getSize(_button('Sign in'));
      expect(regular.height, AppSizes.buttonHeight);
      expect(regular.width, tester.getSize(find.byType(Column)).width);
      expect(
        tester.getSize(_button('Turn off')).height,
        greaterThanOrEqualTo(AppSizes.minTouchTarget),
      );
      expect(
        tester.getSize(_button('Turn off')).width,
        lessThan(regular.width),
      );
    });

    testWidgets("UI-7 a button grows with the phone's text size instead of "
        'clipping its label', (tester) async {
      await pumpThemed(
        tester,
        AppButton(label: 'Sign in', onPressed: () {}),
        textScale: 4,
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(_button('Sign in')).height,
        greaterThan(AppSizes.buttonHeight),
      );
    });
  });
}
