import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/emphasis_text.dart';

/// A question and a link that answers it, such as "New here? Create account".
/// The whole line is one button with a full-size touch area (UI-7).
class PromptLink extends StatelessWidget {
  const PromptLink({
    required this.prompt,
    required this.link,
    required this.onPressed,
    super.key,
  });

  final String prompt;
  final String link;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final text = context.l10n.linkWithPrompt(prompt, link);
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: text,
      onTap: onPressed,
      child: InkWell(
        onTap: onPressed,
        customBorder: const StadiumBorder(),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
          child: Center(
            heightFactor: 1,
            child: EmphasisText(
              text: text,
              emphasis: link,
              style: AppTextStyles.linkPrompt,
              emphasisStyle: AppTextStyles.link,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
