import 'package:flutter/widgets.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';

/// A radio button: a black ring with a dot when chosen, a grey ring when not.
/// Put it at the end of an `AppListRow`: the row's tap chooses it, and the
/// row's title is its screen-reader label (UI-7).
class AppRadio extends StatelessWidget {
  const AppRadio({required this.selected, super.key});

  final bool selected;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: selected,
    inMutuallyExclusiveGroup: true,
    child: Container(
      width: AppSizes.radio,
      height: AppSizes.radio,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        shape: CircleBorder(
          side: BorderSide(
            color: selected ? AppColors.ink : AppColors.inactive,
            width: AppSizes.controlBorder,
          ),
        ),
      ),
      child: selected
          ? const DecoratedBox(
              decoration: ShapeDecoration(
                shape: CircleBorder(),
                color: AppColors.ink,
              ),
              child: SizedBox.square(dimension: AppSizes.radioDot),
            )
          : null,
    ),
  );
}
