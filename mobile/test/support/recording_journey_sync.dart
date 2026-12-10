import 'package:safetysystem/core/sync/queued_operation_store.dart';
import 'package:safetysystem/features/journey/domain/journey_sources.dart';
import 'package:safetysystem/features/journey/domain/journey_summary.dart';

/// Keeps the journey summaries queued for the backend (API-10), in order.
final class RecordingJourneySync implements JourneySync {
  final journeys = <JourneySummary>[];

  /// Every request throws a `QueueSaveFailure`, as when the queue can't be
  /// saved.
  bool failing = false;

  @override
  Future<void> putJourney(JourneySummary journey) async {
    if (failing) {
      throw QueueSaveFailure(StateError('The queue cannot be saved.'));
    }
    journeys.add(journey);
  }
}
