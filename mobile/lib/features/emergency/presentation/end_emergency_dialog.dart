import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_dialog.dart';

/// SCR-15 End emergency: confirms "I'm safe" (FR-1). It closes with true when
/// the user confirms; Cancel, or closing it any other way, keeps the
/// emergency going.
class EndEmergencyDialog extends StatelessWidget {
  const EndEmergencyDialog({required this.contactsGetAlerts, super.key});

  /// Whether any contact gets the user's alerts, and so will be told the
  /// user is safe.
  final bool contactsGetAlerts;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppDialog(
      icon: TablerIcons.shield_check,
      iconColor: AppColors.safe,
      title: l10n.endEmergencyTitle,
      message: contactsGetAlerts
          ? l10n.endEmergencyMessage
          : l10n.endEmergencyNoContacts,
      actions: [
        AppButton(
          kind: AppButtonKind.outline,
          label: l10n.cancel,
          onPressed: () => Navigator.pop(context, false),
        ),
        AppButton(
          kind: AppButtonKind.safe,
          label: l10n.endEmergencyConfirm,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
  }
}
