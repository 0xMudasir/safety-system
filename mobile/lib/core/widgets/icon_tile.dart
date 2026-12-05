import 'package:flutter/widgets.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';

enum IconTileSize {
  /// In the permission rows of SCR-07 Before you start.
  compact(
    side: AppSizes.compactIconTile,
    radius: AppRadii.compactIconTile,
    iconSize: AppSizes.tileIcon,
  ),

  /// At the start of list rows and cards.
  regular(
    side: AppSizes.iconTile,
    radius: AppRadii.iconTile,
    iconSize: AppSizes.tileIcon,
  ),

  /// At the top of a dialog.
  large(
    side: AppSizes.dialogIconTile,
    radius: AppRadii.dialogIconTile,
    iconSize: AppSizes.dialogIcon,
  ),

  /// At the top of a screen, such as SCR-03 Verify your email.
  hero(
    side: AppSizes.dialogIconTile,
    radius: AppRadii.dialogIconTile,
    iconSize: AppSizes.heroIcon,
  );

  const IconTileSize({
    required this.side,
    required this.radius,
    required this.iconSize,
  });

  final double side;
  final double radius;
  final double iconSize;
}

/// An icon on a light grey rounded square.
class IconTile extends StatelessWidget {
  const IconTile({
    required this.icon,
    this.size = IconTileSize.regular,
    this.color = AppColors.ink,
    super.key,
  });

  final IconData icon;
  final IconTileSize size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size.side,
    height: size.side,
    decoration: BoxDecoration(
      color: AppColors.subtle,
      borderRadius: BorderRadius.all(Radius.circular(size.radius)),
    ),
    child: Icon(icon, size: size.iconSize, color: color),
  );
}
