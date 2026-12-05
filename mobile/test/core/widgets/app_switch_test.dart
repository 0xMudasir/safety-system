import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/widgets/app_radio.dart';
import 'package:safetysystem/core/widgets/app_switch.dart';

import '../../support/themed_app.dart';

AnimatedContainer _track(WidgetTester tester) =>
    tester.widget<AnimatedContainer>(find.byType(AnimatedContainer));

ShapeDecoration _ring(WidgetTester tester) =>
    tester
            .widget<Container>(
              find
                  .descendant(
                    of: find.byType(AppRadio),
                    matching: find.byType(Container),
                  )
                  .first,
            )
            .decoration!
        as ShapeDecoration;

final _dot = find.byWidgetPredicate(
  (widget) => widget is SizedBox && widget.width == AppSizes.radioDot,
);

void main() {
  group('Switch and radio button (UI-1, UI-7)', () {
    testWidgets('UI-1 a switch that is on is black with the knob at the end, '
        'and a tap turns it off', (tester) async {
      bool? changedTo;
      await pumpThemed(
        tester,
        AppSwitch(value: true, onChanged: (value) => changedTo = value),
      );

      expect(
        (_track(tester).decoration! as ShapeDecoration).color,
        AppColors.ink,
      );
      expect(_track(tester).alignment, AlignmentDirectional.centerEnd);

      await tester.tap(find.byType(AppSwitch));
      expect(changedTo, isFalse);
    });

    testWidgets(
      'UI-1 a switch that is off is grey with the knob at the start',
      (tester) async {
        await pumpThemed(tester, AppSwitch(value: false, onChanged: (_) {}));

        expect(
          (_track(tester).decoration! as ShapeDecoration).color,
          AppColors.inactive,
        );
        expect(_track(tester).alignment, AlignmentDirectional.centerStart);
      },
    );

    testWidgets('UI-7 a switch has a full-size touch area', (tester) async {
      await pumpThemed(tester, AppSwitch(value: true, onChanged: (_) {}));

      expect(
        tester.getSize(find.byType(AppSwitch)),
        const Size.square(AppSizes.minTouchTarget),
      );
    });

    testWidgets('UI-1 a chosen radio button is a black ring with a dot; the '
        'others are grey rings', (tester) async {
      await pumpThemed(tester, const AppRadio(selected: true));
      expect((_ring(tester).shape as CircleBorder).side.color, AppColors.ink);
      expect(_dot, findsOneWidget);

      await pumpThemed(tester, const AppRadio(selected: false));
      expect(
        (_ring(tester).shape as CircleBorder).side.color,
        AppColors.inactive,
      );
      expect(_dot, findsNothing);
    });
  });
}
