import 'dart:async';

import 'package:safetysystem/core/platform/app_foreground.dart';

/// The user comes back to the app when the test says so.
final class FakeAppForeground implements AppForeground {
  final _resumed = StreamController<void>.broadcast();

  @override
  Stream<void> get resumed => _resumed.stream;

  void resume() => _resumed.add(null);
}
