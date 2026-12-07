import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_card.dart';
import 'package:safetysystem/core/widgets/icon_tile.dart';

/// The journey card of SCR-09 Home while no journey is being monitored.
// TODO(J5): while a journey is monitored, show it and open SCR-11.
class JourneyCard extends StatelessWidget {
  const JourneyCard({required this.onStart, super.key});

  /// "Start journey": opens the Journey tab.
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.stack,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const IconTile(icon: TablerIcons.route),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.journeyNone, style: AppTextStyles.rowTitle),
                    Text(
                      l10n.journeyNoneHint,
                      style: AppTextStyles.rowSubtitle,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.stack),
          AppButton(
            label: l10n.startJourney,
            icon: TablerIcons.navigation,
            onPressed: onStart,
          ),
        ],
      ),
    );
  }
}
