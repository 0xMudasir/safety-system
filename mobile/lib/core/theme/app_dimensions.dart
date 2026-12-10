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

  /// Between stacked text fields, and between stacked buttons.
  static const stack = 14.0;

  /// On SCR-01 Welcome: above and below the logo and the system's name.
  static const brand = 90.0;

  /// On SCR-01 Welcome: above the introduction and under the buttons.
  static const section = 36.0;

  /// Inside a status chip, before its icon and after its label.
  static const chipInset = 10.0;

  /// Inside a text field or a note, before its icon.
  static const fieldInset = 14.0;

  /// On SCR-09 Home: between the greeting and the ring of the SOS button.
  static const sosRing = 18.0;

  /// The header's and the offline strip's side padding.
  static const header = 18.0;

  /// A dialog's side padding.
  static const dialog = 22.0;

  /// Between a small marker and its text: the emergency dot and the header's
  /// title, and the pin and the text of SCR-13's location card.
  static const marker = 10.0;

  /// Around the markers a map frames, so none sits on its edge.
  static const mapFrame = 40.0;
}

abstract final class AppRadii {
  static const field = 14.0;
  static const note = 14.0;
  static const card = 18.0;

  /// A map's corners, as on SCR-10 and SCR-13.
  static const map = 16.0;
  static const iconTile = 12.0;
  static const compactIconTile = 10.0;
  static const dialogIconTile = 24.0;
  static const dialog = 26.0;

  /// The permission and setting cards of SCR-07 Before you start.
  static const accessCard = 16.0;

  /// The logo on SCR-01 Welcome.
  static const brandLogo = 28.0;
}

abstract final class AppSizes {
  /// The smallest area a finger can reliably tap (UI-7).
  static const minTouchTarget = 48.0;

  static const headerHeight = 56.0;
  static const navigationBarHeight = 68.0;
  static const navigationIndicatorWidth = 52.0;
  static const navigationIndicatorHeight = 30.0;
  static const buttonHeight = 52.0;

  /// The SOS button on SCR-09 Home, and the ring around it.
  static const sosButton = 176.0;
  static const sosRing = 212.0;

  /// The small SOS button of SCR-11 Active journey, and the ring that fills
  /// around it while it is held.
  static const smallSosButton = 60.0;
  static const smallSosRing = 68.0;
  static const smallButtonHeight = 32.0;
  static const fieldHeight = 52.0;
  static const chipHeight = 26.0;
  static const offlineStripHeight = 36.0;

  /// A permission or setting card of SCR-07 Before you start; one with a
  /// longer text grows.
  static const accessCardHeight = 54.0;

  /// The round mark at the end of an item: done or off.
  static const statusMark = 26.0;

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

  /// The user's own avatar on SCR-06 Profile.
  static const profileAvatar = 72.0;

  /// The logo on SCR-01 Welcome, and its shield.
  static const brandLogo = 96.0;
  static const brandLogoIcon = 52.0;

  static const headerIcon = 24.0;

  /// SCR-12 Safety check's countdown ring, and the width of its line.
  static const countdownRing = 96.0;
  static const countdownStroke = 7.0;

  /// The red dot before the title of SCR-13 Emergency active.
  static const headerDot = 10.0;

  /// The pin on SCR-13's location card.
  static const cardIcon = 22.0;

  /// The map of SCR-10 Start journey, and the smaller one inside SCR-13's and
  /// SCR-20's location cards.
  static const journeyMapHeight = 248.0;
  static const cardMapHeight = 108.0;

  /// A map's markers, as in the Figma: a dot or ring and its line, the soft
  /// circle around the user's dot, and the pin of a shared location with its
  /// circle. Circles are given by their radius.
  static const mapMarkerRadius = 6.0;
  static const mapMarkerStroke = 3.0;
  static const mapYouHalo = 16.0;
  static const mapPin = 32.0;
  static const mapPinHalo = 32.0;

  /// The width of a route's line on a map.
  static const mapRouteWidth = 4.0;
  static const navigationIcon = 22.0;
  static const tileIcon = 22.0;
  static const dialogIcon = 40.0;

  /// The icon at the top of a screen, such as SCR-03 Verify your email.
  static const heroIcon = 44.0;
  static const buttonIcon = 20.0;
  static const smallButtonIcon = 16.0;
  static const fieldIcon = 20.0;
  static const fieldMessageIcon = 16.0;
  static const rowIcon = 20.0;
  static const noteIcon = 18.0;
  static const chipIcon = 14.0;

  /// The check in a done mark, and the cross in an off mark.
  static const doneMarkIcon = 16.0;
  static const offMarkIcon = 14.0;
}

abstract final class AppMotion {
  /// A switch sliding on or off.
  static const toggle = Duration(milliseconds: 150);
}
