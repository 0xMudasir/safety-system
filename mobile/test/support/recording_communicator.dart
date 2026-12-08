import 'dart:async';

import 'package:safetysystem/features/emergency/domain/emergency_sources.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';

/// Stands in for M4: keeps each emergency handed over to the alerts, and
/// each one whose alerts were stopped.
final class RecordingCommunicator implements EmergencyCommunicator {
  final started = <Incident>[];
  final ended = <Incident>[];

  /// Stopping the alerts throws this.
  Exception? endFailure;

  /// While not null, stopping the alerts finishes only when the test
  /// completes it.
  Completer<void>? holdEnd;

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

  @override
  Future<void> emergencyEnded(Incident incident) async {
    ended.add(incident);
    await holdEnd?.future;
    final failure = endFailure;
    if (failure != null) {
      throw failure;
    }
  }
}
