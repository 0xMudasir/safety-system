import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/sync/queued_operation_store.dart';

/// A journey summary PUT, the most common queued request.
ApiRequest journeyPut(String id, {String status = 'active'}) => ApiRequest.put(
  '/journeys/$id',
  {'destinationName': 'Home', 'status': status},
);

/// An emergency alert PUT.
ApiRequest alertPut(String id) =>
    ApiRequest.put('/emergency-alerts/$id', {'status': 'pending'});

/// Queues [request] under the record [id] at [now].
Future<void> queue(
  QueuedOperationStore store,
  String id,
  ApiRequest request, {
  required DateTime now,
  OperationPriority priority = OperationPriority.normal,
}) => store.enqueue(
  id: id,
  type: priority == OperationPriority.emergency
      ? OperationType.sendAlert
      : OperationType.syncJourney,
  priority: priority,
  request: request,
  now: now,
);
