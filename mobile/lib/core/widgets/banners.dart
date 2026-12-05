import 'package:flutter/widgets.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';

/// A grey note with an icon, for something the user should know, such as the
/// warning on SCR-29 Profile backup.
class NoteBanner extends StatelessWidget {
  const NoteBanner({
    required this.icon,
    required this.message,
    this.announce = false,
    super.key,
  });

  final IconData icon;
  final String message;

  /// Has screen readers read the note when it appears or changes, for a note
  /// that answers what the user just did, such as "We sent the link again".
  final bool announce;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: announce,
    child: DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.subtle,
        borderRadius: BorderRadius.all(Radius.circular(AppRadii.note)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.fieldInset,
          vertical: AppSpacing.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: AppSizes.noteIcon, color: AppColors.textSecondary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(message, style: AppTextStyles.note)),
          ],
        ),
      ),
    ),
  );
}

/// The dark strip under the header that tells the user the phone is offline
/// and what still works (FR-42). Screen readers announce it when it appears.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      constraints: const BoxConstraints(minHeight: AppSizes.offlineStripHeight),
      color: AppColors.offlineStrip,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.header,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          const Icon(
            TablerIcons.wifi_off,
            size: AppSizes.noteIcon,
            color: AppColors.onInk,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(message, style: AppTextStyles.offlineStrip)),
        ],
      ),
    ),
  );
}
