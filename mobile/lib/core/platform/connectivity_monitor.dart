import 'package:connectivity_plus/connectivity_plus.dart';

/// Whether the phone has a network connection, and when that changes (FR-42).
/// A connection does not prove the backend can be reached: a request that
/// can't reach it fails with `ApiUnreachable`, and the work waits (FR-45).
abstract interface class ConnectivityMonitor {
  Future<bool> isConnected();

  /// Emits the new state each time the connection is lost or comes back.
  Stream<bool> get changes;
}

/// [ConnectivityMonitor] over `connectivity_plus` (DECISIONS A3.5).
final class PluginConnectivityMonitor implements ConnectivityMonitor {
  PluginConnectivityMonitor([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<bool> isConnected() async =>
      hasConnection(await _connectivity.checkConnectivity());

  @override
  Stream<bool> get changes =>
      _connectivity.onConnectivityChanged.map(hasConnection).distinct();
}

/// Whether [results] include any network (Wi-Fi, mobile data, Ethernet, VPN
/// and so on).
bool hasConnection(List<ConnectivityResult> results) =>
    results.any((result) => result != ConnectivityResult.none);
