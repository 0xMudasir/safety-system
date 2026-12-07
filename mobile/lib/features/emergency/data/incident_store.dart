import 'package:drift/drift.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/features/emergency/domain/emergency_sources.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';

/// [LocalIncidents] in the encrypted database (FR-37, SED-6).
final class IncidentStore implements LocalIncidents {
  const IncidentStore(this._database);

  final AppDatabase _database;

  @override
  Future<Incident?> active(String userId) async {
    final row =
        await (_database.select(_database.incidents)
              ..where(
                (incident) =>
                    incident.userId.equals(userId) & incident.endedAt.isNull(),
              )
              ..orderBy([(incident) => OrderingTerm.desc(incident.startedAt)])
              ..limit(1))
            .getSingleOrNull();
    return row == null
        ? null
        : Incident(
            id: row.id,
            trigger: row.trigger,
            startedAt: row.startedAt.toUtc(),
            endedAt: row.endedAt?.toUtc(),
          );
  }

  @override
  Future<void> save(String userId, Incident incident) => _database
      .into(_database.incidents)
      .insert(
        IncidentsCompanion.insert(
          id: incident.id,
          userId: userId,
          trigger: incident.trigger,
          startedAt: incident.startedAt,
          endedAt: Value(incident.endedAt),
          // TODO(I1): mark it synced once the queue has sent it (SCR-22).
          syncStatus: SyncStatus.pending,
        ),
      );

  @override
  Future<void> saveLocation(LocationEvidence evidence) {
    final fix = evidence.fix;
    return _database
        .into(_database.evidence)
        .insert(
          EvidenceCompanion.insert(
            id: evidence.id,
            incidentId: evidence.incidentId,
            type: EvidenceType.location,
            latitude: Value(fix?.latitude),
            longitude: Value(fix?.longitude),
            accuracyMeters: Value(fix?.accuracyMeters),
            locationAvailable: Value(evidence.isAvailable),
            recordedAt: evidence.recordedAt,
          ),
        );
  }
}
