import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/routing/app_route.dart';
import 'package:safetysystem/core/widgets/app_card.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/icon_tile.dart';
import 'package:safetysystem/core/widgets/screen_body.dart';

/// SCR-26 Settings, the main screen of the Settings tab. It opens SCR-27
/// Safety settings (SRS 4.5).
// TODO(P2): the profile card, Privacy, Profile backup, Language and Sign out.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppHeader(title: l10n.tabSettings),
      body: ScreenBody(
        content: [
          AppListCard(
            rows: [
              AppListRow(
                leading: const IconTile(icon: TablerIcons.shield),
                title: l10n.settingsSafety,
                subtitle: l10n.settingsSafetyDetail,
                trailing: const RowChevron(),
                onTap: () => context.push(AppRoute.safetySettings.path),
              ),
            ],
          ),
        ],
        actions: const [],
      ),
    );
  }
}
