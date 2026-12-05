/// The enumerations of the SRS 4.4 data dictionary, shared by the features and
/// the local database. The database stores each value by its Dart name, so a
/// value is never renamed without a database migration.
library;

/// User.accountStatus.
enum AccountStatus { active, suspended }

/// User.platform.
enum DevicePlatform { android, ios }

/// TrustedContact.status.
enum ContactStatus { invitePending, inviteFailed, active }

/// Journey.status.
enum JourneyStatus { active, ended }

/// RiskEvent.reason: why a safety check started (BR-1).
enum RiskEventReason { riskThreshold, routeDeviation, journeyDelay }

/// RiskEvent.outcome: how the safety check ended.
enum SafetyCheckOutcome { pending, safe, help, noResponse }

/// Incident.trigger: how the emergency started.
enum IncidentTrigger { manual, hardware, discreet, risk, safetyCheck }

/// Incident.syncStatus (device only).
enum SyncStatus { pending, synced }

/// Evidence.type.
enum EvidenceType { location, textDetail }

/// EmergencyAlert.channel.
enum AlertChannel { push, sms }

/// EmergencyAlert.status (FR-27).
enum AlertStatus { pending, successful, failed, retrying }

/// QueuedOperation.type.
enum OperationType {
  syncJourney,
  syncIncident,
  sendAlert,
  shareChange,
  settingsChange,
  contactChange,
  profileBackup,
}

/// QueuedOperation.priority: emergency operations are sent first (FR-48).
enum OperationPriority { emergency, normal }

/// QueuedOperation.status: `failed` means the backend refused it; it is set
/// aside until the connection comes back or the app restarts (DECISIONS D-025).
enum OperationStatus { queued, sending, failed }
