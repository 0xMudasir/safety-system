import 'dart:async';

import 'package:safetysystem/features/emergency/domain/emergency_sources.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';

/// Stands in for M4: keeps each emergency handed over to the alerts.
final class RecordingCommunicator implements EmergencyCommunicator {
  final started = <Incident>[];

  /// Each hand-over throws this, as when the alerts fail.
  Exception? failure;

  /// While not null, a hand-over finishes only when the test completes it.
  Completer<void>? holdAnswer;

  @override
  Future<void> emergencyStarted(Incident incident) async {
    started.add(incident);
    await holdAnswer?.future;
    final failure = this.failure;
    if (failure != null) {
      throw failure;
    }
  }
}
