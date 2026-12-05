import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';

/// The app's text field: a label above a rounded box with an icon, and a help
/// or error message under it. An error turns the border black and thicker and
/// shows the message with an alert icon; red is kept for emergency actions
/// (team, D-027).
class AppTextField extends StatefulWidget {
  const AppTextField({
    required this.label,
    required this.icon,
    this.controller,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.isPassword = false,
    this.helperText,
    this.errorText,
    this.onChanged,
    super.key,
  });

  final String label;
  final IconData icon;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;

  /// Hides what is typed, with an eye button that shows it.
  final bool isPassword;

  /// Help shown under the field while there is no error.
  final String? helperText;

  /// What is wrong with the value, shown under the field.
  final String? errorText;
  final ValueChanged<String>? onChanged;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    final errorText = widget.errorText;
    final message = errorText ?? widget.helperText;
    final hasError = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Text(widget.label, style: AppTextStyles.fieldLabel),
        ),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          label: widget.label,
          child: TextField(
            controller: widget.controller,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            autofillHints: widget.autofillHints,
            onChanged: widget.onChanged,
            obscureText: widget.isPassword && _hidden,
            enableSuggestions: !widget.isPassword,
            autocorrect: !widget.isPassword,
            style: AppTextStyles.fieldText,
            textAlignVertical: TextAlignVertical.center,
            decoration: _decoration(context, hasError: hasError),
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Semantics(
            liveRegion: hasError,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasError) ...[
                  const Icon(
                    TablerIcons.alert_circle,
                    size: AppSizes.fieldMessageIcon,
                    color: AppColors.ink,
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                ],
                Expanded(
                  child: Text(
                    message,
                    style: hasError
                        ? AppTextStyles.fieldError
                        : AppTextStyles.fieldMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  InputDecoration _decoration(BuildContext context, {required bool hasError}) =>
      InputDecoration(
        isDense: true,
        constraints: const BoxConstraints(minHeight: AppSizes.fieldHeight),
        contentPadding: const EdgeInsetsDirectional.only(
          end: AppSpacing.fieldInset,
          top: AppSpacing.md,
          bottom: AppSpacing.md,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: AppSpacing.fieldInset,
            end: AppSpacing.sm,
          ),
          child: Icon(
            widget.icon,
            size: AppSizes.fieldIcon,
            color: AppColors.ink,
          ),
        ),
        prefixIconConstraints: const BoxConstraints(),
        suffixIcon: widget.isPassword ? _showPasswordButton(context) : null,
        suffixIconConstraints: const BoxConstraints(),
        enabledBorder: _border(
          color: hasError ? AppColors.ink : AppColors.fieldBorder,
          hasError: hasError,
        ),
        focusedBorder: _border(color: AppColors.ink, hasError: hasError),
      );

  /// The eye sits 16 from the field's end, as in the Figma, inside a button
  /// with a full-size touch area (UI-7).
  Widget _showPasswordButton(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(
      end: AppSpacing.lg - (AppSizes.minTouchTarget - AppSizes.fieldIcon) / 2,
    ),
    child: IconButton(
      onPressed: () => setState(() => _hidden = !_hidden),
      tooltip: _hidden ? context.l10n.showPassword : context.l10n.hidePassword,
      icon: Icon(
        _hidden ? TablerIcons.eye : TablerIcons.eye_off,
        size: AppSizes.fieldIcon,
        color: AppColors.ink,
      ),
    ),
  );

  static OutlineInputBorder _border({
    required Color color,
    required bool hasError,
  }) => OutlineInputBorder(
    borderRadius: const BorderRadius.all(Radius.circular(AppRadii.field)),
    borderSide: BorderSide(
      color: color,
      width: hasError ? AppSizes.controlBorder : 1,
    ),
  );
}
