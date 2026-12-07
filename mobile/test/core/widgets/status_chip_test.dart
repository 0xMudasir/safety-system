import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/widgets/status_chip.dart';

import '../../support/themed_app.dart';

Color? _background(WidgetTester tester, String label) {
  final chip = tester.widget<Container>(
    find.ancestor(of: find.text(label), matching: find.byType(Container)).first,
  );
  return (chip.decoration! as ShapeDecoration).color;
}

void main() {
  group('Status chips (SRS 4.5)', () {
    testWidgets('SRS 4.5 a status shows an icon, a word and a colour '
        'together: green when fine, grey otherwise (D-027)', (tester) async {
      await pumpThemed(
        tester,
        const Column(
          children: [
            StatusChip(
              icon: TablerIcons.check,
              label: 'Active',
              tone: StatusTone.positive,
            ),
            StatusChip(icon: TablerIcons.clock, label: 'Pending'),
          ],
        ),
      );

      expect(find.byIcon(TablerIcons.check), findsOneWidget);
      expect(find.byIcon(TablerIcons.clock), findsOneWidget);
      expect(_background(tester, 'Active'), AppColors.safeTint);
      expect(
        tester.widget<Text>(find.text('Active')).style?.color,
        AppColors.safeText,
      );
      expect(_background(tester, 'Pending'), AppColors.subtle);
      expect(
        tester.widget<Text>(find.text('Pending')).style?.color,
        AppColors.textSecondary,
      );
      expect(
        tester.getSize(find.byType(StatusChip).first).height,
        AppSizes.chipHeight,
      );
    });

    testWidgets('UI-3 given less room than its word needs, the word wraps '
        'instead of overflowing', (tester) async {
      await pumpThemed(
        tester,
        const SizedBox(
          width: 80,
          child: Row(
            children: [
              Flexible(
                child: StatusChip(
                  icon: TablerIcons.refresh,
                  label: 'Retrying now',
                ),
              ),
            ],
          ),
        ),
        textScale: 2,
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(StatusChip)).width, 80);
      expect(
        tester.getSize(find.byType(StatusChip)).height,
        greaterThan(AppSizes.chipHeight),
      );
    });
  });
}
