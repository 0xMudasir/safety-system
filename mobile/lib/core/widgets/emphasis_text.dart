import 'package:flutter/widgets.dart';

/// A paragraph with one part picked out, such as the email address in "We
/// sent a verification link to name@example.com". The part is found inside the
/// translated text, so each language can place it where its grammar needs.
class EmphasisText extends StatelessWidget {
  const EmphasisText({
    required this.text,
    required this.emphasis,
    required this.style,
    required this.emphasisStyle,
    this.textAlign,
    super.key,
  });

  final String text;

  /// The part of [text] shown in [emphasisStyle], found from the end, where a
  /// link follows its question; when [text] doesn't hold it, all of [text] is
  /// shown in [style].
  final String emphasis;
  final TextStyle style;
  final TextStyle emphasisStyle;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final start = emphasis.isEmpty ? -1 : text.lastIndexOf(emphasis);
    if (start < 0) {
      return Text(text, style: style, textAlign: textAlign);
    }
    final end = start + emphasis.length;
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: text.substring(0, start)),
          TextSpan(text: emphasis, style: emphasisStyle),
          TextSpan(text: text.substring(end)),
        ],
      ),
      textAlign: textAlign,
    );
  }
}
