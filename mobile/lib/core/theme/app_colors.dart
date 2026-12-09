import 'package:flutter/widgets.dart';

/// The app's colours, from the team's Figma file (DECISIONS D-027).
///
/// White is the base and jet black the accent (SRS 4.5). Red marks only the
/// emergency actions: SOS, Hold to talk and I need help. Green marks "I'm safe"
/// and, as the Figma shows, statuses that are fine, such as Active or Online.
abstract final class AppColors {
  /// Screens, cards and dialogs.
  static const background = Color(0xFFFFFFFF);

  /// Jet black: the header, the navigation bar, primary buttons and text.
  static const ink = Color(0xFF111111);

  /// Text and icons on [ink], [emergency], [safe] and [offlineStrip].
  static const onInk = Color(0xFFFFFFFF);

  /// Secondary text: explanations, subtitles and section labels.
  static const textSecondary = Color(0xFF5F6368);

  /// Card borders and the lines between rows.
  static const border = Color(0xFFE4E4E4);

  /// Text field borders.
  static const fieldBorder = Color(0xFFCFCFCF);

  /// Icon tiles, neutral status chips and notes.
  static const subtle = Color(0xFFF4F4F5);

  /// Switches and radio buttons that are off, and navigation tabs not shown.
  static const inactive = Color(0xFF9A9A9A);

  /// The pill behind the navigation tab on screen.
  static const navigationIndicator = Color(0xFF2E2E2E);

  /// The strip that tells the user the phone is offline.
  static const offlineStrip = Color(0xFF3A3A3A);

  /// "I'm safe" (white text on it: 5.0:1).
  static const safe = Color(0xFF15803D);

  /// The text and icon of a status that is fine. The Figma uses [safe]; on
  /// [safeTint] that is 4.47:1, just under the 4.5:1 small text needs, so this
  /// is the same green darkened just enough (4.70:1, UI-7, D-027).
  static const safeText = Color(0xFF157C3D);

  /// The background of a status chip that is fine.
  static const safeTint = Color(0xFFE8F5EC);

  /// SOS, Hold to talk and I need help only (SRS 4.5).
  static const emergency = Color(0xFFDC2626);

  /// The ring around the SOS button on SCR-09 Home.
  static const emergencyTint = Color(0xFFFDECEC);

  /// The mark of a permission or setting that is off, on SCR-08 App blocked.
  static const offMark = Color(0xFF6B6B6B);

  /// A button that can't be used yet, and its label.
  static const disabled = Color(0xFFD4D4D4);
  static const onDisabled = Color(0xFF6B6B6B);

  /// Behind a dialog: black at 60 %.
  static const scrim = Color(0x99000000);

  /// The soft circle around a map marker: ink at 12 %.
  static const mapHalo = Color(0x1F111111);
}
