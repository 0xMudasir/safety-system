import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:safetysystem/core/platform/ongoing_notice.dart';

/// The phone refused to keep the location going in the background, or has
/// no code for it.
final class BackgroundLocationFailure implements Exception {
  const BackgroundLocationFailure(this.cause);

  final Object cause;

  @override
  String toString() => 'BackgroundLocationFailure: $cause';
}

/// Keeps the app running with the phone's location while the app is in the
/// background or closed and the phone locked (FR-24, ADR-13): on Android,
/// the app's own foreground service with the `location` type and an ongoing
/// notification (DECISIONS A3.13, D-043). It stays on after a restart of the
/// phone until it is stopped. iOS is paused (D-034), so there it isn't
/// available yet.
abstract interface class BackgroundLocation {
  /// Whether this phone has it.
  bool get isAvailable;

  /// Starts it, with [notice] showing, or shows [notice] if it runs already.
  /// Throws [BackgroundLocationFailure], for example when location isn't
  /// allowed "all the time".
  Future<void> start(OngoingNotice notice);

  /// Stops it; does nothing when it isn't running.
  Future<void> stop();
}

/// [BackgroundLocation] over the app's own Kotlin code,
/// `BackgroundLocationChannel.kt`, reached through
/// [backgroundLocationChannel].
final class PlatformBackgroundLocation implements BackgroundLocation {
  const PlatformBackgroundLocation();

  @override
  bool get isAvailable => defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<void> start(OngoingNotice notice) =>
      _call(BackgroundLocationMethod.start, notice.arguments);

  @override
  Future<void> stop() => _call(BackgroundLocationMethod.stop);

  Future<void> _call(String method, [Map<String, String>? arguments]) async {
    try {
      await backgroundLocationChannel.invokeMethod<void>(method, arguments);
    } on PlatformException catch (error) {
      throw BackgroundLocationFailure(error);
    } on MissingPluginException catch (error) {
      throw BackgroundLocationFailure(error);
    }
  }
}

/// Starts and stops location in the background.
const backgroundLocationChannel = MethodChannel(
  'com.fyp.safetysystem/background_location',
);

/// The methods on [backgroundLocationChannel].
abstract final class BackgroundLocationMethod {
  static const start = 'start';
  static const stop = 'stop';
}
