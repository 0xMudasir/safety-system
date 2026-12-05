import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/widgets/initials_avatar.dart';

import '../../support/themed_app.dart';

void main() {
  group('Initials avatar (UI-1)', () {
    testWidgets('SCR-06 the profile avatar shows the initials once a name is '
        'typed, and a person icon before', (tester) async {
      await pumpThemed(
        tester,
        const InitialsAvatar(name: '', size: AvatarSize.profile),
      );

      expect(
        tester.getSize(find.byType(InitialsAvatar)),
        const Size.square(AppSizes.profileAvatar),
      );
      final icon = tester.widget<Icon>(find.byIcon(TablerIcons.user));
      expect(icon.color, AppColors.onInk);

      await pumpThemed(
        tester,
        const InitialsAvatar(name: 'Ayesha Khan', size: AvatarSize.profile),
      );

      expect(find.byIcon(TablerIcons.user), findsNothing);
      expect(find.text('AK'), findsOneWidget);
    });
  });
}
