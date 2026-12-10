import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';

/// A label with its value under it, at a card's start or, as in the Figma,
/// at its end: on SCR-10 Start journey and SCR-11 Active journey.
class RouteFigure extends StatelessWidget {
  const RouteFigure({
    required this.label,
    required this.value,
    this.atEnd = false,
    super.key,
  });

  final String label;
  final String value;
  final bool atEnd;

  @override
  Widget build(BuildContext context) {
    final textAlign = atEnd ? TextAlign.end : TextAlign.start;
    return Column(
      crossAxisAlignment: atEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.rowSubtitle, textAlign: textAlign),
        Text(value, style: AppTextStyles.cardValue, textAlign: textAlign),
      ],
    );
  }
}
