import 'dart:async';

import 'package:flutter/widgets.dart';

/// Tells when the user comes back to the app (FR-3, FR-55).
abstract interface class AppForeground {
  /// Fires each time the app returns to the foreground, also after a dialog
  /// that only covered it, such as a permission request.
  Stream<void> get resumed;

  /// Fires each time the app returns to the foreground after it was out of
  /// view: behind another app, the home screen or the lock screen.
  Stream<void> get shown;
}

/// [AppForeground] from Flutter's app lifecycle.
final class LifecycleAppForeground implements AppForeground {
  LifecycleAppForeground() {
    _listener = AppLifecycleListener(onStateChange: _changed);
  }

  final _resumed = StreamController<void>.broadcast();
  final _shown = StreamController<void>.broadcast();
  late final AppLifecycleListener _listener;
  var _wasOutOfView = false;

  @override
  Stream<void> get resumed => _resumed.stream;

  @override
  Stream<void> get shown => _shown.stream;

  void _changed(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _resumed.add(null);
        if (_wasOutOfView) {
          _wasOutOfView = false;
          _shown.add(null);
        }
      case AppLifecycleState.hidden ||
          AppLifecycleState.paused ||
          AppLifecycleState.detached:
        _wasOutOfView = true;
      case AppLifecycleState.inactive:
        break;
    }
  }

  void dispose() {
    _listener.dispose();
    unawaited(_resumed.close());
    unawaited(_shown.close());
  }
}
