import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/network/api_client.dart';
import 'package:safetysystem/core/network/id_token_source.dart';
import 'package:safetysystem/core/platform/connectivity_monitor.dart';
import 'package:safetysystem/core/sync/queue_processor.dart';
import 'package:safetysystem/core/sync/queued_operation_store.dart';
import 'package:safetysystem/core/sync/sync_queue.dart';
import 'package:safetysystem/features/account/auth_providers.dart';

/// The signed-in user's ID token, for every request to the backend (SEC-1).
final idTokenSourceProvider = Provider<IdTokenSource>(
  (ref) => ref.watch(authServiceProvider),
);

/// The backend's REST API, at the address in the build settings.
final apiClientProvider = Provider<ApiClient>(
  (ref) => DioApiClient.create(
    baseUrl: ref.watch(appConfigProvider).apiBaseUrl,
    idTokenSource: ref.watch(idTokenSourceProvider),
  ),
);

final connectivityMonitorProvider = Provider<ConnectivityMonitor>(
  (ref) => PluginConnectivityMonitor(),
);

/// Whether the phone has a network connection, updated each time it changes
/// (FR-49). An error means the phone can't tell.
final connectionProvider = StreamProvider.autoDispose<bool>((ref) async* {
  final monitor = ref.watch(connectivityMonitorProvider);
  yield await monitor.isConnected();
  yield* monitor.changes;
});

/// The queue of operations for the backend. The app's start-up starts it.
final syncQueueProvider = Provider<SyncQueue>((ref) {
  final store = QueuedOperationStore(ref.watch(appDatabaseProvider));
  final queue = SyncQueue(
    store: store,
    processor: QueueProcessor(
      store: store,
      apiClient: ref.watch(apiClientProvider),
      clock: ref.watch(clockProvider),
      logger: ref.watch(appLoggerProvider),
    ),
    connectivity: ref.watch(connectivityMonitorProvider),
    clock: ref.watch(clockProvider),
    logger: ref.watch(appLoggerProvider),
  );
  ref.onDispose(queue.dispose);
  return queue;
});
