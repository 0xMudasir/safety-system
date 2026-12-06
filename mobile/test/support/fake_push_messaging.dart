import 'dart:async';

import 'package:safetysystem/core/platform/push_messaging.dart';

const testPushId = 'installation-id-1';

/// Stands in for FCM: each [register] gives the phone's push ID on
/// [registrations], as the push service does, unless [canRegister] is false.
final class FakePushMessaging implements PushMessaging {
  final _registrations = StreamController<String>.broadcast(sync: true);
  final _pushes = StreamController<PushData>.broadcast(sync: true);

  String pushId = testPushId;
  bool canRegister = true;
  int registerCalls = 0;
  int unregisterCalls = 0;

  @override
  Future<bool> register() async {
    registerCalls++;
    if (!canRegister) {
      return false;
    }
    _registrations.add(pushId);
    return true;
  }

  @override
  Stream<String> get registrations => _registrations.stream;

  @override
  Future<void> unregister() async => unregisterCalls++;

  @override
  Stream<PushData> get foregroundPushes => _pushes.stream;

  /// The push service gives this phone a new push ID.
  void renew(String newPushId) {
    pushId = newPushId;
    _registrations.add(newPushId);
  }

  /// A push arrives while the app is on screen.
  void receive(PushData data) => _pushes.add(data);

  Future<void> close() async {
    await _registrations.close();
    await _pushes.close();
  }
}
