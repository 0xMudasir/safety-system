import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/icon_tile.dart';

/// Shows [builder]'s dialog over the screen, darkened behind it.
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) => showDialog<T>(
  context: context,
  barrierColor: AppColors.scrim,
  builder: builder,
);

/// A dialog that asks the user to confirm: an icon, a title, a message and the
/// choices side by side, such as "End the emergency?" with Cancel and Yes, I'm
/// safe (SRS 4.5). Taller than the screen, as at a large text size, it
/// scrolls (UI-3). Open it with [showAppDialog].
class AppDialog extends StatelessWidget {
  const AppDialog({
    required this.icon,
    required this.title,
    required this.message,
    required this.actions,
    this.iconColor = AppColors.ink,
    super.key,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String message;

  /// The choices, usually `AppButton`s, each given an equal share of the width.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Dialog(
    child: Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.dialog,
          AppSpacing.xxl,
          AppSpacing.dialog,
          AppSpacing.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconTile(icon: icon, size: IconTileSize.large, color: iconColor),
            const SizedBox(height: AppSpacing.md),
            Semantics(
              header: true,
              namesRoute: true,
              child: Text(
                title,
                style: AppTextStyles.heading,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              style: AppTextStyles.intro,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                for (final (index, action) in actions.indexed) ...[
                  if (index > 0) const SizedBox(width: AppSpacing.md),
                  Expanded(child: action),
                ],
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
