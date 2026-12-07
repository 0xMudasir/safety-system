import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/inline_error.dart';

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
    this.readOnly = false,
    this.labelInside = false,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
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

  /// Shows a value the user can read and select but not change, such as the
  /// account's email on SCR-06 Profile.
  final bool readOnly;

  /// Shows [label] inside the empty field instead of above it, as in a search
  /// field such as SCR-17's. Screen readers read it either way.
  final bool labelInside;

  /// Help shown under the field while there is no error.
  final String? helperText;

  /// What is wrong with the value, shown under the field.
  final String? errorText;
  final ValueChanged<String>? onChanged;

  /// Runs when the user presses the keyboard's action key, such as Done.
  final ValueChanged<String>? onSubmitted;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    final errorText = widget.errorText;
    final helperText = widget.helperText;
    final hasError = errorText != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!widget.labelInside) ...[
          ExcludeSemantics(
            child: Text(widget.label, style: AppTextStyles.fieldLabel),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        Semantics(
          label: widget.label,
          child: TextField(
            controller: widget.controller,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            autofillHints: widget.autofillHints,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            readOnly: widget.readOnly,
            obscureText: widget.isPassword && _hidden,
            enableSuggestions: !widget.isPassword,
            autocorrect: !widget.isPassword,
            style: AppTextStyles.fieldText,
            textAlignVertical: TextAlignVertical.center,
            decoration: _decoration(context, hasError: hasError),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: AppSpacing.xs),
          InlineError(message: errorText),
        ] else if (helperText != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(helperText, style: AppTextStyles.fieldMessage),
        ],
      ],
    );
  }

  InputDecoration _decoration(BuildContext context, {required bool hasError}) =>
      InputDecoration(
        isDense: true,
        hintText: widget.labelInside ? widget.label : null,
        hintStyle: AppTextStyles.fieldHint,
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
