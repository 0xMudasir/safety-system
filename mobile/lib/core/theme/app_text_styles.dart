import 'package:flutter/widgets.dart';
import 'package:safetysystem/core/theme/app_colors.dart';

/// The app's text styles, from the team's Figma file (DECISIONS D-027). No font
/// is named: the app uses the phone's own font (Roboto on Android, as in the
/// Figma), which also draws Urdu. Sizes scale with the phone's text size
/// (UI-7).
abstract final class AppTextStyles {
  static const _regular = FontWeight.w400;
  static const _medium = FontWeight.w500;
  static const _bold = FontWeight.w700;

  /// The title in the black header.
  static const headerTitle = TextStyle(
    fontSize: 20,
    fontWeight: _medium,
    color: AppColors.onInk,
  );

  /// A screen's heading, such as "Welcome back", and a dialog's title.
  static const heading = TextStyle(
    fontSize: 24,
    fontWeight: _bold,
    height: 30 / 24,
    color: AppColors.ink,
  );

  /// The explanation under a heading or at the top of a screen.
  static const intro = TextStyle(
    fontSize: 15,
    fontWeight: _regular,
    height: 21.8 / 15,
    color: AppColors.textSecondary,
  );

  /// A word picked out in an [intro], such as the email address on SCR-03
  /// Verify your email.
  static const introEmphasis = TextStyle(
    fontSize: 15,
    fontWeight: _bold,
    height: 21.8 / 15,
    color: AppColors.ink,
  );

  /// The system's name on SCR-01 Welcome, on black.
  static const brandTitle = TextStyle(
    fontSize: 21,
    fontWeight: _bold,
    height: 27.3 / 21,
    color: AppColors.onInk,
  );

  /// The introduction on SCR-01 Welcome.
  static const brandIntro = TextStyle(
    fontSize: 16,
    fontWeight: _regular,
    height: 23.2 / 16,
    color: AppColors.ink,
  );

  /// Supporting text on SCR-09 Home: the greeting and the line under the SOS
  /// button.
  static const body = TextStyle(
    fontSize: 14,
    fontWeight: _regular,
    height: 20.3 / 14,
    color: AppColors.textSecondary,
  );

  /// "SOS" on the SOS button.
  static const sosLabel = TextStyle(
    fontSize: 44,
    fontWeight: _bold,
    color: AppColors.onInk,
  );

  /// "SOS" on the small SOS button of SCR-11 Active journey.
  static const smallSosLabel = TextStyle(
    fontSize: 18,
    fontWeight: _bold,
    color: AppColors.onInk,
  );

  /// "Hold 2 sec" under [sosLabel].
  static const sosHint = TextStyle(
    fontSize: 13,
    fontWeight: _medium,
    color: AppColors.onInk,
  );

  /// A row's or a card's title.
  static const rowTitle = TextStyle(
    fontSize: 15,
    fontWeight: _medium,
    height: 19.5 / 15,
    color: AppColors.ink,
  );

  /// The value a card is about, such as the coordinates on SCR-20.
  static const cardValue = TextStyle(
    fontSize: 17,
    fontWeight: _medium,
    height: 22.1 / 17,
    color: AppColors.ink,
  );

  /// The line under a row's title.
  static const rowSubtitle = TextStyle(
    fontSize: 13,
    fontWeight: _regular,
    height: 18.2 / 13,
    color: AppColors.textSecondary,
  );

  /// A link in the line under a row's title, such as "Resend" on SCR-16.
  static const rowLink = TextStyle(
    fontSize: 13,
    fontWeight: _medium,
    height: 18.2 / 13,
    color: AppColors.ink,
  );

  /// The title and the line under it in a card of SCR-07 Before you start.
  static const compactRowTitle = TextStyle(
    fontSize: 14,
    fontWeight: _medium,
    height: 18.2 / 14,
    color: AppColors.ink,
  );
  static const compactRowSubtitle = TextStyle(
    fontSize: 12,
    fontWeight: _regular,
    height: 16.2 / 12,
    color: AppColors.textSecondary,
  );

  /// How far the user has got, such as "5 of 7 done".
  static const progress = TextStyle(
    fontSize: 13,
    fontWeight: _regular,
    color: AppColors.textSecondary,
  );

  /// A value at the end of a row, such as "30 sec".
  static const rowValue = TextStyle(
    fontSize: 15,
    fontWeight: _medium,
    color: AppColors.ink,
  );

  /// The label above a group of cards, such as "Safety check".
  static const sectionLabel = TextStyle(
    fontSize: 13,
    fontWeight: _medium,
    color: AppColors.textSecondary,
  );

  /// The label above a text field.
  static const fieldLabel = TextStyle(
    fontSize: 13,
    fontWeight: _medium,
    color: AppColors.ink,
  );

  /// What the user types in a text field.
  static const fieldText = TextStyle(
    fontSize: 15,
    fontWeight: _regular,
    color: AppColors.ink,
  );

  /// The label inside an empty search field, such as "Search your phone
  /// contacts".
  static const fieldHint = TextStyle(
    fontSize: 15,
    fontWeight: _regular,
    color: AppColors.textSecondary,
  );

  /// A help or error message under a text field.
  static const fieldMessage = TextStyle(
    fontSize: 12,
    fontWeight: _regular,
    height: 16.2 / 12,
    color: AppColors.textSecondary,
  );

  /// What is wrong with a text field's value: black, never red, because red is
  /// kept for emergency actions (team, D-027).
  static const fieldError = TextStyle(
    fontSize: 12,
    fontWeight: _medium,
    height: 16.2 / 12,
    color: AppColors.ink,
  );

  /// A button's label; its colour comes from the button.
  static const button = TextStyle(fontSize: 16, fontWeight: _medium);
  static const smallButton = TextStyle(fontSize: 13, fontWeight: _medium);

  /// A text link, such as "Forgot password?".
  static const link = TextStyle(
    fontSize: 14,
    fontWeight: _medium,
    color: AppColors.ink,
  );

  /// The question before a link, such as "New here?".
  static const linkPrompt = TextStyle(
    fontSize: 14,
    fontWeight: _regular,
    color: AppColors.textSecondary,
  );

  /// A status chip's label; its colour comes from the chip.
  static const chip = TextStyle(fontSize: 12, fontWeight: _medium);

  /// The text of a note.
  static const note = TextStyle(
    fontSize: 13,
    fontWeight: _regular,
    height: 18.9 / 13,
    color: AppColors.textSecondary,
  );

  /// The text of the offline strip.
  static const offlineStrip = TextStyle(
    fontSize: 13,
    fontWeight: _regular,
    color: AppColors.onInk,
  );

  /// A navigation tab's label; its colour shows whether the tab is on screen.
  static const navigationLabel = TextStyle(fontSize: 11, fontWeight: _medium);

  /// The initials in a small, medium and large avatar.
  static const smallAvatar = TextStyle(
    fontSize: 13,
    fontWeight: _medium,
    color: AppColors.onInk,
  );
  static const mediumAvatar = TextStyle(
    fontSize: 16,
    fontWeight: _medium,
    color: AppColors.onInk,
  );
  static const largeAvatar = TextStyle(
    fontSize: 18,
    fontWeight: _medium,
    color: AppColors.onInk,
  );

  /// The initials in the user's own avatar on SCR-06 Profile.
  static const profileAvatar = TextStyle(
    fontSize: 27,
    fontWeight: _medium,
    color: AppColors.onInk,
  );
}
