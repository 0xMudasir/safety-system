import 'package:drift/drift.dart';
import 'package:safetysystem/core/database/tables/contact_tables.dart';
import 'package:safetysystem/core/domain/enums.dart';

/// SRS 4.4 Incident: the record of one emergency (FR-37).
@DataClassName('IncidentRow')
@TableIndex(name: 'incidents_started_at_index', columns: {#startedAt})
class Incidents extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get trigger => textEnum<IncidentTrigger>()();
  DateTimeColumn get startedAt => dateTime()();

  /// Null while the emergency is active; set once, when the user confirms
  /// "I'm safe".
  DateTimeColumn get endedAt => dateTime().nullable()();
  TextColumn get syncStatus => textEnum<SyncStatus>()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// SRS 4.4 Evidence: a location or a typed detail recorded for an incident.
@DataClassName('EvidenceRow')
@TableIndex(name: 'evidence_incident_id_index', columns: {#incidentId})
class Evidence extends Table {
  TextColumn get id => text()();
  TextColumn get incidentId =>
      text().references(Incidents, #id, onDelete: KeyAction.cascade)();
  TextColumn get type => textEnum<EvidenceType>()();

  /// Location evidence only, in degrees.
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();

  /// Location evidence only, in metres.
  RealColumn get accuracyMeters => real().nullable()();
  BoolColumn get locationAvailable => boolean().nullable()();

  /// Text evidence only: the SRS 4.4 attribute `text`, named apart in Dart
  /// because drift's tables already have a `text()` method.
  TextColumn get detailText => text().named('text').nullable()();
  DateTimeColumn get recordedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// SRS 4.4 IncidentShare: one trusted contact may see one incident (FR-40).
@DataClassName('IncidentShareRow')
@TableIndex(
  name: 'incident_shares_trusted_contact_id_index',
  columns: {#trustedContactId},
)
class IncidentShares extends Table {
  TextColumn get incidentId =>
      text().references(Incidents, #id, onDelete: KeyAction.cascade)();
  TextColumn get trustedContactId =>
      text().references(TrustedContacts, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get sharedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {incidentId, trustedContactId};
}

/// SRS 4.4 EmergencyAlert: one alert to one trusted contact for one incident,
/// with its delivery status (FR-27).
@DataClassName('EmergencyAlertRow')
@TableIndex(name: 'emergency_alerts_incident_id_index', columns: {#incidentId})
@TableIndex(
  name: 'emergency_alerts_trusted_contact_id_index',
  columns: {#trustedContactId},
)
@TableIndex(name: 'emergency_alerts_status_index', columns: {#status})
class EmergencyAlerts extends Table {
  TextColumn get id => text()();
  TextColumn get incidentId =>
      text().references(Incidents, #id, onDelete: KeyAction.cascade)();
  TextColumn get trustedContactId =>
      text().references(TrustedContacts, #id, onDelete: KeyAction.cascade)();
  TextColumn get channel => textEnum<AlertChannel>()();
  TextColumn get status => textEnum<AlertStatus>()();
  IntColumn get attemptCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastAttemptAt => dateTime().nullable()();
  TextColumn get failureReason => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  /// One alert per contact per incident, as on the server (DECISIONS D-017).
  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {incidentId, trustedContactId},
  ];
}
