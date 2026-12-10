import 'package:geolocator/geolocator.dart';
import 'package:safetysystem/core/logging/app_logger.dart';

/// One reading of the phone's location (FR-36).
final class LocationFix {
  const LocationFix({
    required this.latitude,
    required this.longitude,
    required this.accuracyMeters,
    required this.recordedAt,
  });

  /// In degrees.
  final double latitude;
  final double longitude;

  /// In metres.
  final double accuracyMeters;

  /// When the phone took the reading, in UTC.
  final DateTime recordedAt;

  static const _latitudeLimit = 90.0;
  static const _longitudeLimit = 180.0;

  /// Whether location services reported it as a usable reading: a place on
  /// Earth with a known accuracy. Android gives 0 when the accuracy is
  /// unknown (FR-15: an invalid reading is not used).
  bool get isValid =>
      latitude.abs() <= _latitudeLimit &&
      longitude.abs() <= _longitudeLimit &&
      accuracyMeters.isFinite &&
      accuracyMeters > 0;

  @override
  bool operator ==(Object other) =>
      other is LocationFix &&
      other.latitude == latitude &&
      other.longitude == longitude &&
      other.accuracyMeters == accuracyMeters &&
      other.recordedAt == recordedAt;

  @override
  int get hashCode =>
      Object.hash(latitude, longitude, accuracyMeters, recordedAt);
}

/// The phone's location services (FR-36). The location permission is given
/// during onboarding (FR-50).
abstract interface class LocationSource {
  /// The phone's location now, or null when location services can't give one
  /// within [timeLimit], are off, or aren't allowed.
  Future<LocationFix?> current({required Duration timeLimit});

  /// The last location the phone found, at once and however old, or null
  /// when it has none or location isn't allowed.
  Future<LocationFix?> lastKnown();
}

/// [LocationSource] over geolocator (DECISIONS A3.6).
final class GeolocatorLocationSource implements LocationSource {
  const GeolocatorLocationSource({required this._logger});

  final AppLogger _logger;

  @override
  Future<LocationFix?> current({required Duration timeLimit}) => _read(
    () => Geolocator.getCurrentPosition(
      locationSettings: LocationSettings(timeLimit: timeLimit),
    ),
  );

  @override
  Future<LocationFix?> lastKnown() => _read(Geolocator.getLastKnownPosition);

  Future<LocationFix?> _read(Future<Position?> Function() position) async {
    try {
      return _fixOf(await position());
    } on Exception catch (error) {
      // Only the kind of failure is logged, never a location (SEC-8).
      _logger.warn('No location from the phone: ${error.runtimeType}');
      return null;
    }
  }

  LocationFix? _fixOf(Position? position) => position == null
      ? null
      : LocationFix(
          latitude: position.latitude,
          longitude: position.longitude,
          accuracyMeters: position.accuracy,
          recordedAt: position.timestamp.toUtc(),
        );
}
