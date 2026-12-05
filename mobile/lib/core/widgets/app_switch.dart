import 'package:flutter/widgets.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';

/// An on/off switch: black when on, grey when off, with a white knob that
/// slides to the end when on. Put it at the end of an `AppListRow`, whose
/// title becomes its screen-reader label (UI-7).
class AppSwitch extends StatelessWidget {
  const AppSwitch({required this.value, required this.onChanged, super.key});

  final bool value;
  final ValueChanged<bool> onChanged;

  static const _knobInset = (AppSizes.switchHeight - AppSizes.switchKnob) / 2;

  @override
  Widget build(BuildContext context) => Semantics(
    toggled: value,
    onTap: _toggle,
    child: GestureDetector(
      onTap: _toggle,
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      child: SizedBox.square(
        dimension: AppSizes.minTouchTarget,
        child: Center(
          child: AnimatedContainer(
            duration: AppMotion.toggle,
            width: AppSizes.switchWidth,
            height: AppSizes.switchHeight,
            padding: const EdgeInsets.all(_knobInset),
            alignment: value
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            decoration: ShapeDecoration(
              shape: const StadiumBorder(),
              color: value ? AppColors.ink : AppColors.inactive,
            ),
            child: const DecoratedBox(
              decoration: ShapeDecoration(
                shape: CircleBorder(),
                color: AppColors.onInk,
              ),
              child: SizedBox.square(dimension: AppSizes.switchKnob),
            ),
          ),
        ),
      ),
    ),
  );

  void _toggle() => onChanged(!value);
}
