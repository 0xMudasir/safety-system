import 'package:flutter/widgets.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';

/// What went wrong, in black after an alert icon; red is kept for emergency
/// actions (team, D-027). Used under a text field, and under a form for a
/// problem that is not one field's, such as a failed sign-in. Screen readers
/// announce it when it appears.
class InlineError extends StatelessWidget {
  const InlineError({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          TablerIcons.alert_circle,
          size: AppSizes.fieldMessageIcon,
          color: AppColors.ink,
        ),
        const SizedBox(width: AppSpacing.xxs),
        Expanded(child: Text(message, style: AppTextStyles.fieldError)),
      ],
    ),
  );
}
