import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/platform/device_details.dart';
import 'package:safetysystem/core/sync/sync_queue.dart';
import 'package:safetysystem/features/account/data/account_api.dart';
import 'package:safetysystem/features/account/domain/account.dart';
import 'package:safetysystem/features/account/domain/device_registration.dart';

/// [DeviceRegistration] through the queue: `PUT /me` (API-03) with the
/// profile kept on the phone, this phone's details and its push ID. The
/// request replaces the profile and current device, so sending it again does
/// no harm (BR-13).
final class DeviceRegistrationSync implements DeviceRegistration {
  const DeviceRegistrationSync({
    required this._database,
    required this._queue,
    required this._device,
  });

  final AppDatabase _database;
  final SyncQueue _queue;
  final DeviceDetails _device;

  @override
  Future<bool> send(String userId, String pushId) async {
    final profile = await (_database.select(
      _database.users,
    )..where((user) => user.id.equals(userId))).getSingleOrNull();
    if (profile == null) {
      return false;
    }
    await _queue.enqueue(
      id: profileOperationId(userId),
      type: OperationType.settingsChange,
      priority: OperationPriority.normal,
      request: profileRequest(
        ProfileDetails(
          name: profile.name,
          phoneNumber: profile.phoneNumber,
          language: profile.language,
        ),
        _device,
        pushId: pushId,
      ),
    );
    return true;
  }
}

/// The queue holds one operation per record; the profile and device are the
/// user's own record, so a newer one replaces one still waiting (FR-44).
String profileOperationId(String userId) => 'profile:$userId';
