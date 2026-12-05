import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/widgets/app_navigation_bar.dart';

import '../../support/themed_app.dart';

const _englishLabels = ['Home', 'Journey', 'Contacts', 'Incidents', 'Settings'];

Future<void> _pumpBar(
  WidgetTester tester, {
  AppTab selected = AppTab.home,
  ValueChanged<AppTab>? onSelected,
  AppLanguage language = AppLanguage.english,
}) => pumpThemed(
  tester,
  AppNavigationBar(selected: selected, onSelected: onSelected ?? (_) {}),
  language: language,
);

double _x(WidgetTester tester, String label) =>
    tester.getCenter(find.text(label)).dx;

void main() {
  group('Bottom navigation (SRS 4.5)', () {
    testWidgets('SRS 4.5 five tabs, in order: Home, Journey, Contacts, '
        'Incidents and Settings', (tester) async {
      await _pumpBar(tester);

      final positions = [for (final label in _englishLabels) _x(tester, label)];
      expect(positions, orderedEquals([...positions]..sort()));
      expect(
        tester.getSize(find.byType(AppNavigationBar)).height,
        AppSizes.navigationBarHeight,
      );
    });

    testWidgets('SRS 4.5 the tab on screen is white on a pill; the others are '
        'grey', (tester) async {
      await _pumpBar(tester, selected: AppTab.contacts);

      expect(
        tester.widget<Text>(find.text('Contacts')).style?.color,
        AppColors.onInk,
      );
      expect(
        tester.widget<Text>(find.text('Home')).style?.color,
        AppColors.inactive,
      );
      final pills = tester
          .widgetList<Container>(find.byType(Container))
          .where((container) => container.decoration != null);
      expect(pills, hasLength(1));
    });

    testWidgets('UI-7 screen readers hear each tab as a button, and which one '
        'is on screen', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pumpBar(tester, selected: AppTab.journey);

      expect(
        tester.getSemantics(find.text('Journey')),
        isSemantics(label: 'Journey', isButton: true, isSelected: true),
      );
      expect(
        tester.getSemantics(find.text('Home')),
        isSemantics(label: 'Home', isButton: true, isSelected: false),
      );
      semantics.dispose();
    });

    testWidgets('SRS 4.5 tapping a tab opens it', (tester) async {
      AppTab? opened;
      await _pumpBar(tester, onSelected: (tab) => opened = tab);

      await tester.tap(find.text('Incidents'));
      expect(opened, AppTab.incidents);
    });

    testWidgets('UI-6 the tabs are in Urdu and run from right to left', (
      tester,
    ) async {
      await _pumpBar(tester, language: AppLanguage.urdu);

      expect(find.text('ہوم'), findsOneWidget);
      expect(_x(tester, 'ہوم'), greaterThan(_x(tester, 'ترتیبات')));
    });
  });
}
