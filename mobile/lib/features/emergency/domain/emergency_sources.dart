import 'package:safetysystem/features/emergency/domain/incident.dart';

/// The user's incidents as the phone keeps them, in the encrypted database
/// (FR-37).
abstract interface class LocalIncidents {
  /// The user's emergency that has started and not ended, if any.
  Future<Incident?> active(String userId);

  /// Throws when the phone can't save it, for example because storage is
  /// full.
  Future<void> save(String userId, Incident incident);

  Future<void> saveLocation(LocationEvidence evidence);
}

/// Sends incidents to the backend through the queue, emergency first, so they
/// go when the phone is online, now or later (FR-39, FR-48).
abstract interface class IncidentSync {
  /// API-12. Throws a `QueueSaveFailure` when it can't be queued.
  Future<void> putIncident(Incident incident);

  /// API-13. Throws a `QueueSaveFailure` when it can't be queued.
  Future<void> putLocation(LocationEvidence evidence);
}

/// Where M1 hands a started emergency over to M4, which tells the user's
/// trusted contacts (FR-22, FR-23).
abstract interface class EmergencyCommunicator {
  Future<void> emergencyStarted(Incident incident);
}
