import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/di/sync_providers.dart';
import 'package:safetysystem/features/account/auth_providers.dart';
import 'package:safetysystem/features/account/data/account_api.dart';
import 'package:safetysystem/features/account/data/account_store.dart';
import 'package:safetysystem/features/account/domain/account_service.dart';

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
