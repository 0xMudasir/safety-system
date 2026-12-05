import 'package:drift/native.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/features/account/account_providers.dart';
import 'package:safetysystem/features/account/auth_providers.dart';
import 'package:safetysystem/features/account/data/account_store.dart';
import 'package:safetysystem/features/account/domain/account_service.dart';

import 'database_rows.dart';
import 'fake_account_backend.dart';
import 'fake_auth_service.dart';
import 'fake_clock.dart';

const testEmail = 'ayesha.khan@example.com';
const testPassword = 'safe-journey-26';

/// The account feature over fakes: Firebase Authentication, the backend and an
/// in-memory database.
final class AccountHarness {
  AccountHarness() {
    backend = FakeAccountBackend(auth);
    store = AccountStore(database: database, clock: FakeClock(testTime));
    service = AccountService(
      auth: auth,
      backend: backend,
      localAccount: store,
      device: testDevice,
    );
  }

  final auth = FakeAuthService();
  final database = AppDatabase(NativeDatabase.memory());
  late final FakeAccountBackend backend;
  late final AccountStore store;
  late final AccountService service;

  /// For a test app that uses these fakes.
  List<Override> get overrides => [
    authServiceProvider.overrideWithValue(auth),
    accountServiceProvider.overrideWithValue(service),
    appDatabaseProvider.overrideWithValue(database),
  ];

  Future<void> close() => database.close();
}
