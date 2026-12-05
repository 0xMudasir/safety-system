import 'package:drift/drift.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/database/tables/account_tables.dart';
import 'package:safetysystem/core/database/tables/contact_tables.dart';
import 'package:safetysystem/core/database/tables/incident_tables.dart';
import 'package:safetysystem/core/database/tables/journey_tables.dart';
import 'package:safetysystem/core/database/tables/sync_tables.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';

part 'app_database.g.dart';

/// The app's local database (CON-2, ADR-3): the SRS 4.4 device-side entities.
/// It is the app's main store, so everything works offline; it is opened
/// encrypted by `openEncryptedDatabase`.
@DriftDatabase(
  tables: [
    Users,
    Consents,
    TrustedContacts,
    Journeys,
    JourneyLocations,
    RiskEvents,
    Incidents,
    Evidence,
    IncidentShares,
    EmergencyAlerts,
    QueuedOperations,
    LearnedProfiles,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Raise this with every schema change, and add its step to [migration].
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    // SQLite leaves foreign keys off unless every connection turns them on.
    beforeOpen: (details) => customStatement('PRAGMA foreign_keys = ON'),
  );

  /// Deletes the location points of the journeys that ended more than 30 days
  /// before [now] (SRS 4.4 Storage and Retention); returns how many it deleted.
  /// The journeys themselves are kept.
  Future<int> deleteExpiredJourneyLocations(DateTime now) {
    final cutoff = now.subtract(AppConstants.journeyTrailRetention);
    final expiredJourneys = selectOnly(journeys)
      ..addColumns([journeys.id])
      ..where(journeys.endedAt.isSmallerThanValue(cutoff));
    final expiredLocations = delete(journeyLocations)
      ..where((location) => location.journeyId.isInQuery(expiredJourneys));
    return expiredLocations.go();
  }
}
