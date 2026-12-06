import 'package:safetysystem/features/account/domain/account.dart';

/// The onboarding confirmation and the emergencies and journeys kept on the
/// phone (SRS 4.4 Consent, Incident and Journey).
abstract interface class LocalOnboarding {
  /// Whether the user with Firebase UID [userId] has finished onboarding on
  /// this phone.
  Future<bool> isConfirmed(String userId);

  /// The user's backup choice (FR-57); false until they make one.
  Future<bool> profileBackupEnabled(String userId);

  /// Records that the user finished onboarding on this phone at [at].
  Future<void> confirm(String userId, DateTime at);

  /// Whether the user has an emergency or a journey going on (FR-55).
  Future<bool> hasSafetyActivity(String userId);

  /// Fires after each change to the emergencies or journeys on the phone.
  Stream<void> safetyActivityChanges();
}

/// The consent on the backend (API-05).
abstract interface class ConsentBackend {
  /// Sends [consent] through the queue, so it reaches the backend offline too
  /// (FR-44, FR-57). Throws a `QueueSaveFailure` when it can't be queued.
  Future<void> send(String userId, AccountConsent consent);
}
