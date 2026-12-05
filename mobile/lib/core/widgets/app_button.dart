import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';

/// What a button does decides its colours (SRS 4.5, UI-2).
enum AppButtonKind {
  /// The main action on a screen: black.
  primary(fill: AppColors.ink, content: AppColors.onInk, edge: AppColors.ink),

  /// Another action: white with a black border.
  outline(
    fill: AppColors.background,
    content: AppColors.ink,
    edge: AppColors.ink,
  ),

  /// SOS, Hold to talk and I need help only: red.
  emergency(
    fill: AppColors.emergency,
    content: AppColors.onInk,
    edge: AppColors.emergency,
  ),

  /// "I'm safe" only: green.
  safe(fill: AppColors.safe, content: AppColors.onInk, edge: AppColors.safe);

  const AppButtonKind({
    required this.fill,
    required this.content,
    required this.edge,
  });

  final Color fill;
  final Color content;
  final Color edge;
}

enum AppButtonSize {
  /// A screen's or a dialog's action. It takes the whole width it is given;
  /// side by side, put each in an `Expanded`.
  regular(
    height: AppSizes.buttonHeight,
    textStyle: AppTextStyles.button,
    iconSize: AppSizes.buttonIcon,
    padding: AppSpacing.xl,
    fillsWidth: true,
  ),

  /// An action inside a row, such as "Turn off": as wide as its label.
  small(
    height: AppSizes.smallButtonHeight,
    textStyle: AppTextStyles.smallButton,
    iconSize: AppSizes.smallButtonIcon,
    padding: AppSpacing.fieldInset,
    fillsWidth: false,
  );

  const AppButtonSize({
    required this.height,
    required this.textStyle,
    required this.iconSize,
    required this.padding,
    required this.fillsWidth,
  });

  final double height;
  final TextStyle textStyle;
  final double iconSize;
  final double padding;
  final bool fillsWidth;
}

/// The app's button: a pill with a label and an optional icon before it.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.kind = AppButtonKind.primary,
    this.size = AppButtonSize.regular,
    this.icon,
    super.key,
  });

  final String label;

  /// Null while the action can't be used: the button is grey and does nothing.
  final VoidCallback? onPressed;
  final AppButtonKind kind;
  final AppButtonSize size;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    return FilledButton(
      onPressed: onPressed,
      style: _style,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: size.iconSize),
            const SizedBox(width: AppSpacing.sm),
          ],
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  ButtonStyle get _style {
    final content = _whenEnabled(kind.content, AppColors.onDisabled);
    return ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        size.fillsWidth ? Size.fromHeight(size.height) : Size(0, size.height),
      ),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: size.padding),
      ),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      textStyle: WidgetStatePropertyAll(size.textStyle),
      backgroundColor: _whenEnabled(kind.fill, AppColors.disabled),
      foregroundColor: content,
      iconColor: content,
      side: WidgetStateProperty.resolveWith(
        (states) => BorderSide(
          color: states.contains(WidgetState.disabled)
              ? AppColors.disabled
              : kind.edge,
        ),
      ),
    );
  }

  static WidgetStateProperty<Color> _whenEnabled(Color enabled, Color off) =>
      WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled) ? off : enabled,
      );
}
