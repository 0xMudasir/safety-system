import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/features/emergency/domain/emergency_overview.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';

/// The user's incidents as the phone keeps them, in the encrypted database
/// (FR-37).
abstract interface class LocalIncidents {
  /// The user's emergency that has started and not ended, if any.
  Future<Incident?> active(String userId);

  /// Throws when the phone can't save it, for example because storage is
  /// full.
  Future<void> save(String userId, Incident incident);

  /// Saves [evidence] only while its emergency hasn't ended, checked in the
  /// same step, so no location is kept once it has (PRV-3). Returns whether
  /// it was saved. Throws when the phone can't save it.
  Future<bool> saveLocation(LocationEvidence evidence);

  /// The newest location reading kept for [incidentId], available or not.
  Future<LocationEvidence?> latestLocation(String incidentId);

  /// The newest location kept for [incidentId] that the phone had (FR-24).
  Future<LocationEvidence?> latestKnownLocation(String incidentId);

  /// Records when the incident ended, once: an incident that has ended keeps
  /// its end time (CLAUDE.md §4.4).
  Future<void> end(String incidentId, DateTime endedAt);

  /// The overview of the user's emergency [incidentId], and again each time
  /// its contacts, alerts or locations change (FR-27).
  Stream<EmergencyOverview> watchOverview(String userId, String incidentId);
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
/// trusted contacts (FR-22, FR-23), and tells it when the emergency ends.
abstract interface class EmergencyCommunicator {
  Future<void> emergencyStarted(Incident incident);

  /// Completes once no alert about [incident] goes any more (FR-25).
  Future<void> emergencyEnded(Incident incident);
}

/// Who is told by SMS that the user is safe, and in which language (FR-1,
/// CLAUDE.md §4.16).
final class SafeAudience {
  const SafeAudience({
    required this.userName,
    required this.language,
    required this.phoneNumbers,
  });

  final String userName;
  final AppLanguage language;

  /// E.164: the active contacts selected for SOS sharing (BR-6, BR-18).
  final List<String> phoneNumbers;
}

/// The [SafeAudience] kept on the phone, so it is there offline.
abstract interface class LocalSafeAudience {
  /// Null before the user's profile is kept on this phone.
  Future<SafeAudience?> of(String userId);
}

/// The SMS that tells a contact the user is safe, in the user's language
/// (CLAUDE.md §4.16).
abstract interface class SafeTexts {
  String userSafe({required AppLanguage language, required String userName});
}
