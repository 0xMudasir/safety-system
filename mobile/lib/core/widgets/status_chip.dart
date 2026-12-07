import 'package:flutter/widgets.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';

/// How a status reads: green when it is fine, grey otherwise, as in the Figma
/// (team, D-027).
enum StatusTone {
  /// Fine: Active, Online, Delivered, On route, Connected.
  positive(background: AppColors.safeTint, content: AppColors.safeText),

  /// Waiting, or for information: Pending, Sent, Synced, Not synced.
  neutral(background: AppColors.subtle, content: AppColors.textSecondary);

  const StatusTone({required this.background, required this.content});

  final Color background;
  final Color content;
}

/// A status shown as an icon, a word and a colour together, so it never
/// depends on colour alone (SRS 4.5). Given less room than its word needs,
/// as at a large text size, the word wraps instead of overflowing (UI-3).
class StatusChip extends StatelessWidget {
  const StatusChip({
    required this.icon,
    required this.label,
    this.tone = StatusTone.neutral,
    super.key,
  });

  final IconData icon;
  final String label;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: AppSizes.chipHeight),
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.chipInset),
    decoration: ShapeDecoration(
      shape: const StadiumBorder(),
      color: tone.background,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AppSizes.chipIcon, color: tone.content),
        const SizedBox(width: AppSpacing.xxs),
        Flexible(
          child: Text(
            label,
            style: AppTextStyles.chip.copyWith(color: tone.content),
          ),
        ),
      ],
    ),
  );
}
