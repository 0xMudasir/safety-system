import 'package:safetysystem/features/emergency/domain/incident.dart';
import 'package:safetysystem/features/emergency/domain/safety_check.dart';

/// Where the user is in the emergency state machine (SRS 4.3 State Machine).
/// A manual SOS goes straight from [NoEmergency] to [EmergencyActive], with no
/// safety check first (BR-1, CLAUDE.md §4.1). Only risk detection and journey
/// anomalies start a [SafetyCheckPending]: "I'm safe" returns to
/// [NoEmergency], and "I need help" or no answer in time goes on to
/// [EmergencyActive] (FR-5, FR-6). Confirming "I'm safe" in an emergency ends
/// it: its end time is recorded on the incident, which is the Ended state,
/// and the user is back to [NoEmergency] (FR-1).
sealed class EmergencyState {
  const EmergencyState();
}

/// Normal: no emergency is going on.
final class NoEmergency extends EmergencyState {
  const NoEmergency();

  @override
  bool operator ==(Object other) => other is NoEmergency;

  @override
  int get hashCode => (NoEmergency).hashCode;
}

/// Safety Check Pending: [check] waits for the user's answer until
/// [deadline], when it escalates (FR-5, FR-6).
final class SafetyCheckPending extends EmergencyState {
  const SafetyCheckPending({required this.check, required this.deadline});

  final SafetyCheck check;
  final DateTime deadline;

  @override
  bool operator ==(Object other) =>
      other is SafetyCheckPending &&
      other.check == check &&
      other.deadline == deadline;

  @override
  int get hashCode => Object.hash(check, deadline);
}

/// Emergency Active: [incident] has started and not ended.
final class EmergencyActive extends EmergencyState {
  const EmergencyActive({
    required this.incident,
    this.savedOnPhone = true,
    this.quiet = false,
  });

  final Incident incident;

  /// False when the incident couldn't be saved on the phone, for example
  /// because storage is full. The emergency goes on, and the user is told
  /// (FR-37).
  final bool savedOnPhone;

  /// True while an emergency started by the discreet SOS is not shown yet
  /// (FR-3): the user stays on the screen they are on, and SCR-13 shows once
  /// they come back to the app, restart it or start an SOS another way.
  final bool quiet;

  /// This emergency, shown on SCR-13.
  EmergencyActive shown() =>
      EmergencyActive(incident: incident, savedOnPhone: savedOnPhone);

  @override
  bool operator ==(Object other) =>
      other is EmergencyActive &&
      other.incident == incident &&
      other.savedOnPhone == savedOnPhone &&
      other.quiet == quiet;

  @override
  int get hashCode => Object.hash(incident, savedOnPhone, quiet);
}
