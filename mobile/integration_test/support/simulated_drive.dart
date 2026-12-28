import 'dart:math';

import 'package:safetysystem/core/geo/geo_point.dart';
import 'package:safetysystem/core/platform/location_source.dart';

/// A reading the drive gave, and when, on the test's stopwatch.
typedef DriveAnswer = ({GeoPoint place, Duration at});

/// Recorded GPS readings replayed in real time, as the phone's location
/// services would give them during a drive (DEP-7). Before [start], the car
/// waits at the first place; after it, the place is the one reached by then,
/// a new one every [interval], staying at the last. Each reading carries the
/// time it is given.
final class SimulatedDrive implements LocationSource {
  SimulatedDrive(this._trace, {required this.interval, required this._time});

  final List<GeoPoint> _trace;

  /// How far apart the recorded readings are.
  final Duration interval;

  /// The test's stopwatch, which [answers] are timed on.
  final Stopwatch _time;

  Duration? _startedAt;

  /// Each place given for the location now, in order.
  final answers = <DriveAnswer>[];

  /// The drive starts now.
  void start() => _startedAt = _time.elapsed;

  @override
  Future<LocationFix?> current({required Duration timeLimit}) async {
    final place = _placeNow();
    answers.add((place: place, at: _time.elapsed));
    return _fixAt(place);
  }

  @override
  Future<LocationFix?> lastKnown() async => _fixAt(_placeNow());

  GeoPoint _placeNow() {
    final startedAt = _startedAt;
    if (startedAt == null) {
      return _trace.first;
    }
    final reached =
        (_time.elapsed - startedAt).inMicroseconds ~/ interval.inMicroseconds;
    return _trace[min(reached, _trace.length - 1)];
  }

  static const _accuracyMeters = 8.0;

  LocationFix _fixAt(GeoPoint place) => LocationFix(
    latitude: place.latitude,
    longitude: place.longitude,
    accuracyMeters: _accuracyMeters,
    recordedAt: DateTime.now().toUtc(),
  );
}
