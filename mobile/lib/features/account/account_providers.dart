import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/di/sync_providers.dart';
import 'package:safetysystem/features/account/auth_providers.dart';
import 'package:safetysystem/features/account/data/account_api.dart';
import 'package:safetysystem/features/account/data/account_store.dart';
import 'package:safetysystem/features/account/data/device_registration_sync.dart';
import 'package:safetysystem/features/account/domain/account_service.dart';
import 'package:safetysystem/features/account/domain/device_registration.dart';

final accountServiceProvider = Provider<AccountService>(
  (ref) => AccountService(
    auth: ref.watch(authServiceProvider),
    backend: AccountApi(
      client: ref.watch(apiClientProvider),
      logger: ref.watch(appLoggerProvider),
    ),
    localAccount: AccountStore(
      database: ref.watch(appDatabaseProvider),
      clock: ref.watch(clockProvider),
    ),
    device: ref.watch(deviceDetailsProvider),
  ),
);

/// Sends the backend this phone's push ID for the signed-in user (SI-2).
final deviceRegistrationProvider = Provider<DeviceRegistration>(
  (ref) => DeviceRegistrationSync(
    database: ref.watch(appDatabaseProvider),
    queue: ref.watch(syncQueueProvider),
    device: ref.watch(deviceDetailsProvider),
  ),
);
