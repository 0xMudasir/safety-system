import 'package:safetysystem/features/emergency/domain/incident.dart';

/// Where the user is in the emergency state machine (SRS 4.3 State Machine).
/// A manual SOS goes straight from [NoEmergency] to [EmergencyActive], with no
/// safety check first (BR-1, CLAUDE.md §4.1). Confirming "I'm safe" ends the
/// emergency: its end time is recorded on the incident, which is the Ended
/// state, and the user is back to [NoEmergency] (FR-1).
sealed class EmergencyState {
  // TODO(E3): Safety Check Pending, between Normal and Emergency Active.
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

/// Emergency Active: [incident] has started and not ended.
final class EmergencyActive extends EmergencyState {
  const EmergencyActive({required this.incident, this.savedOnPhone = true});

  final Incident incident;

  /// False when the incident couldn't be saved on the phone, for example
  /// because storage is full. The emergency goes on, and the user is told
  /// (FR-37).
  final bool savedOnPhone;

  @override
  bool operator ==(Object other) =>
      other is EmergencyActive &&
      other.incident == incident &&
      other.savedOnPhone == savedOnPhone;

  @override
  int get hashCode => Object.hash(incident, savedOnPhone);
}
