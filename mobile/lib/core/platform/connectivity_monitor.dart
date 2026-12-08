import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:safetysystem/core/logging/app_logger.dart';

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

/// How an emergency reads the connection (BR-5).
extension EmergencyConnection on ConnectivityMonitor {
  /// Whether the phone is online. A connection the phone can't read counts as
  /// none, and is logged, so an emergency message goes by SMS rather than
  /// waiting for a connection that may not be there.
  Future<bool> isConnectedOrAssumeOffline(AppLogger logger) async {
    try {
      return await isConnected();
    } on Exception catch (error, stackTrace) {
      logger.error(
        'The phone could not tell if it is online',
        error,
        stackTrace,
      );
      return false;
    }
  }

  /// Each change of the connection. One the phone can't read is logged and
  /// passed over, so the emergency follows the next.
  Stream<bool> readableChanges(AppLogger logger) => changes.handleError(
    (Object error, StackTrace stackTrace) => logger.error(
      'The phone could not tell if its connection changed',
      error,
      stackTrace,
    ),
  );
}
