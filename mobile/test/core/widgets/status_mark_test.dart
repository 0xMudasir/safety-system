import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/widgets/status_mark.dart';

import '../../support/themed_app.dart';

BoxDecoration _circleOf(WidgetTester tester) =>
    tester.widget<Container>(find.byType(Container)).decoration!
        as BoxDecoration;

void main() {
  group('Status mark (UI-1, UI-2, UI-7)', () {
    testWidgets('UI-2 a done item is a white check on green', (tester) async {
      await pumpThemed(tester, const StatusMark(done: true, label: 'Done'));

      expect(_circleOf(tester).color, AppColors.safe);
      expect(_circleOf(tester).shape, BoxShape.circle);
      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.icon, TablerIcons.check);
      expect(icon.size, AppSizes.doneMarkIcon);
      expect(icon.color, AppColors.onInk);
      expect(tester.getSize(find.byType(StatusMark)), const Size.square(26));
    });

    testWidgets('UI-1 an item that is off is a white cross on grey', (
      tester,
    ) async {
      await pumpThemed(tester, const StatusMark(done: false, label: 'Off'));

      expect(_circleOf(tester).color, AppColors.offMark);
      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.icon, TablerIcons.x);
      expect(icon.size, AppSizes.offMarkIcon);
    });

    testWidgets('UI-7 screen readers read whether the item is done', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpThemed(tester, const StatusMark(done: true, label: 'Done'));

      expect(find.bySemanticsLabel('Done'), findsOneWidget);
      semantics.dispose();
    });
  });
}
