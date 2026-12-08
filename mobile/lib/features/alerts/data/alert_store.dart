import 'package:drift/drift.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/database/sos_recipients.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/features/alerts/domain/alert_sources.dart';
import 'package:safetysystem/features/alerts/domain/emergency_alert.dart';

/// [LocalAlerts] in the encrypted database: the EmergencyAlerts rows, and the
/// incident's user's contacts who get them.
final class AlertStore implements LocalAlerts {
  const AlertStore(this._database);

  final AppDatabase _database;

  @override
  Future<AlertSender?> senderOf(String incidentId) async {
    final row = await (_database.select(_database.incidents).join([
      innerJoin(
        _database.users,
        _database.users.id.equalsExp(_database.incidents.userId),
      ),
    ])..where(_database.incidents.id.equals(incidentId))).getSingleOrNull();
    if (row == null) {
      return null;
    }
    final user = row.readTable(_database.users);
    return AlertSender(userName: user.name, language: user.language);
  }

  @override
  Future<List<AlertRecipient>> recipientsOf(String incidentId) async {
    final incident = await (_database.select(
      _database.incidents,
    )..where((incident) => incident.id.equals(incidentId))).getSingleOrNull();
    if (incident == null) {
      return const [];
    }
    final contacts = await sosRecipientsOf(_database, incident.userId);
    return [
      for (final contact in contacts)
        AlertRecipient(
          trustedContactId: contact.id,
          phoneNumber: contact.phoneNumber,
        ),
    ];
  }

  /// Location evidence that was unavailable has no coordinates, so it is
  /// passed over for the latest one that has them.
  @override
  Future<LocationFix?> latestLocationOf(String incidentId) async {
    final row =
        await (_database.select(_database.evidence)
              ..where(
                (evidence) =>
                    evidence.incidentId.equals(incidentId) &
                    evidence.type.equalsValue(EvidenceType.location) &
                    evidence.latitude.isNotNull() &
                    evidence.longitude.isNotNull() &
                    evidence.accuracyMeters.isNotNull(),
              )
              ..orderBy([(evidence) => OrderingTerm.desc(evidence.recordedAt)])
              ..limit(1))
            .getSingleOrNull();
    if (row case EvidenceRow(
      latitude: final double latitude,
      longitude: final double longitude,
      accuracyMeters: final double accuracy,
    )) {
      return LocationFix(
        latitude: latitude,
        longitude: longitude,
        accuracyMeters: accuracy,
        recordedAt: row.recordedAt.toUtc(),
      );
    }
    return null;
  }

  @override
  Future<List<EmergencyAlert>> alertsOf(String incidentId) async {
    final rows = await (_database.select(
      _database.emergencyAlerts,
    )..where((alert) => alert.incidentId.equals(incidentId))).get();
    return [
      for (final row in rows)
        EmergencyAlert(
          id: row.id,
          incidentId: row.incidentId,
          trustedContactId: row.trustedContactId,
          channel: row.channel,
          status: row.status,
          attemptCount: row.attemptCount,
          createdAt: row.createdAt.toUtc(),
          lastAttemptAt: row.lastAttemptAt?.toUtc(),
          failureReason: row.failureReason,
        ),
    ];
  }

  /// One row per contact and incident: a new alert for the contact replaces
  /// the row, ID included.
  @override
  Future<void> save(EmergencyAlert alert) {
    final row = EmergencyAlertsCompanion.insert(
      id: alert.id,
      incidentId: alert.incidentId,
      trustedContactId: alert.trustedContactId,
      channel: alert.channel,
      status: alert.status,
      attemptCount: Value(alert.attemptCount),
      lastAttemptAt: Value(alert.lastAttemptAt),
      failureReason: Value(alert.failureReason),
      createdAt: alert.createdAt,
    );
    final alerts = _database.emergencyAlerts;
    return alerts.insertOne(
      row,
      onConflict: DoUpdate(
        (_) => row,
        target: [alerts.incidentId, alerts.trustedContactId],
      ),
    );
  }
}
