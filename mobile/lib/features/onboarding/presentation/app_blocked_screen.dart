import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_card.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/icon_tile.dart';
import 'package:safetysystem/core/widgets/screen_body.dart';
import 'package:safetysystem/core/widgets/screen_heading.dart';
import 'package:safetysystem/core/widgets/status_mark.dart';
import 'package:safetysystem/features/onboarding/presentation/access_controller.dart';
import 'package:safetysystem/features/onboarding/presentation/access_texts.dart';

/// SCR-08 App blocked: an item was turned off in the phone's settings after
/// onboarding (FR-55, UC-14 E1). It names the first missing item, says why
/// the app needs it, and opens the phone's settings to fix it (USE-6). Back
/// in the app, the check runs again, and the app opens once all are done.
class AppBlockedScreen extends ConsumerWidget {
  const AppBlockedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final missing = ref.watch(accessProvider)?.missing ?? const [];
    if (missing.isEmpty) {
      return const SizedBox.shrink();
    }
    final access = missing.first;
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppHeader(title: l10n.appBlockedTitle),
      body: ScreenBody(
        content: [
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: IconTile(icon: TablerIcons.lock, size: IconTileSize.hero),
          ),
          const SizedBox(height: AppSpacing.stack),
          ScreenHeading(access.offHeading(l10n)),
          const SizedBox(height: AppSpacing.stack),
          Text(
            access.isSetting
                ? l10n.appBlockedSettingIntro
                : l10n.appBlockedPermissionIntro,
            style: AppTextStyles.intro,
          ),
          const SizedBox(height: AppSpacing.md),
          AppListCard(
            rows: [
              AppListRow(
                leading: IconTile(icon: access.icon),
                title: access.title(l10n),
                subtitle: access.isSetting
                    ? l10n.appBlockedSettingDetail
                    : l10n.appBlockedPermissionDetail,
                trailing: StatusMark(done: false, label: l10n.accessOff),
              ),
            ],
          ),
        ],
        actions: [
          AppButton(
            icon: TablerIcons.settings,
            label: l10n.openPhoneSettings,
            onPressed: () => unawaited(
              ref.read(accessProvider.notifier).openSettings(access),
            ),
          ),
        ],
      ),
    );
  }
}
