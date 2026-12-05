import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';

/// The app's Material theme, built from the design tokens (UI-1, DECISIONS
/// D-027): white screens, jet black for accents and text. The shared widgets in
/// `lib/core/widgets` draw the rest from the same tokens.
ThemeData buildAppTheme() => ThemeData(
  colorScheme: const ColorScheme.light(
    primary: AppColors.ink,
    onPrimary: AppColors.onInk,
    secondary: AppColors.ink,
    onSecondary: AppColors.onInk,
    surface: AppColors.background,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.textSecondary,
    outline: AppColors.fieldBorder,
    outlineVariant: AppColors.border,
    // Field errors are black with an alert icon: red is kept for emergency
    // actions (team, D-027).
    error: AppColors.ink,
    onError: AppColors.onInk,
    scrim: AppColors.scrim,
  ),
  scaffoldBackgroundColor: AppColors.background,
  dividerTheme: const DividerThemeData(
    color: AppColors.border,
    thickness: 1,
    space: 1,
  ),
  textSelectionTheme: const TextSelectionThemeData(
    cursorColor: AppColors.ink,
    selectionHandleColor: AppColors.ink,
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: AppColors.ink,
      textStyle: AppTextStyles.link,
    ),
  ),
  dialogTheme: const DialogThemeData(
    backgroundColor: AppColors.background,
    surfaceTintColor: AppColors.background,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(AppRadii.dialog)),
    ),
    insetPadding: EdgeInsets.symmetric(
      horizontal: AppSpacing.screen,
      vertical: AppSpacing.xxl,
    ),
  ),
);
