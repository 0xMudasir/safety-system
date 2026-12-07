import 'package:flutter/services.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/directional_icon.dart';

/// The black header every screen starts with, holding the screen's title.
/// Screens opened from a main screen show a back arrow (SRS 4.5). The phone's
/// status bar above it shows white icons.
class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppHeader({
    required this.title,
    this.onBack,
    this.emergencyDot = false,
    super.key,
  });

  final String title;

  /// Goes back; when null, there is no back arrow.
  final VoidCallback? onBack;

  /// A red dot before the title, while an emergency is going on (Figma). The
  /// title says so too, so screen readers skip the dot.
  final bool emergencyDot;

  @override
  Size get preferredSize => const Size.fromHeight(AppSizes.headerHeight);

  @override
  Widget build(BuildContext context) {
    final onBack = this.onBack;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: AppColors.ink,
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: AppSizes.headerHeight,
            child: Row(
              children: [
                if (onBack == null)
                  const SizedBox(width: AppSpacing.header)
                else
                  _BackButton(onBack: onBack),
                if (emergencyDot) ...[
                  const _EmergencyDot(),
                  const SizedBox(width: AppSpacing.marker),
                ],
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: AppTextStyles.headerTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.header),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The arrow sits 18 from the edge, as in the Figma, with a full-size touch
/// area round it (UI-7); the title starts where the touch area ends.
class _BackButton extends StatelessWidget {
  const _BackButton({required this.onBack});

  static const _inset =
      AppSpacing.header - (AppSizes.minTouchTarget - AppSizes.headerIcon) / 2;

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: _inset),
    child: IconButton(
      onPressed: onBack,
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      icon: Icon(
        directionalIcon(
          context,
          leftToRight: TablerIcons.arrow_left,
          rightToLeft: TablerIcons.arrow_right,
        ),
        size: AppSizes.headerIcon,
        color: AppColors.onInk,
      ),
    ),
  );
}

class _EmergencyDot extends StatelessWidget {
  const _EmergencyDot();

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
    child: SizedBox.square(
      dimension: AppSizes.headerDot,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: CircleBorder(),
          color: AppColors.emergency,
        ),
      ),
    ),
  );
}
