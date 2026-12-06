import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_card.dart';
import 'package:safetysystem/core/widgets/icon_tile.dart';

/// One card of SCR-07 Before you start: the item, why the app needs it, and a
/// done mark or the button that asks for it. Screen readers read the card as
/// one item (UI-7).
class AccessRow extends StatelessWidget {
  const AccessRow({
    required this.icon,
    required this.title,
    required this.purpose,
    required this.trailing,
    super.key,
  });

  final IconData icon;
  final String title;
  final String purpose;
  final Widget trailing;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: AppCard(
      radius: AppRadii.accessCard,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.accessCardHeight),
        child: Row(
          children: [
            IconTile(icon: icon, size: IconTileSize.compact),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: AppTextStyles.compactRowTitle),
                    Text(purpose, style: AppTextStyles.compactRowSubtitle),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            trailing,
          ],
        ),
      ),
    ),
  );
}
