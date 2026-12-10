import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_dialog.dart';

/// Confirms End journey on SCR-11 (FR-14, UI-5), as SCR-15 confirms the end
/// of an emergency (DECISIONS D-048). It closes with true when the user
/// confirms; Cancel, or closing it any other way, keeps the journey going.
class EndJourneyDialog extends StatelessWidget {
  const EndJourneyDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppDialog(
      icon: TablerIcons.flag,
      title: l10n.endJourneyTitle,
      message: l10n.endJourneyMessage,
      actions: [
        AppButton(
          kind: AppButtonKind.outline,
          label: l10n.cancel,
          onPressed: () => Navigator.pop(context, false),
        ),
        AppButton(
          label: l10n.endJourney,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
  }
}
