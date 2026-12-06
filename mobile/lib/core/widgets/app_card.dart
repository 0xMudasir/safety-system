import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/directional_icon.dart';

/// A white card with a thin grey border and rounded corners.
class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.radius = AppRadii.card,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.background,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(radius)),
      side: const BorderSide(color: AppColors.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: Padding(padding: padding, child: child),
  );
}

/// A card holding rows, with a line between each two.
class AppListCard extends StatelessWidget {
  const AppListCard({required this.rows, super.key});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, row) in rows.indexed) ...[
          if (index > 0)
            const Divider(indent: AppSpacing.lg, endIndent: AppSpacing.lg),
          row,
        ],
      ],
    ),
  );
}

/// One row of a list card: something at the start (an icon tile or an
/// avatar), a title with an optional line under it, and something at the end
/// (a chevron, a value, a status chip, a switch or a radio button). Screen
/// readers read the row as one item (UI-7).
class AppListRow extends StatelessWidget {
  const AppListRow({
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    final leading = this.leading;
    final trailing = this.trailing;
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              if (leading != null) ...[
                leading,
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: AppTextStyles.rowTitle),
                    if (subtitle != null)
                      Text(subtitle, style: AppTextStyles.rowSubtitle),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: AppSpacing.md),
                trailing,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The chevron at the end of a row that opens another screen.
class RowChevron extends StatelessWidget {
  const RowChevron({super.key});

  @override
  Widget build(BuildContext context) => Icon(
    directionalIcon(
      context,
      leftToRight: TablerIcons.chevron_right,
      rightToLeft: TablerIcons.chevron_left,
    ),
    size: AppSizes.rowIcon,
    color: AppColors.ink,
  );
}
