import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/core/platform/push_messaging.dart';
import 'package:safetysystem/core/sync/queued_operation_store.dart';
import 'package:safetysystem/features/account/domain/auth_service.dart';
import 'package:safetysystem/features/account/domain/device_registration.dart';

/// Registers this phone for the signed-in user's pushes (SI-2). The push
/// service gives the phone a push ID, which goes to the backend as the user's
/// current device (API-03), so emergency alerts for them reach this phone.
final class PushRegistration {
  const PushRegistration({
    required this._messaging,
    required this._devices,
    required this._auth,
    required this._logger,
  });

  final PushMessaging _messaging;
  final DeviceRegistration _devices;
  final AuthService _auth;
  final AppLogger _logger;

  /// Registers the phone; [pushIds] then gives its push ID.
  Future<void> register() => _messaging.register();

  /// Stops pushes to this phone, for when no one is signed in on it.
  Future<void> unregister() => _messaging.unregister();

  /// This phone's push ID, each time the push service gives it.
  Stream<String> get pushIds => _messaging.registrations;

  /// Sends [pushId] for the signed-in user, through the queue (FR-44).
  Future<void> send(String pushId) async {
    final user = _auth.currentUser;
    if (user == null) {
      return;
    }
    try {
      await _devices.send(user.id, pushId);
    } on QueueSaveFailure catch (error, stackTrace) {
      _logger.error('Push ID not kept for the backend', error, stackTrace);
    }
  }
}
