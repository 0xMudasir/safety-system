import 'package:safetysystem/core/sync/queued_operation_store.dart';
import 'package:safetysystem/features/journey/domain/journey.dart';
import 'package:safetysystem/features/journey/domain/journey_sources.dart';

/// Keeps the journeys queued for the backend (API-10), in order.
final class RecordingJourneySync implements JourneySync {
  final journeys = <Journey>[];

  /// Every request throws a `QueueSaveFailure`, as when the queue can't be
  /// saved.
  bool failing = false;

  @override
  Future<void> putJourney(Journey journey) async {
    if (failing) {
      throw QueueSaveFailure(StateError('The queue cannot be saved.'));
    }
    journeys.add(journey);
  }
}
