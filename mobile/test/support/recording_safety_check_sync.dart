import 'package:safetysystem/core/sync/queued_operation_store.dart';
import 'package:safetysystem/features/emergency/domain/safety_check.dart';
import 'package:safetysystem/features/emergency/domain/safety_check_sources.dart';

/// Keeps the safety checks queued for the backend (API-11), in order.
final class RecordingSafetyCheckSync implements SafetyCheckSync {
  final riskEvents = <SafetyCheck>[];

  /// Every request throws a `QueueSaveFailure`, as when the queue can't be
  /// saved.
  bool failing = false;

  @override
  Future<void> putRiskEvent(SafetyCheck check) async {
    if (failing) {
      throw QueueSaveFailure(StateError('The queue cannot be saved.'));
    }
    riskEvents.add(check);
  }
}
