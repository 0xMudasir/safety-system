import 'package:safetysystem/core/sync/queued_operation_store.dart';
import 'package:safetysystem/features/account/domain/device_registration.dart';

/// Keeps each push ID sent for a user; [failNext] makes the next one fail to
/// be kept, as when the database can't be written.
final class RecordingDeviceRegistration implements DeviceRegistration {
  final sent = <({String userId, String pushId})>[];
  bool _failNext = false;

  void failNext() => _failNext = true;

  @override
  Future<bool> send(String userId, String pushId) async {
    if (_failNext) {
      _failNext = false;
      throw QueueSaveFailure(StateError('database is not writable'));
    }
    sent.add((userId: userId, pushId: pushId));
    return true;
  }
}
