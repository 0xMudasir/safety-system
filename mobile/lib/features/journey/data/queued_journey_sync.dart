import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/network/api_paths.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/sync/sync_queue.dart';
import 'package:safetysystem/features/journey/domain/journey_sources.dart';
import 'package:safetysystem/features/journey/domain/journey_summary.dart';

/// [JourneySync] through the queue (API-10, FR-21). The journey is queued
/// when it starts, so it reaches the backend before the safety checks it
/// leads to, which name it (API-11, DECISIONS D-047), and again when it
/// ends. The queue keeps the order: an end queued while the start still
/// waits takes the start's place, ahead of the checks, and one queued after
/// the start was sent goes after them (D-048). The request names the journey
/// by the ID the phone made, so sending it again does no harm (BR-13).
final class QueuedJourneySync implements JourneySync {
  const QueuedJourneySync(this._queue);

  final SyncQueue _queue;

  @override
  Future<void> putJourney(JourneySummary journey) => _queue.enqueue(
    id: journeyOperationId(journey.id),
    type: OperationType.syncJourney,
    priority: OperationPriority.normal,
    request: ApiRequest.put(ApiPath.journey(journey.id), {
      _Field.destinationName: journey.destinationName,
      _Field.destinationLatitude: journey.destination.latitude,
      _Field.destinationLongitude: journey.destination.longitude,
      _Field.startedAt: journey.startedAt.toUtc().toIso8601String(),
      _Field.endedAt: journey.endedAt?.toUtc().toIso8601String(),
      _Field.status: _statusOf(journey.status),
    }),
  );
}

/// The queue holds one operation per record (FR-44).
String journeyOperationId(String journeyId) => 'journey:$journeyId';

/// SRS 4.4 Journey.status as the backend names it (SRS 5.3).
String _statusOf(JourneyStatus status) => switch (status) {
  JourneyStatus.active => 'active',
  JourneyStatus.ended => 'ended',
};

/// The JSON fields of API-10.
abstract final class _Field {
  static const destinationName = 'destinationName';
  static const destinationLatitude = 'destinationLatitude';
  static const destinationLongitude = 'destinationLongitude';
  static const startedAt = 'startedAt';
  static const endedAt = 'endedAt';
  static const status = 'status';
}
