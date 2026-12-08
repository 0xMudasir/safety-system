import 'dart:async';

import 'package:safetysystem/core/platform/location_source.dart';

/// The phone's location services. By default they give [fix] at once and
/// have no last known location; a test can make them answer only when it
/// says, or find no location.
final class FakeLocationSource implements LocationSource {
  /// What the phone answers; null when it finds no location.
  LocationFix? fix = LocationFix(
    latitude: 33.6844,
    longitude: 73.0479,
    accuracyMeters: 12,
    recordedAt: DateTime.utc(2026, 12, 7, 22, 31, 5),
  );

  /// While not null, an answer waits until the test completes it.
  Completer<void>? holdAnswer;

  /// The time limit of each request.
  final timeLimits = <Duration>[];

  /// The last location the phone found; null when it has none.
  LocationFix? lastKnownFix;

  /// How often the last known location was asked for.
  int lastKnownReads = 0;

  @override
  Future<LocationFix?> lastKnown() async {
    lastKnownReads++;
    return lastKnownFix;
  }

  @override
  Future<LocationFix?> current({required Duration timeLimit}) async {
    timeLimits.add(timeLimit);
    await holdAnswer?.future;
    return fix;
  }
}
