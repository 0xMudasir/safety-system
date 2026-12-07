import 'package:drift/native.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/di/sync_providers.dart';
import 'package:safetysystem/features/account/account_providers.dart';
import 'package:safetysystem/features/account/auth_providers.dart';
import 'package:safetysystem/features/account/data/account_store.dart';
import 'package:safetysystem/features/account/domain/account_service.dart';
import 'package:safetysystem/features/onboarding/data/onboarding_store.dart';
import 'package:safetysystem/features/onboarding/domain/onboarding_service.dart';
import 'package:safetysystem/features/onboarding/onboarding_providers.dart';

import 'database_rows.dart';
import 'fake_account_backend.dart';
import 'fake_app_foreground.dart';
import 'fake_auth_service.dart';
import 'fake_clock.dart';
import 'fake_connectivity_monitor.dart';
import 'fake_phone_access.dart';
import 'recording_consent_backend.dart';

const testEmail = 'ayesha.khan@example.com';
const testPassword = 'safe-journey-26';

/// The account and onboarding features over fakes: Firebase Authentication,
/// the backend, the phone's permissions and connection, and an in-memory
/// database. The phone starts online, with every item allowed.
final class AccountHarness {
  AccountHarness({FakePhoneAccess? phone})
    : phone = phone ?? FakePhoneAccess() {
    backend = FakeAccountBackend(auth);
    store = AccountStore(database: database, clock: FakeClock(testTime));
    service = AccountService(
      auth: auth,
      backend: backend,
      localAccount: store,
      device: testDevice,
    );
    onboarding = OnboardingService(
      phone: this.phone,
      auth: auth,
      local: onboardingStore,
      consent: consent,
      clock: FakeClock(testTime),
    );
  }

  final auth = FakeAuthService();
  final database = AppDatabase(NativeDatabase.memory());
  late final FakeAccountBackend backend;
  late final AccountStore store;
  late final AccountService service;
  final FakePhoneAccess phone;
  final foreground = FakeAppForeground();
  final consent = RecordingConsentBackend();
  final connectivity = FakeConnectivityMonitor(connected: true);
  late final onboardingStore = OnboardingStore(database);
  late final OnboardingService onboarding;

  /// The user with Firebase UID [userId] finished onboarding on this phone
  /// before.
  Future<void> confirmOnboardingHere(String userId) =>
      onboardingStore.confirm(userId, testTime);

  /// For a test app that uses these fakes.
  List<Override> get overrides => [
    authServiceProvider.overrideWithValue(auth),
    accountServiceProvider.overrideWithValue(service),
    appDatabaseProvider.overrideWithValue(database),
    phoneAccessProvider.overrideWithValue(phone),
    appForegroundProvider.overrideWithValue(foreground),
    onboardingServiceProvider.overrideWithValue(onboarding),
    connectivityMonitorProvider.overrideWithValue(connectivity),
  ];

  Future<void> close() async {
    await connectivity.close();
    await database.close();
  }
}
