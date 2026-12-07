import 'package:safetysystem/core/constants.dart';

/// Matches power-button presses against the power-button SOS pattern:
/// [presses] presses within [window] (FR-2, UC-03 step 3, DECISIONS A5.9).
/// Any other sequence matches nothing (UC-03 E2). After a match it starts
/// over, so holding on pressing starts no second emergency at once.
final class PowerButtonPattern {
  PowerButtonPattern({
    this.presses = AppConstants.powerButtonSosPresses,
    this.window = AppConstants.powerButtonSosWindow,
  });

  final int presses;
  final Duration window;
  final _recent = <Duration>[];

  /// Adds a press at [at], the time since the phone started; true when it
  /// completes the pattern.
  bool add(Duration at) {
    _recent
      ..add(at)
      ..removeWhere((press) => at - press > window);
    if (_recent.length < presses) {
      return false;
    }
    _recent.clear();
    return true;
  }
}
