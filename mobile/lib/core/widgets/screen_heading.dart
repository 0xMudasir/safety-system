import 'package:flutter/widgets.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';

/// A screen's heading, such as "Welcome back". Screen readers can jump to it.
class ScreenHeading extends StatelessWidget {
  const ScreenHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Semantics(header: true, child: Text(text, style: AppTextStyles.heading));
}
