import 'package:safetysystem/core/geo/geo_point.dart';
import 'package:safetysystem/core/ids/id_generator.dart';
import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/core/time/clock.dart';
import 'package:safetysystem/features/account/domain/auth_service.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/domain/journey.dart';
import 'package:safetysystem/features/journey/domain/journey_sources.dart';
import 'package:safetysystem/features/journey/domain/planned_route.dart';
import 'package:safetysystem/features/journey/domain/route_source.dart';

/// Starts monitored journeys (FR-13, UC-05). The driving route is taken when
/// the journey starts and kept on the phone with it, so monitoring then
/// works without internet (ADR-9); without a route, no journey starts.
final class JourneyService {
  JourneyService({
    required this._auth,
    required this._local,
    required this._routes,
    required this._ids,
    required this._clock,
    required this._logger,
  });

  final AuthService _auth;
  final LocalJourneys _local;
  final RouteSource _routes;
  final IdGenerator _ids;
  final Clock _clock;
  final AppLogger _logger;

  /// The driving route [from] the user's location to [destination]. Throws a
  /// [RouteFailure] when there is none. A request the service refuses is
  /// logged, as it means the app is set up wrongly; one that can't reach it
  /// is not, as the user is told to connect.
  Future<PlannedRoute> routeTo(
    Destination destination, {
    required GeoPoint from,
  }) async {
    try {
      return await _routes.drivingRoute(
        from: from,
        to: GeoPoint(destination.latitude, destination.longitude),
      );
    } on RouteUnavailable catch (failure, stackTrace) {
      _logger.error('The driving route was refused', failure, stackTrace);
      rethrow;
    }
  }

  /// Starts a journey to [destination] along [route], kept on the phone. The
  /// user is expected there the route's travel time from now (FR-17). While
  /// a journey goes on, no other starts, and null is returned.
  Future<Journey?> start(Destination destination, PlannedRoute route) async {
    final userId = _signedInUserId();
    if (await _local.hasActive(userId)) {
      return null;
    }
    final startedAt = _clock.now().toUtc();
    final journey = Journey(
      id: _ids.newId(),
      destination: destination,
      route: route,
      startedAt: startedAt,
      expectedArrivalAt: startedAt.add(route.travelTime),
    );
    await _local.save(userId, journey);
    _logger.info('Journey started');
    return journey;
  }

  String _signedInUserId() =>
      _auth.currentUser?.id ??
      (throw StateError('Journeys are kept only while signed in.'));
}
