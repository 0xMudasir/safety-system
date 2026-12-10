import 'package:drift/drift.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/features/journey/domain/journey.dart';
import 'package:safetysystem/features/journey/domain/journey_point.dart';
import 'package:safetysystem/features/journey/domain/journey_sources.dart';

/// [LocalJourneys] in the encrypted database (FR-13, FR-15, FR-20). The
/// route is kept as Mapbox gave it, in `polyline6`.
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

  /// The journey is checked in the same transaction as the save, so a
  /// reading that comes as the journey ends keeps nothing.
  @override
  Future<void> saveLocation(JourneyPoint point) =>
      _database.transaction(() async {
        if (!await _isActive(point.journeyId)) {
          return;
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
      });

  Future<bool> _isActive(String journeyId) async {
    final row =
        await (_database.select(_database.journeys)..where(
              (journey) =>
                  journey.id.equals(journeyId) &
                  journey.status.equalsValue(JourneyStatus.active),
            ))
            .getSingleOrNull();
    return row != null;
  }
}
