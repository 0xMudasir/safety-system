import 'package:drift/drift.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/features/journey/domain/journey.dart';
import 'package:safetysystem/features/journey/domain/journey_sources.dart';

/// [LocalJourneys] in the encrypted database (FR-13, FR-20). The route is
/// kept as Mapbox gave it, in `polyline6`.
final class JourneyStore implements LocalJourneys {
  const JourneyStore(this._database);

  final AppDatabase _database;

  @override
  Future<bool> hasActive(String userId) async {
    final row =
        await (_database.select(_database.journeys)
              ..where(
                (journey) =>
                    journey.userId.equals(userId) &
                    journey.status.equalsValue(JourneyStatus.active),
              )
              ..limit(1))
            .getSingleOrNull();
    return row != null;
  }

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
}
