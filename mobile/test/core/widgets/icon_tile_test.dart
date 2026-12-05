import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/widgets/icon_tile.dart';

import '../../support/themed_app.dart';

void main() {
  group('Icon tile (UI-1)', () {
    testWidgets('SCR-03 the hero tile shows a large icon at the top of a '
        'screen', (tester) async {
      await pumpThemed(
        tester,
        const IconTile(icon: TablerIcons.mail_check, size: IconTileSize.hero),
      );

      expect(
        tester.getSize(find.byType(IconTile)),
        const Size.square(AppSizes.dialogIconTile),
      );
      expect(
        tester.widget<Icon>(find.byIcon(TablerIcons.mail_check)).size,
        AppSizes.heroIcon,
      );
    });
  });
}
