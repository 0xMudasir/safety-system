import 'package:flutter/services.dart';
import 'package:safetysystem/core/platform/background_location.dart';
import 'package:safetysystem/core/platform/ongoing_notice.dart';

/// The phone's background location. It records each start, with its
/// notice, and each stop; a test can make the next call fail, or make it
/// unavailable, as on iOS.
final class FakeBackgroundLocation implements BackgroundLocation {
  @override
  bool isAvailable = true;

  /// Whether it runs now.
  bool running = false;

  /// The notice of each start, in order.
  final notices = <OngoingNotice>[];

  /// How often it was stopped.
  int stops = 0;

  /// While true, the next call fails, as when location isn't allowed.
  bool failNext = false;

  @override
  Future<void> start(OngoingNotice notice) async {
    _failIfAsked();
    notices.add(notice);
    running = true;
  }

  @override
  Future<void> stop() async {
    _failIfAsked();
    stops++;
    running = false;
  }

  void _failIfAsked() {
    if (failNext) {
      failNext = false;
      throw BackgroundLocationFailure(PlatformException(code: 'not_allowed'));
    }
  }
}
