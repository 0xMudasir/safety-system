import 'dart:async';

import 'package:safetysystem/core/platform/ongoing_notice.dart';
import 'package:safetysystem/core/platform/power_button.dart';

/// [PowerButton] over a switch kept in memory: Android's by default, or a
/// phone without it with `isAvailable: false`. [press] sends a press while
/// someone listens.
final class FakePowerButton implements PowerButton {
  FakePowerButton({this.isAvailable = true, this.on = false});

  @override
  final bool isAvailable;

  /// The switch, as the phone keeps it.
  bool on;

  /// Each notice sent with `turnOn` or `keepListening`, in order.
  final notices = <OngoingNotice>[];

  /// Each method called, by its [PowerButtonMethod] name.
  final calls = <String>[];

  /// The next call throws this, and changes nothing.
  PowerButtonFailure? failNext;

  /// While set, `turnOn` and `turnOff` wait for it to complete.
  Completer<void>? holdAnswer;

  final _presses = StreamController<Duration>.broadcast();

  /// Whether the app listens for presses now.
  bool get isHeard => _presses.hasListener;

  /// A press of the power button, at [sinceStart] since the phone started.
  void press(Duration sinceStart) => _presses.add(sinceStart);

  /// The press channel fails.
  void breakPresses() => _presses.addError(const PowerButtonFailure('broken'));

  @override
  Future<bool> isOn() async {
    _answer(PowerButtonMethod.isOn);
    return on;
  }

  @override
  Future<void> turnOn(OngoingNotice notice) async {
    await holdAnswer?.future;
    _answer(PowerButtonMethod.turnOn);
    notices.add(notice);
    on = true;
  }

  @override
  Future<void> keepListening(OngoingNotice notice) async {
    _answer(PowerButtonMethod.keepListening);
    notices.add(notice);
  }

  @override
  Future<void> turnOff() async {
    await holdAnswer?.future;
    _answer(PowerButtonMethod.turnOff);
    on = false;
  }

  @override
  Stream<Duration> get presses => _presses.stream;

  void _answer(String method) {
    calls.add(method);
    final failure = failNext;
    if (failure != null) {
      failNext = null;
      throw failure;
    }
  }
}
