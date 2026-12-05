import 'package:flutter/widgets.dart';

/// Arrows and chevrons point the way the text reads, so they turn round in
/// Urdu, which reads right to left (UI-6).
IconData directionalIcon(
  BuildContext context, {
  required IconData leftToRight,
  required IconData rightToLeft,
}) =>
    Directionality.of(context) == TextDirection.rtl ? rightToLeft : leftToRight;
