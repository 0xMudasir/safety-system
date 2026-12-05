import 'package:flutter/widgets.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:safetysystem/core/formatting/initials.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';

enum AvatarSize {
  /// In the alert list of SCR-14 Emergency active.
  small(side: AppSizes.smallAvatar, textStyle: AppTextStyles.smallAvatar),

  /// In the trusted contact list.
  medium(side: AppSizes.mediumAvatar, textStyle: AppTextStyles.mediumAvatar),

  /// For the user on Settings.
  large(side: AppSizes.largeAvatar, textStyle: AppTextStyles.largeAvatar),

  /// For the user on SCR-06 Profile.
  profile(side: AppSizes.profileAvatar, textStyle: AppTextStyles.profileAvatar);

  const AvatarSize({required this.side, required this.textStyle});

  final double side;
  final TextStyle textStyle;
}

/// A black circle with a person's initials, or a person icon while there is no
/// name yet. The name itself is shown next to it, so screen readers skip the
/// avatar.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({
    required this.name,
    this.size = AvatarSize.medium,
    super.key,
  });

  final String name;
  final AvatarSize size;

  @override
  Widget build(BuildContext context) {
    final initials = initialsOf(name);
    return ExcludeSemantics(
      child: Container(
        width: size.side,
        height: size.side,
        alignment: Alignment.center,
        decoration: const ShapeDecoration(
          shape: CircleBorder(),
          color: AppColors.ink,
        ),
        child: initials.isEmpty
            ? Icon(
                TablerIcons.user,
                size: size.textStyle.fontSize,
                color: size.textStyle.color,
              )
            : Text(initials, style: size.textStyle, maxLines: 1),
      ),
    );
  }
}
