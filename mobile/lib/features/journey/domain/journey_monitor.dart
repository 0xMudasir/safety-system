import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/geo/geo_point.dart';
import 'package:safetysystem/core/geo/route_line.dart';
import 'package:safetysystem/core/time/clock.dart';
import 'package:safetysystem/features/journey/domain/journey_progress.dart';
import 'package:safetysystem/features/journey/domain/monitored_journey.dart';

/// Watches one journey after each reading (FR-16 to FR-19, UC-06 steps 3 to
/// 8, DECISIONS D-047):
/// - **Route deviation:** the place is farther from the route than the
///   user's deviation threshold for 3 readings in a row (A5.5, BR-3). It is
///   checked once, and again only after a reading back within the threshold.
///   A reading without a place doesn't count either way (UC-06 E1).
/// - **Arrival time:** now, plus the time the rest of the route takes at the
///   pace planned at the start (the route's travel time over its length).
///   Without a new place it is worked out from the last one, as if the user
///   hadn't moved.
/// - **Significant delay:** that arrival time is later than the one expected
///   at the start by more than the user's delay threshold (BR-4). It is
///   checked once per journey, and never at the destination.
///
/// A route it can't measure leaves all three unavailable (UC-06 E2). After
/// a restart it goes on from what the phone kept: the checks already asked
/// and the places kept since (FR-20).
final class JourneyMonitor {
  JourneyMonitor(this._journey, {required this._clock})
    : _route = RouteLine(_journey.path),
      _lastPlace = _journey.lastPlace,
      _deviationChecked = _journey.deviationAsked,
      _delayChecked = _journey.delayAsked {
    if (!_route.isUsable) {
      return;
    }
    if (_journey.deviationAsked) {
      // Off the route since that check, unless a place since says otherwise.
      _readingsOff = AppConstants.deviationConfirmationReadings;
    }
    _journey.recentPlaces.forEach(_count);
    final lastPlace = _journey.lastPlace;
    if (lastPlace != null) {
      _position = _route.locate(lastPlace);
    }
  }

  final MonitoredJourney _journey;
  final Clock _clock;
  final RouteLine _route;

  /// The last place kept, and where it is against the route.
  GeoPoint? _lastPlace;
  RoutePosition? _position;
  int _readingsOff = 0;
  bool _deviationChecked;
  bool _delayChecked;

  String get journeyId => _journey.id;

  JourneyProgress get progress => JourneyProgress(
    place: _lastPlace,
    onRoute: _position == null ? null : !_offRoute,
    distanceLeftMeters: _route.isUsable ? _distanceLeft : null,
    expectedArrival: _expectedArrival,
  );

  /// After each reading, with the [place] kept, or null when none was: the
  /// reason for a safety check to start now, if any (FR-19). A deviation
  /// comes before a delay.
  RiskEventReason? evaluate(GeoPoint? place) {
    _lastPlace = place ?? _lastPlace;
    if (!_route.isUsable) {
      return null;
    }
    if (place != null && _deviationFound(place)) {
      return RiskEventReason.routeDeviation;
    }
    return _delayFound() ? RiskEventReason.journeyDelay : null;
  }

  bool get _offRoute =>
      _readingsOff >= AppConstants.deviationConfirmationReadings;

  bool _deviationFound(GeoPoint place) {
    _count(place);
    if (!_offRoute || _deviationChecked) {
      return false;
    }
    _deviationChecked = true;
    return true;
  }

  /// Counts [place] against the route: one more reading beyond the
  /// threshold, or back within it, which starts the count again.
  void _count(GeoPoint place) {
    final position = _position = _route.locate(place);
    if (position.distanceFromRouteMeters <= _journey.deviationThresholdMeters) {
      _readingsOff = 0;
      _deviationChecked = false;
    } else {
      _readingsOff++;
    }
  }

  bool _delayFound() {
    final arrival = _expectedArrival;
    if (arrival == null || _delayChecked || _atDestination) {
      return false;
    }
    final delay = arrival.difference(_journey.expectedArrivalAt);
    if (delay <= _journey.delayThreshold) {
      return false;
    }
    _delayChecked = true;
    return true;
  }

  double get _distanceLeft =>
      _route.lengthMeters - (_position?.distanceAlongMeters ?? 0);

  bool get _atDestination => _distanceLeft <= _journey.deviationThresholdMeters;

  DateTime? get _expectedArrival {
    final plannedTime = _journey.expectedArrivalAt.difference(
      _journey.startedAt,
    );
    if (!_route.isUsable || plannedTime <= Duration.zero) {
      return null;
    }
    final timeLeft = plannedTime * (_distanceLeft / _route.lengthMeters);
    return _clock.now().toUtc().add(timeLeft);
  }
}
