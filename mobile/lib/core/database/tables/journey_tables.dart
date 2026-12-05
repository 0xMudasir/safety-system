import 'package:drift/drift.dart';
import 'package:safetysystem/core/database/tables/incident_tables.dart';
import 'package:safetysystem/core/domain/enums.dart';

/// SRS 4.4 Journey: one monitored journey. The backend receives only its
/// summary; the route stays on the phone.
@DataClassName('JourneyRow')
@TableIndex(name: 'journeys_started_at_index', columns: {#startedAt})
class Journeys extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get destinationName => text()();

  /// Degrees.
  RealColumn get destinationLatitude => real()();
  RealColumn get destinationLongitude => real()();

  /// The encoded driving route taken at the start (device only).
  TextColumn get plannedRoute => text()();

  /// Device only.
  DateTimeColumn get expectedArrivalAt => dateTime()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  TextColumn get status => textEnum<JourneyStatus>()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// SRS 4.4 JourneyLocation: one point of a journey's trail. The trail never
/// leaves the phone and is deleted 30 days after the journey ends.
@DataClassName('JourneyLocationRow')
@TableIndex(name: 'journey_locations_journey_id_index', columns: {#journeyId})
class JourneyLocations extends Table {
  TextColumn get id => text()();
  TextColumn get journeyId =>
      text().references(Journeys, #id, onDelete: KeyAction.cascade)();

  /// Degrees.
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();

  /// Metres.
  RealColumn get accuracyMeters => real()();
  DateTimeColumn get recordedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// SRS 4.4 RiskEvent: a situation that needed a safety check, and its outcome.
@DataClassName('RiskEventRow')
@TableIndex(name: 'risk_events_journey_id_index', columns: {#journeyId})
@TableIndex(name: 'risk_events_incident_id_index', columns: {#incidentId})
class RiskEvents extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get journeyId => text().nullable().references(
    Journeys,
    #id,
    onDelete: KeyAction.cascade,
  )();

  /// Set when the safety check led to an emergency.
  TextColumn get incidentId => text().nullable().references(
    Incidents,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get reason => textEnum<RiskEventReason>()();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get outcome => textEnum<SafetyCheckOutcome>()();
  DateTimeColumn get respondedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
