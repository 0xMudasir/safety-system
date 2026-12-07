import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';

/// The SOS button of SCR-09 Home: red, in a light red ring (SRS 4.5). Its
/// labels shrink to stay inside the circle at large text sizes (UI-7).
// TODO(E1): start the emergency after a 2-second hold (FR-1, USE-1).
class SosButton extends StatelessWidget {
  const SosButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MergeSemantics(
      child: Container(
        width: AppSizes.sosRing,
        height: AppSizes.sosRing,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.emergencyTint,
        ),
        child: Container(
          width: AppSizes.sosButton,
          height: AppSizes.sosButton,
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.emergency,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.sosButton, style: AppTextStyles.sosLabel),
                Text(l10n.sosHold, style: AppTextStyles.sosHint),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
