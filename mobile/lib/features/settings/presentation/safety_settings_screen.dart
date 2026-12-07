import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/platform/power_button.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_card.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/app_switch.dart';
import 'package:safetysystem/core/widgets/icon_tile.dart';
import 'package:safetysystem/core/widgets/inline_error.dart';
import 'package:safetysystem/core/widgets/screen_body.dart';
import 'package:safetysystem/features/emergency/presentation/power_button_sos_controller.dart';

/// SCR-27 Safety settings. For now it holds the power-button SOS switch
/// (FR-2), which only shows on a phone that can report the power button:
/// Android, not iOS (CLAUDE.md §7).
// TODO(P2): Response time, Route deviation, Delay and Low-battery level.
class SafetySettingsScreen extends ConsumerStatefulWidget {
  const SafetySettingsScreen({super.key});

  @override
  ConsumerState<SafetySettingsScreen> createState() =>
      _SafetySettingsScreenState();
}

class _SafetySettingsScreenState extends ConsumerState<SafetySettingsScreen> {
  bool _failed = false;
  bool _saving = false;

  Future<void> _switch({required bool on}) async {
    if (_saving) {
      return;
    }
    setState(() {
      _saving = true;
      _failed = false;
    });
    final powerButtonSos = ref.read(powerButtonSosProvider.notifier);
    try {
      await (on ? powerButtonSos.turnOn() : powerButtonSos.turnOff());
    } on PowerButtonFailure {
      if (mounted) {
        setState(() => _failed = true);
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final available = ref.watch(powerButtonProvider).isAvailable;
    final on = ref.watch(powerButtonSosProvider) ?? false;
    return Scaffold(
      appBar: AppHeader(
        title: l10n.settingsSafety,
        onBack: () => context.pop(),
      ),
      body: ScreenBody(
        content: [
          if (available) ...[
            Text(l10n.safetySettingsOther, style: AppTextStyles.sectionLabel),
            const SizedBox(height: AppSpacing.md),
            AppListCard(
              rows: [
                AppListRow(
                  leading: const IconTile(icon: TablerIcons.power),
                  title: l10n.powerButtonSos,
                  subtitle: l10n.powerButtonSosDetail,
                  trailing: AppSwitch(
                    value: on,
                    onChanged: (on) => _switch(on: on),
                  ),
                  onTap: () => _switch(on: !on),
                ),
              ],
            ),
            if (_failed) ...[
              const SizedBox(height: AppSpacing.stack),
              InlineError(message: l10n.powerButtonSosFailed),
            ],
          ],
        ],
        actions: const [],
      ),
    );
  }
}
