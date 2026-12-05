import 'package:safetysystem/core/time/clock.dart';

/// A clock that moves only when the test moves it.
final class FakeClock implements Clock {
  FakeClock(this._now);

  DateTime _now;

  @override
  DateTime now() => _now;

  void advance(Duration duration) => _now = _now.add(duration);
}
