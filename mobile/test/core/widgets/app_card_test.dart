import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/widgets/app_card.dart';
import 'package:safetysystem/core/widgets/app_radio.dart';
import 'package:safetysystem/core/widgets/app_switch.dart';
import 'package:safetysystem/core/widgets/icon_tile.dart';
import 'package:safetysystem/core/widgets/initials_avatar.dart';

import '../../support/themed_app.dart';

void main() {
  group('Cards and rows (UI-1, UI-7)', () {
    testWidgets('UI-1 a card is white with a thin grey border, and its rows '
        'are separated by lines', (tester) async {
      await pumpThemed(
        tester,
        const AppListCard(
          rows: [
            AppListRow(title: 'Safety settings'),
            AppListRow(title: 'Privacy'),
            AppListRow(title: 'Language'),
          ],
        ),
      );

      expect(find.byType(Divider), findsNWidgets(2));
      final card = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(AppCard),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(card.color, AppColors.background);
      expect(
        (card.shape! as RoundedRectangleBorder).side.color,
        AppColors.border,
      );
    });

    testWidgets('UI-1 a card can have the smaller corners of SCR-07', (
      tester,
    ) async {
      await pumpThemed(
        tester,
        const AppCard(radius: AppRadii.accessCard, child: Text('Contacts')),
      );

      final card = tester.widget<Material>(
        find.descendant(
          of: find.byType(AppCard),
          matching: find.byType(Material),
        ),
      );
      expect(
        (card.shape! as RoundedRectangleBorder).borderRadius,
        const BorderRadius.all(Radius.circular(AppRadii.accessCard)),
      );
    });

    testWidgets('UI-1 a row shows its start, title, line under it and end, '
        'and opens what it leads to when tapped', (tester) async {
      var taps = 0;
      await pumpThemed(
        tester,
        AppListCard(
          rows: [
            AppListRow(
              leading: const IconTile(icon: TablerIcons.shield),
              title: 'Safety settings',
              subtitle: 'Safety check, journey, battery',
              trailing: const RowChevron(),
              onTap: () => taps++,
            ),
          ],
        ),
      );

      expect(find.byIcon(TablerIcons.shield), findsOneWidget);
      expect(find.text('Safety check, journey, battery'), findsOneWidget);
      expect(find.byIcon(TablerIcons.chevron_right), findsOneWidget);
      await tester.tap(find.text('Safety settings'));
      expect(taps, 1);
    });

    testWidgets('UI-6 the chevron points left in Urdu', (tester) async {
      await pumpThemed(
        tester,
        const AppListCard(
          rows: [AppListRow(title: 'زبان', trailing: RowChevron())],
        ),
        language: AppLanguage.urdu,
      );

      expect(find.byIcon(TablerIcons.chevron_left), findsOneWidget);
    });

    testWidgets('UI-7 screen readers hear a row with a switch as one item: '
        'its title and whether it is on', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpThemed(
        tester,
        AppListCard(
          rows: [
            AppListRow(
              title: 'Power-button SOS',
              trailing: AppSwitch(value: true, onChanged: (_) {}),
            ),
          ],
        ),
      );

      expect(
        tester.getSemantics(find.byType(AppListRow)),
        isSemantics(
          label: 'Power-button SOS',
          hasToggledState: true,
          isToggled: true,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('UI-7 screen readers hear a row with a radio button as one '
        'choice of a group, and whether it is chosen', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpThemed(
        tester,
        AppListCard(
          rows: [
            AppListRow(
              title: 'English',
              trailing: const AppRadio(selected: true),
              onTap: () {},
            ),
          ],
        ),
      );

      expect(
        tester.getSemantics(find.byType(AppListRow)),
        isSemantics(
          label: 'English',
          hasCheckedState: true,
          isChecked: true,
          isInMutuallyExclusiveGroup: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets("UI-7 screen readers skip an avatar: the person's name is "
        'next to it', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpThemed(
        tester,
        const AppListCard(
          rows: [
            AppListRow(
              leading: InitialsAvatar(name: 'Ayesha Khan'),
              title: 'Ayesha Khan',
            ),
          ],
        ),
      );

      expect(find.text('AK'), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(AppListRow)),
        isSemantics(label: 'Ayesha Khan'),
      );
      semantics.dispose();
    });
  });
}
