/// The debug-only screen that starts a safety check at will (E3, D-036);
/// journey monitoring starts real ones (D-047), and risk detection will
/// (R1). English only, as it is never shipped.
abstract final class DevSafetyCheck {
  static const title = 'Safety check trigger';
  static const explanation =
      'Starts a risk_threshold safety check after a short wait, so it can '
      'also start while the app is in the background.';
  static const start = 'Start a safety check in 10 s';

  /// Long enough to send the app to the background first.
  static const wait = Duration(seconds: 10);
}
