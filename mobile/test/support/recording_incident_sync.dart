import 'package:safetysystem/core/sync/queued_operation_store.dart';
import 'package:safetysystem/features/emergency/domain/emergency_sources.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';

/// Keeps the incidents and evidence queued for the backend, in order.
final class RecordingIncidentSync implements IncidentSync {
  /// API-12 requests queued.
  final incidents = <Incident>[];

  /// API-13 location evidence queued.
  final locations = <LocationEvidence>[];

  /// Every request throws a `QueueSaveFailure`, as when the queue can't be
  /// saved.
  bool failing = false;

  @override
  Future<void> putIncident(Incident incident) async {
    _check();
    incidents.add(incident);
  }

  @override
  Future<void> putLocation(LocationEvidence evidence) async {
    _check();
    locations.add(evidence);
  }

  void _check() {
    if (failing) {
      throw QueueSaveFailure(StateError('The queue cannot be saved.'));
    }
  }
}
