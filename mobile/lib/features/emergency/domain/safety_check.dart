import 'package:safetysystem/core/domain/enums.dart';

/// A situation that needed a safety check, and how the check ended: SRS 4.4
/// RiskEvent (FR-5, FR-6, BR-1). It starts [SafetyCheckOutcome.pending] and
/// is closed once: the user is safe, asks for help, or doesn't answer in
/// time.
final class SafetyCheck {
  const SafetyCheck({
    required this.id,
    required this.reason,
    required this.occurredAt,
    this.journeyId,
    this.outcome = SafetyCheckOutcome.pending,
    this.respondedAt,
    this.incidentId,
  });

  final String id;
  final RiskEventReason reason;

  /// The journey whose route deviation or delay started the check (FR-19);
  /// null for a check from risk detection outside a journey.
  final String? journeyId;
  final DateTime occurredAt;
  final SafetyCheckOutcome outcome;

  /// When the user answered: safe or help. Null while pending, and when
  /// nobody answered.
  final DateTime? respondedAt;

  /// The emergency the check led to: help, or no answer.
  final String? incidentId;

  /// This check, closed with [outcome].
  SafetyCheck closedAs(
    SafetyCheckOutcome outcome, {
    DateTime? respondedAt,
    String? incidentId,
  }) => SafetyCheck(
    id: id,
    reason: reason,
    occurredAt: occurredAt,
    journeyId: journeyId,
    outcome: outcome,
    respondedAt: respondedAt,
    incidentId: incidentId,
  );

  @override
  bool operator ==(Object other) =>
      other is SafetyCheck &&
      other.id == id &&
      other.reason == reason &&
      other.journeyId == journeyId &&
      other.occurredAt == occurredAt &&
      other.outcome == outcome &&
      other.respondedAt == respondedAt &&
      other.incidentId == incidentId;

  @override
  int get hashCode => Object.hash(
    id,
    reason,
    journeyId,
    occurredAt,
    outcome,
    respondedAt,
    incidentId,
  );
}
