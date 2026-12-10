import 'package:drift/drift.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/geo/geo_point.dart';
import 'package:safetysystem/core/geo/polyline.dart';
import 'package:safetysystem/features/journey/domain/journey.dart';
import 'package:safetysystem/features/journey/domain/journey_overview.dart';
import 'package:safetysystem/features/journey/domain/journey_point.dart';
import 'package:safetysystem/features/journey/domain/journey_sources.dart';
import 'package:safetysystem/features/journey/domain/journey_summary.dart';
import 'package:safetysystem/features/journey/domain/monitored_journey.dart';

/// [LocalJourneys] in the encrypted database (FR-13 to FR-15, FR-20). The
/// route is kept as Mapbox gave it, in `polyline6`, and read back for the
/// journey's monitoring (FR-16, FR-17) and for SCR-11.
final class JourneyStore implements LocalJourneys {
  const JourneyStore(this._database);

  final AppDatabase _database;

  @override
  Future<String?> activeId(String userId) async {
    final row =
        await (_database.select(_database.journeys)
              ..where(
                (journey) =>
                    journey.userId.equals(userId) &
                    journey.status.equalsValue(JourneyStatus.active),
              )
              ..limit(1))
            .getSingleOrNull();
    return row?.id;
  }

  /// Drift's notice of each write to the journeys. A watched query would do
  /// too, but it leaves a timer behind when it is cancelled.
  @override
  Stream<void> changes() => _database.tableUpdates(
    TableUpdateQuery.onAllTables([_database.journeys]),
  );

  @override
  Future<void> save(String userId, Journey journey) => _database
      .into(_database.journeys)
      .insert(
        JourneysCompanion.insert(
          id: journey.id,
          userId: userId,
          destinationName: journey.destination.name,
          destinationLatitude: journey.destination.latitude,
          destinationLongitude: journey.destination.longitude,
          plannedRoute: journey.route.encoded,
          expectedArrivalAt: journey.expectedArrivalAt,
          startedAt: journey.startedAt,
          status: JourneyStatus.active,
        ),
      );

  /// Checked and changed in one transaction, so the end time is set once.
  @override
  Future<JourneySummary?> end(String journeyId, DateTime endedAt) =>
      _database.transaction(() async {
        final journey = await _activeRow(journeyId);
        if (journey == null) {
          return null;
        }
        await (_database.update(
          _database.journeys,
        )..where((row) => row.id.equals(journeyId))).write(
          JourneysCompanion(
            endedAt: Value(endedAt),
            status: const Value(JourneyStatus.ended),
          ),
        );
        return JourneySummary(
          id: journey.id,
          destinationName: journey.destinationName,
          destination: _destinationOf(journey),
          startedAt: journey.startedAt,
          endedAt: endedAt,
        );
      });

  @override
  Future<JourneyOverview?> overview(String journeyId) async {
    final journey = await _activeRow(journeyId);
    return journey == null
        ? null
        : JourneyOverview(
            id: journey.id,
            destinationName: journey.destinationName,
            destination: _destinationOf(journey),
            path: decodePolyline6(journey.plannedRoute),
            expectedArrivalAt: journey.expectedArrivalAt,
          );
  }

  /// The journey is checked in the same transaction as the save, so a
  /// reading that comes as the journey ends keeps nothing.
  @override
  Future<bool> saveLocation(JourneyPoint point) =>
      _database.transaction(() async {
        if (await _activeRow(point.journeyId) == null) {
          return false;
        }
        final fix = point.fix;
        await _database
            .into(_database.journeyLocations)
            .insert(
              JourneyLocationsCompanion.insert(
                id: point.id,
                journeyId: point.journeyId,
                latitude: fix.latitude,
                longitude: fix.longitude,
                accuracyMeters: fix.accuracyMeters,
                recordedAt: fix.recordedAt,
              ),
            );
        return true;
      });

  @override
  Future<MonitoredJourney?> monitored(String journeyId) async {
    final journey = await _activeRow(journeyId);
    if (journey == null) {
      return null;
    }
    final user = await (_database.select(
      _database.users,
    )..where((user) => user.id.equals(journey.userId))).getSingle();
    final asked = await (_database.select(
      _database.riskEvents,
    )..where((check) => check.journeyId.equals(journeyId))).get();
    final lastDeviationAt = ([
      for (final check in asked)
        if (check.reason == RiskEventReason.routeDeviation) check.occurredAt,
    ]..sort()).lastOrNull;
    final newest = await _newestPoints(journeyId, 1);
    final recent = lastDeviationAt == null
        ? (await _newestPoints(
            journeyId,
            AppConstants.deviationConfirmationReadings,
          )).reversed
        : await _pointsAfter(journeyId, lastDeviationAt);
    return MonitoredJourney(
      id: journey.id,
      path: decodePolyline6(journey.plannedRoute),
      startedAt: journey.startedAt,
      expectedArrivalAt: journey.expectedArrivalAt,
      deviationThresholdMeters: user.routeDeviationMeters.toDouble(),
      delayThreshold: Duration(minutes: user.delayThresholdMinutes),
      lastPlace: newest.isEmpty ? null : _placeOf(newest.single),
      recentPlaces: [for (final point in recent) _placeOf(point)],
      deviationAsked: lastDeviationAt != null,
      delayAsked: asked.any(
        (check) => check.reason == RiskEventReason.journeyDelay,
      ),
    );
  }

  /// The [count] newest points of the journey's trail, newest first.
  Future<List<JourneyLocationRow>> _newestPoints(String journeyId, int count) =>
      (_database.select(_database.journeyLocations)
            ..where((point) => point.journeyId.equals(journeyId))
            ..orderBy([(point) => OrderingTerm.desc(point.recordedAt)])
            ..limit(count))
          .get();

  /// The points of the journey's trail kept after [time], oldest first.
  Future<List<JourneyLocationRow>> _pointsAfter(
    String journeyId,
    DateTime time,
  ) =>
      (_database.select(_database.journeyLocations)
            ..where(
              (point) =>
                  point.journeyId.equals(journeyId) &
                  point.recordedAt.isBiggerThanValue(time),
            )
            ..orderBy([(point) => OrderingTerm.asc(point.recordedAt)]))
          .get();

  static GeoPoint _placeOf(JourneyLocationRow point) =>
      GeoPoint(point.latitude, point.longitude);

  static GeoPoint _destinationOf(JourneyRow journey) =>
      GeoPoint(journey.destinationLatitude, journey.destinationLongitude);

  Future<JourneyRow?> _activeRow(String journeyId) =>
      (_database.select(_database.journeys)..where(
            (journey) =>
                journey.id.equals(journeyId) &
                journey.status.equalsValue(JourneyStatus.active),
          ))
          .getSingleOrNull();
}
