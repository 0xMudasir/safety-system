import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:safetysystem/core/logging/app_logger.dart';

/// The data of one push, as the backend sends it: the `event` and its fields,
/// all text (D-016).
typedef PushData = Map<String, String>;

/// The phone's push service (FCM, SI-2). A registered phone is reached through
/// its push ID, its Firebase installation ID, which the backend keeps for the
/// signed-in user (API-03 `fcmToken`, D-030).
abstract interface class PushMessaging {
  /// Registers this phone for pushes; [registrations] then gives its push ID.
  /// Returns false when the phone can't register now, for example without a
  /// network.
  Future<bool> register();

  /// Emits this phone's push ID each time it is registered.
  Stream<String> get registrations;

  /// Stops pushes to this phone until it registers again.
  Future<void> unregister();

  /// The pushes that arrive while the app is on screen. The others reach the
  /// app's background handler (`showBackgroundPush`).
  Stream<PushData> get foregroundPushes;
}

/// [PushMessaging] over `firebase_messaging` (SRS 5.2).
final class FirebasePushMessaging implements PushMessaging {
  FirebasePushMessaging({required this._logger, FirebaseMessaging? messaging})
    : _messaging = messaging ?? FirebaseMessaging.instance;

  final FirebaseMessaging _messaging;
  final AppLogger _logger;

  @override
  Future<bool> register() async {
    try {
      await _messaging.register();
      return true;
    } on Exception catch (error, stackTrace) {
      _logger.error('Push registration failed', error, stackTrace);
      return false;
    }
  }

  @override
  Stream<String> get registrations => _messaging.onRegistered;

  @override
  Future<void> unregister() async {
    try {
      await _messaging.unregister();
    } on Exception catch (error, stackTrace) {
      _logger.error('Push unregistration failed', error, stackTrace);
    }
  }

  @override
  Stream<PushData> get foregroundPushes =>
      FirebaseMessaging.onMessage.map(pushDataOf);
}

/// The data of [message]. The backend sends data messages only, so the app
/// shows the notification itself, in the user's language (D-016).
PushData pushDataOf(RemoteMessage message) => {
  for (final MapEntry(:key, :value) in message.data.entries) key: '$value',
};
