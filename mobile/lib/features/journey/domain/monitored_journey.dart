import 'package:safetysystem/core/geo/geo_point.dart';

/// A journey as its monitoring needs it (FR-16 to FR-18): the route's path,
/// when the journey started and when the user was expected at the
/// destination, the user's thresholds, the last place kept on its trail, and
/// what was already asked, so a restart neither asks again nor loses a
/// deviation under way (FR-20, D-047).
final class MonitoredJourney {
  const MonitoredJourney({
    required this.id,
    required this.path,
    required this.startedAt,
    required this.expectedArrivalAt,
    required this.deviationThresholdMeters,
    required this.delayThreshold,
    this.lastPlace,
    this.recentPlaces = const [],
    this.deviationAsked = false,
    this.delayAsked = false,
  });

  final String id;

  /// The route kept at the start, from the start to the destination.
  final List<GeoPoint> path;

  /// UTC.
  final DateTime startedAt;

  /// When the user was expected at the destination as the journey started
  /// (start + the route's travel time), UTC (FR-17).
  final DateTime expectedArrivalAt;

  /// From the user's safety preferences (BR-2, DECISIONS A5.2).
  final double deviationThresholdMeters;

  /// From the user's safety preferences (BR-2, DECISIONS A5.3).
  final Duration delayThreshold;

  /// The newest place kept for the journey; null before the first.
  final GeoPoint? lastPlace;

  /// The places to count against the route again, oldest first: those kept
  /// since the last route-deviation check of the journey, or the newest 3
  /// when there was none (A5.5).
  final List<GeoPoint> recentPlaces;

  /// Whether a route-deviation check was started for the journey.
  final bool deviationAsked;

  /// Whether a delay check was started for the journey.
  final bool delayAsked;
}
