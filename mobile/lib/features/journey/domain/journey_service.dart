import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/geo/geo_point.dart';
import 'package:safetysystem/core/ids/id_generator.dart';
import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/core/logging/run_isolated.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/core/time/clock.dart';
import 'package:safetysystem/features/account/domain/auth_service.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/domain/journey.dart';
import 'package:safetysystem/features/journey/domain/journey_monitor.dart';
import 'package:safetysystem/features/journey/domain/journey_overview.dart';
import 'package:safetysystem/features/journey/domain/journey_point.dart';
import 'package:safetysystem/features/journey/domain/journey_sources.dart';
import 'package:safetysystem/features/journey/domain/journey_summary.dart';
import 'package:safetysystem/features/journey/domain/planned_route.dart';
import 'package:safetysystem/features/journey/domain/route_source.dart';

/// Starts and ends monitored journeys, keeps their trail and gives what
/// their monitoring needs (FR-13 to FR-18, UC-05, UC-06). The driving route
/// is taken when the journey starts and kept on the phone with it, so
/// monitoring then works without internet (ADR-9); without a route, no
/// journey starts.
final class JourneyService {
  JourneyService({
    required this._auth,
    required this._local,
    required this._routes,
    required this._location,
    required this._sync,
    required this._ids,
    required this._clock,
    required this._logger,
  });

  final AuthService _auth;
  final LocalJourneys _local;
  final RouteSource _routes;
  final LocationSource _location;
  final JourneySync _sync;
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

  /// Starts a journey to [destination] along [route], kept on the phone, and
  /// queues its summary for the backend (FR-21, D-047). The user is expected
  /// there the route's travel time from now (FR-17). While a journey goes
  /// on, no other starts, and null is returned.
  Future<Journey?> start(Destination destination, PlannedRoute route) async {
    final userId = _signedInUserId();
    if (await _local.activeId(userId) != null) {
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
    await runIsolated(
      _logger,
      () => _sync.putJourney(journey.summary),
      'The journey could not be queued for the backend',
    );
    return journey;
  }

  /// "End journey" (FR-14): the end is kept on the phone, once, which stops
  /// the journey's tracking, and its summary is queued for the backend with
  /// the end time (FR-20, FR-21). The queue sends it after the safety checks
  /// the journey led to, and offline, when the connection comes back
  /// (DECISIONS D-048). Returns false when the end couldn't be kept, which is
  /// logged, so the journey goes on and the user can try again; a journey
  /// that has already ended counts as ended.
  Future<bool> end(String journeyId) async {
    final JourneySummary? ended;
    try {
      ended = await _local.end(journeyId, _clock.now().toUtc());
    } on Exception catch (failure, stackTrace) {
      _logger.error(
        'The end of a journey could not be kept',
        failure,
        stackTrace,
      );
      return false;
    }
    if (ended case final summary?) {
      _logger.info('Journey ended');
      await runIsolated(
        _logger,
        () => _sync.putJourney(summary),
        'The end of a journey could not be queued for the backend',
      );
    }
    return true;
  }

  /// The ID of the signed-in user's journey going on, kept on the phone, so
  /// it goes on after the app restarts (FR-20); null when there is none or
  /// no one is signed in.
  Future<String?> activeJourneyId() async {
    final userId = _auth.currentUser?.id;
    return userId == null ? null : _local.activeId(userId);
  }

  /// The journey going on, read again after each change to the journeys
  /// kept on the phone, such as one starting or ending, in order. A read
  /// that fails is logged, and the next change reads it again (BR-14).
  Stream<String?> activeJourneyIds() => _local
      .changes()
      .asyncMap((_) => activeJourneyId())
      .handleError(
        (Object failure, StackTrace stackTrace) => _logger.error(
          'The journey going on could not be read',
          failure,
          stackTrace,
        ),
        test: (failure) => failure is Exception,
      );

  /// One reading of the user's location during the journey [journeyId], kept
  /// on the phone only (FR-15, FR-20); returns the place kept, or null. A
  /// location the phone doesn't give in time, or doesn't report as valid,
  /// isn't used, and the next reading tries again (UC-06 E1). Nothing is kept
  /// once the journey has ended. A failure is logged, and the journey goes on
  /// (BR-14).
  Future<GeoPoint?> recordLocation(String journeyId) async {
    try {
      return await _recordLocation(journeyId);
    } on Exception catch (failure, stackTrace) {
      _logger.error(
        'The location of a journey could not be kept',
        failure,
        stackTrace,
      );
      return null;
    }
  }

  Future<GeoPoint?> _recordLocation(String journeyId) async {
    final fix = await _location.current(
      timeLimit: AppConstants.journeyLocationTimeLimit,
    );
    if (fix == null || !fix.isValid) {
      return null;
    }
    final kept = await _local.saveLocation(
      JourneyPoint(id: _ids.newId(), journeyId: journeyId, fix: fix),
    );
    return kept ? GeoPoint(fix.latitude, fix.longitude) : null;
  }

  /// The monitoring of the journey [journeyId], from its route, its times,
  /// the user's thresholds and the newest place on its trail (FR-16 to
  /// FR-18); null once it has ended, or when it can't be read, which is
  /// logged.
  Future<JourneyMonitor?> monitorOf(String journeyId) async {
    try {
      final journey = await _local.monitored(journeyId);
      return journey == null ? null : JourneyMonitor(journey, clock: _clock);
    } on Exception catch (failure, stackTrace) {
      _logger.error(
        'The journey could not be read for its monitoring',
        failure,
        stackTrace,
      );
      return null;
    }
  }

  /// The journey [journeyId] as SCR-11 and Home show it; null once it has
  /// ended, or when it can't be read, which is logged.
  Future<JourneyOverview?> overviewOf(String journeyId) async {
    try {
      return await _local.overview(journeyId);
    } on Exception catch (failure, stackTrace) {
      _logger.error('The journey could not be read', failure, stackTrace);
      return null;
    }
  }

  String _signedInUserId() =>
      _auth.currentUser?.id ??
      (throw StateError('Journeys are kept only while signed in.'));
}
