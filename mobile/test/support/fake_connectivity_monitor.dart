import 'dart:async';

import 'package:safetysystem/core/platform/connectivity_monitor.dart';

/// A connection the test switches on and off, or makes unreadable.
final class FakeConnectivityMonitor implements ConnectivityMonitor {
  FakeConnectivityMonitor({required this._connected});

  final _changes = StreamController<bool>.broadcast(sync: true);
  bool _connected;
  bool _unreadable = false;

  @override
  Future<bool> isConnected() async =>
      _unreadable ? throw Exception('No connection state.') : _connected;

  @override
  Stream<bool> get changes => _changes.stream;

  void connect() => _set(true);

  void disconnect() => _set(false);

  /// The phone can no longer tell whether it is online.
  void fail() => _changes.addError(StateError('No connection state.'));

  /// Asking whether the phone is online fails.
  void failReads() => _unreadable = true;

  void _set(bool connected) {
    _connected = connected;
    _changes.add(connected);
  }

  Future<void> close() => _changes.close();
}
