import 'package:drift/native.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/di/sync_providers.dart';
import 'package:safetysystem/features/account/account_providers.dart';
import 'package:safetysystem/features/account/auth_providers.dart';
import 'package:safetysystem/features/account/data/account_store.dart';
import 'package:safetysystem/features/account/domain/account_service.dart';
import 'package:safetysystem/features/emergency/data/incident_store.dart';
import 'package:safetysystem/features/emergency/data/safe_audience_store.dart';
import 'package:safetysystem/features/emergency/domain/emergency_service.dart';
import 'package:safetysystem/features/emergency/domain/safe_notice.dart';
import 'package:safetysystem/features/emergency/emergency_providers.dart';
import 'package:safetysystem/features/emergency/presentation/localized_safe_texts.dart';
import 'package:safetysystem/features/onboarding/data/onboarding_store.dart';
import 'package:safetysystem/features/onboarding/domain/onboarding_service.dart';
import 'package:safetysystem/features/onboarding/onboarding_providers.dart';

import 'counting_ids.dart';
import 'database_rows.dart';
import 'fake_account_backend.dart';
import 'fake_app_foreground.dart';
import 'fake_auth_service.dart';
import 'fake_clock.dart';
import 'fake_connectivity_monitor.dart';
import 'fake_location_source.dart';
import 'fake_phone_access.dart';
import 'fake_sms_sender.dart';
import 'recording_communicator.dart';
import 'recording_consent_backend.dart';
import 'recording_incident_sync.dart';
import 'recording_logger.dart';

const testEmail = 'ayesha.khan@example.com';
const testPassword = 'safe-journey-26';

/// The account, onboarding and emergency features over fakes: Firebase
/// Authentication, the backend, the queue, the alerts, the phone's
/// permissions, connection, location and SMS, and an in-memory database. The phone
/// starts online, with every item allowed.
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
    emergency = EmergencyService(
      auth: auth,
      local: incidents,
      sync: incidentSync,
      communicator: communicator,
      safeNotice: SafeNotice(
        connectivity: connectivity,
        audience: SafeAudienceStore(database),
        sms: sms,
        texts: const LocalizedSafeTexts(),
        logger: logger,
      ),
      location: location,
      ids: CountingIds('emergency'),
      clock: clock,
      logger: logger,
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
  late final incidents = IncidentStore(database);
  final incidentSync = RecordingIncidentSync();
  final communicator = RecordingCommunicator();
  final location = FakeLocationSource();

  /// The phone's SMS, for every feature that sends one.
  final sms = FakeSmsSender();
  final clock = FakeClock(testTime);
  final logger = RecordingLogger();
  late final EmergencyService emergency;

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
    emergencyServiceProvider.overrideWithValue(emergency),
  ];

  Future<void> close() async {
    await connectivity.close();
    await database.close();
  }
}
