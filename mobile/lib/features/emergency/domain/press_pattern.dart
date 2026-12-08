/// Matches a run of presses against a pattern: [presses] presses within
/// [window]. The power-button SOS (FR-2, DECISIONS A5.9) and the discreet SOS
/// (FR-3, D-038) each have one. Any other run matches nothing (UC-03 E2,
/// FR-3). After a match it starts over, so pressing on starts no second
/// emergency at once.
final class PressPattern {
  PressPattern({required this.presses, required this.window});

  final int presses;
  final Duration window;
  final _recent = <Duration>[];

  /// Adds a press at [at], measured from a fixed point that every press
  /// shares; true when it completes the pattern.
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
