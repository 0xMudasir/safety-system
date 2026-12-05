import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/widgets/app_header.dart';

import '../../support/themed_app.dart';

void main() {
  group('Header (SRS 4.5)', () {
    testWidgets('SRS 4.5 a main screen has a black header with its title and '
        'no back arrow', (tester) async {
      await pumpThemed(tester, const AppHeader(title: 'Settings'));

      expect(find.text('Settings'), findsOneWidget);
      expect(find.byType(IconButton), findsNothing);
      final background = tester.widget<ColoredBox>(
        find
            .descendant(
              of: find.byType(AppHeader),
              matching: find.byType(ColoredBox),
            )
            .first,
      );
      expect(background.color, AppColors.ink);
      expect(
        tester.getSize(find.byType(AppHeader)).height,
        AppSizes.headerHeight,
      );
    });

    testWidgets('SRS 4.5 a screen opened from another has a back arrow that '
        'goes back', (tester) async {
      var backs = 0;
      await pumpThemed(
        tester,
        AppHeader(title: 'Safety settings', onBack: () => backs++),
      );

      expect(find.byTooltip('Back'), findsOneWidget);
      await tester.tap(find.byIcon(TablerIcons.arrow_left));
      expect(backs, 1);
    });

    testWidgets('UI-6 the back arrow points right in Urdu', (tester) async {
      await pumpThemed(
        tester,
        AppHeader(title: 'ترتیبات', onBack: () {}),
        language: AppLanguage.urdu,
      );

      expect(find.byIcon(TablerIcons.arrow_right), findsOneWidget);
      expect(find.byIcon(TablerIcons.arrow_left), findsNothing);
    });

    testWidgets('UI-7 screen readers hear the title as a heading', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpThemed(tester, const AppHeader(title: 'Settings'));

      expect(
        tester.getSemantics(find.text('Settings')),
        isSemantics(label: 'Settings', isHeader: true),
      );
      semantics.dispose();
    });
  });
}
