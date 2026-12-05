/// Spacing, corner radii and sizes, in logical pixels, from the team's Figma
/// file (DECISIONS D-027). Heights are minimums: a control grows with the
/// phone's text size instead of clipping its text (UI-3, UI-7).
abstract final class AppSpacing {
  static const xxs = 4.0;
  static const xs = 6.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;

  /// Between a screen's edges and its content.
  static const screen = xl;

  /// Inside a status chip, before its icon and after its label.
  static const chipInset = 10.0;

  /// Inside a text field or a note, before its icon.
  static const fieldInset = 14.0;

  /// The header's and the offline strip's side padding.
  static const header = 18.0;

  /// A dialog's side padding.
  static const dialog = 22.0;
}

abstract final class AppRadii {
  static const field = 14.0;
  static const note = 14.0;
  static const card = 18.0;
  static const iconTile = 12.0;
  static const compactIconTile = 10.0;
  static const dialogIconTile = 24.0;
  static const dialog = 26.0;
}

abstract final class AppSizes {
  /// The smallest area a finger can reliably tap (UI-7).
  static const minTouchTarget = 48.0;

  static const headerHeight = 56.0;
  static const navigationBarHeight = 68.0;
  static const navigationIndicatorWidth = 52.0;
  static const navigationIndicatorHeight = 30.0;
  static const buttonHeight = 52.0;
  static const smallButtonHeight = 32.0;
  static const fieldHeight = 52.0;
  static const chipHeight = 26.0;
  static const offlineStripHeight = 36.0;

  static const switchWidth = 46.0;
  static const switchHeight = 26.0;
  static const switchKnob = 20.0;
  static const radio = 24.0;
  static const radioDot = 12.0;
  static const controlBorder = 2.0;

  static const iconTile = 40.0;
  static const compactIconTile = 36.0;
  static const dialogIconTile = 84.0;

  static const smallAvatar = 34.0;
  static const mediumAvatar = 42.0;
  static const largeAvatar = 48.0;

  static const headerIcon = 24.0;
  static const navigationIcon = 22.0;
  static const tileIcon = 22.0;
  static const dialogIcon = 40.0;
  static const buttonIcon = 20.0;
  static const smallButtonIcon = 16.0;
  static const fieldIcon = 20.0;
  static const fieldMessageIcon = 16.0;
  static const rowIcon = 20.0;
  static const noteIcon = 18.0;
  static const chipIcon = 14.0;
}

abstract final class AppMotion {
  /// A switch sliding on or off.
  static const toggle = Duration(milliseconds: 150);
}
