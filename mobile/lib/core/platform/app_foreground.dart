import 'dart:async';

import 'package:flutter/widgets.dart';

/// Tells when the user comes back to the app from another app or the phone's
/// settings (FR-55).
abstract interface class AppForeground {
  /// Fires each time the app returns to the foreground.
  Stream<void> get resumed;
}

/// [AppForeground] from Flutter's app lifecycle.
final class LifecycleAppForeground implements AppForeground {
  LifecycleAppForeground() {
    _listener = AppLifecycleListener(onResume: () => _resumed.add(null));
  }

  final _resumed = StreamController<void>.broadcast();
  late final AppLifecycleListener _listener;

  @override
  Stream<void> get resumed => _resumed.stream;

  void dispose() {
    _listener.dispose();
    unawaited(_resumed.close());
  }
}
