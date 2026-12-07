import 'dart:async';

/// Starts a timer; tests pass their own to control time.
typedef TimerStarter = Timer Function(Duration wait, void Function() onEnd);
