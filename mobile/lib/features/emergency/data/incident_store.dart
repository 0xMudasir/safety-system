import 'package:drift/drift.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/database/sos_recipients.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/features/emergency/domain/emergency_overview.dart';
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
  Future<bool> saveLocation(LocationEvidence evidence) =>
      _database.transaction(() async {
        if (!await _isActive(evidence.incidentId)) {
          return false;
        }
        final fix = evidence.fix;
        await _database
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
        return true;
      });

  @override
  Future<LocationEvidence?> latestLocation(String incidentId) =>
      _latestLocation(incidentId, knownOnly: false);

  @override
  Future<LocationEvidence?> latestKnownLocation(String incidentId) =>
      _latestLocation(incidentId, knownOnly: true);

  @override
  Future<void> end(String incidentId, DateTime endedAt) =>
      (_database.update(_database.incidents)..where(
            (incident) =>
                incident.id.equals(incidentId) & incident.endedAt.isNull(),
          ))
          .write(IncidentsCompanion(endedAt: Value(endedAt)));

  /// Read again on drift's notice of each write to the three tables. A
  /// watched query would do too, but it leaves a timer behind when it is
  /// cancelled.
  @override
  Stream<EmergencyOverview> watchOverview(
    String userId,
    String incidentId,
  ) async* {
    yield await _overview(userId, incidentId);
    final changes = _database.tableUpdates(
      TableUpdateQuery.onAllTables([
        _database.trustedContacts,
        _database.emergencyAlerts,
        _database.evidence,
      ]),
    );
    await for (final _ in changes) {
      yield await _overview(userId, incidentId);
    }
  }

  Future<EmergencyOverview> _overview(String userId, String incidentId) async {
    final recipients = await sosRecipientsOf(_database, userId);
    final alerts = await (_database.select(
      _database.emergencyAlerts,
    )..where((alert) => alert.incidentId.equals(incidentId))).get();
    final alertOf = {for (final alert in alerts) alert.trustedContactId: alert};
    return EmergencyOverview(
      alerts: [
        for (final contact in recipients)
          ContactAlert(
            contactName: contact.contactName,
            channel: alertOf[contact.id]?.channel,
            status: alertOf[contact.id]?.status ?? AlertStatus.pending,
          ),
      ],
      location: await latestLocation(incidentId),
    );
  }

  Future<bool> _isActive(String incidentId) async {
    final incident =
        await (_database.select(_database.incidents)..where(
              (incident) =>
                  incident.id.equals(incidentId) & incident.endedAt.isNull(),
            ))
            .getSingleOrNull();
    return incident != null;
  }

  /// The newest location reading of [incidentId]; with [knownOnly], the
  /// newest the phone had.
  Future<LocationEvidence?> _latestLocation(
    String incidentId, {
    required bool knownOnly,
  }) async {
    final row =
        await (_database.select(_database.evidence)
              ..where(
                (evidence) =>
                    evidence.incidentId.equals(incidentId) &
                    evidence.type.equalsValue(EvidenceType.location) &
                    (knownOnly
                        ? evidence.locationAvailable.equals(true)
                        : const Constant(true)),
              )
              ..orderBy([(evidence) => OrderingTerm.desc(evidence.recordedAt)])
              ..limit(1))
            .getSingleOrNull();
    return row == null
        ? null
        : LocationEvidence(
            id: row.id,
            incidentId: row.incidentId,
            fix: _fixOf(row),
            recordedAt: row.recordedAt.toUtc(),
          );
  }

  /// [saveLocation] keeps coordinates only for a location the phone had, so
  /// a row without them is a location that was unavailable (FR-36).
  LocationFix? _fixOf(EvidenceRow row) {
    final (latitude, longitude, accuracy) = (
      row.latitude,
      row.longitude,
      row.accuracyMeters,
    );
    return latitude != null && longitude != null && accuracy != null
        ? LocationFix(
            latitude: latitude,
            longitude: longitude,
            accuracyMeters: accuracy,
            recordedAt: row.recordedAt.toUtc(),
          )
        : null;
  }
}
