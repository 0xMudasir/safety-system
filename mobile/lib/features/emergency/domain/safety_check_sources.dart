import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/domain/safety_check.dart';

/// The safety checks kept on the phone, and how long the user has to answer
/// one (SRS 4.4 RiskEvent and User).
abstract interface class LocalSafetyChecks {
  /// Keeps [check] for [userId], replacing what was kept for it before.
  Future<void> save(String userId, SafetyCheck check);

  /// The user's check still waiting for an answer, if any.
  Future<SafetyCheck?> pending(String userId);

  /// The user's safety check response time (BR-2, DECISIONS A5.1); null when
  /// the phone has no profile for them.
  Future<Duration?> responseTime(String userId);
}

/// Sends a safety check and its outcome to the backend (API-11).
abstract interface class SafetyCheckSync {
  Future<void> putRiskEvent(SafetyCheck check);
}

/// The notification that asks the user if they are safe, so they see the
/// check when the app is not on screen (FR-5).
abstract interface class SafetyCheckNotice {
  Future<void> show(SafetyCheckPending pending);

  /// Takes the notification of [check] away once it is answered or has
  /// escalated.
  Future<void> clear(SafetyCheck check);
}
