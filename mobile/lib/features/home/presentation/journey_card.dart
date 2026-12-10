import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_card.dart';
import 'package:safetysystem/core/widgets/icon_tile.dart';

/// The journey card of SCR-09 Home: "Start journey" while no journey is
/// monitored, and where the journey goes with "View journey" while one is
/// (FR-14). Both open the Journey tab.
class JourneyCard extends StatelessWidget {
  const JourneyCard({
    required this.active,
    required this.onOpen,
    this.destinationName,
    super.key,
  });

  /// Whether a journey is being monitored.
  final bool active;

  /// Where the journey monitored goes, once it is read.
  final String? destinationName;

  /// Opens the Journey tab: SCR-11 Active journey while a journey is
  /// monitored, else SCR-10 Start journey.
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final destinationName = this.destinationName;
    final subtitle = active
        ? (destinationName == null
              ? null
              : l10n.journeyToDestination(destinationName))
        : l10n.journeyNoneHint;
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
                    Text(
                      active ? l10n.journeyActiveTitle : l10n.journeyNone,
                      style: AppTextStyles.rowTitle,
                    ),
                    if (subtitle != null)
                      Text(subtitle, style: AppTextStyles.rowSubtitle),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.stack),
          AppButton(
            label: active ? l10n.viewJourney : l10n.startJourney,
            icon: active ? TablerIcons.route : TablerIcons.navigation,
            onPressed: onOpen,
          ),
        ],
      ),
    );
  }
}
