import 'dart:async';

import 'package:safetysystem/core/platform/app_foreground.dart';

/// The user comes back to the app when the test says so.
final class FakeAppForeground implements AppForeground {
  final _resumed = StreamController<void>.broadcast();
  final _shown = StreamController<void>.broadcast();

  @override
  Stream<void> get resumed => _resumed.stream;

  @override
  Stream<void> get shown => _shown.stream;

  /// Back from another app, the home screen or the lock screen.
  void resume() {
    _resumed.add(null);
    _shown.add(null);
  }

  /// A dialog that only covered the app closes.
  void resumeAfterDialog() => _resumed.add(null);
}
