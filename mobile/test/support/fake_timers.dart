import 'dart:async';

/// Timers that never fire on their own: the test reads how long each would
/// wait and fires it.
final class FakeTimers {
  final started = <FakeTimer>[];

  Timer start(Duration wait, void Function() onEnd) {
    final timer = FakeTimer(wait, onEnd);
    started.add(timer);
    return timer;
  }

  /// The timer still waiting, if any.
  FakeTimer? get active {
    final waiting = started.where((timer) => timer.isActive);
    return waiting.isEmpty ? null : waiting.last;
  }
}

final class FakeTimer implements Timer {
  FakeTimer(this.wait, this._onEnd);

  final Duration wait;
  final void Function() _onEnd;
  bool _active = true;

  void fire() {
    _active = false;
    _onEnd();
  }

  @override
  void cancel() => _active = false;

  @override
  bool get isActive => _active;

  @override
  int get tick => 0;
}
