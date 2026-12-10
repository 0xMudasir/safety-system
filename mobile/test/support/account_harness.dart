import 'package:drift/native.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/di/sync_providers.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/core/time/clock.dart';
import 'package:safetysystem/features/account/account_providers.dart';
import 'package:safetysystem/features/account/auth_providers.dart';
import 'package:safetysystem/features/account/data/account_store.dart';
import 'package:safetysystem/features/account/domain/account_service.dart';
import 'package:safetysystem/features/alerts/alerts_providers.dart';
import 'package:safetysystem/features/alerts/data/alert_store.dart';
import 'package:safetysystem/features/alerts/domain/alert_orchestrator.dart';
import 'package:safetysystem/features/emergency/data/incident_store.dart';
import 'package:safetysystem/features/emergency/data/safe_audience_store.dart';
import 'package:safetysystem/features/emergency/data/safety_check_store.dart';
import 'package:safetysystem/features/emergency/domain/emergency_service.dart';
import 'package:safetysystem/features/emergency/domain/safe_notice.dart';
import 'package:safetysystem/features/emergency/domain/safety_check_service.dart';
import 'package:safetysystem/features/emergency/emergency_providers.dart';
import 'package:safetysystem/features/emergency/presentation/localized_safe_texts.dart';
import 'package:safetysystem/features/emergency/presentation/safety_check_notification.dart';
import 'package:safetysystem/features/journey/journey_providers.dart';
import 'package:safetysystem/features/onboarding/data/onboarding_store.dart';
import 'package:safetysystem/features/onboarding/domain/onboarding_service.dart';
import 'package:safetysystem/features/onboarding/onboarding_providers.dart';

import 'counting_ids.dart';
import 'database_rows.dart';
import 'fake_account_backend.dart';
import 'fake_alert_channels.dart';
import 'fake_app_foreground.dart';
import 'fake_auth_service.dart';
import 'fake_background_location.dart';
import 'fake_clock.dart';
import 'fake_connectivity_monitor.dart';
import 'fake_location_source.dart';
import 'fake_map.dart';
import 'fake_phone_access.dart';
import 'fake_power_button.dart';
import 'fake_route_source.dart';
import 'fake_sms_sender.dart';
import 'recording_alert_sync.dart';
import 'recording_communicator.dart';
import 'recording_consent_backend.dart';
import 'recording_incident_sync.dart';
import 'recording_journey_sync.dart';
import 'recording_logger.dart';
import 'recording_notifications.dart';
import 'recording_safety_check_sync.dart';

const testEmail = 'ayesha.khan@example.com';
const testPassword = 'safe-journey-26';

/// The account, onboarding and emergency features over fakes: Firebase
/// Authentication, the backend, the queue, the alerts and their retries, the
/// phone's permissions, connection, location (also in the background), SMS,
/// notifications and power button, and an in-memory database. The phone
/// starts online, with every item allowed.
///
/// A test on a phone may give the services its own [database], clock and
/// location instead ([serviceClock], [phoneLocation]); the fakes stay.
final class AccountHarness {
  AccountHarness({
    FakePhoneAccess? phone,
    FakePowerButton? powerButton,
    AppDatabase? database,
    Clock? clock,
    LocationSource? location,
  }) : phone = phone ?? FakePhoneAccess(),
       powerButton = powerButton ?? FakePowerButton(),
       database = database ?? AppDatabase(NativeDatabase.memory()) {
    serviceClock = clock ?? this.clock;
    phoneLocation = location ?? this.location;
    backend = FakeAccountBackend(auth);
    store = AccountStore(database: this.database, clock: FakeClock(testTime));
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
        audience: SafeAudienceStore(this.database),
        sms: sms,
        texts: const LocalizedSafeTexts(),
        logger: logger,
      ),
      location: phoneLocation,
      ids: CountingIds('emergency'),
      clock: serviceClock,
      logger: logger,
    );
    safetyChecks = SafetyCheckService(
      auth: auth,
      local: SafetyCheckStore(this.database),
      sync: safetyCheckSync,
      notice: SafetyCheckNotification(
        notifications,
        lookupAppLocalizations(AppLanguage.english.locale),
      ),
      emergencies: emergency,
      ids: CountingIds('check'),
      clock: serviceClock,
      logger: logger,
    );
  }

  final auth = FakeAuthService();
  final AppDatabase database;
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

  /// The location the app reads: [location], unless the harness was given
  /// another.
  late final LocationSource phoneLocation;

  /// Keeps the location going in the background while an emergency or a
  /// journey goes on.
  final backgroundLocation = FakeBackgroundLocation();

  /// Mapbox's driving directions; the journeys are the real ones, over the
  /// phone's database and [phoneLocation].
  final routes = FakeRouteSource();

  /// The journey summaries queued for the backend.
  final journeySync = RecordingJourneySync();

  /// The phone's SMS, for every feature that sends one.
  final sms = FakeSmsSender();
  final FakePowerButton powerButton;
  final clock = FakeClock(testTime);

  /// The clock of the emergencies, safety checks and alerts: [clock], unless
  /// the harness was given another.
  late final Clock serviceClock;
  final logger = RecordingLogger();
  late final EmergencyService emergency;

  /// Safety checks over the same phone, emergency service and clock.
  final safetyCheckSync = RecordingSafetyCheckSync();
  final notifications = RecordingNotifications();
  late final SafetyCheckService safetyChecks;

  /// The retries of the alerts (FR-25): the real orchestrator over the
  /// phone's database, with fakes for the backend's push, the phone's SMS
  /// and the queue. The first round goes to [communicator]. A test may put
  /// another orchestrator in its place before the app starts.
  final pushAlerts = FakePushAlertChannel();
  final smsAlerts = FakeSmsAlertChannel();
  final alertSync = RecordingAlertSync();
  late AlertOrchestrator alerts = AlertOrchestrator(
    local: AlertStore(database),
    connectivity: connectivity,
    push: pushAlerts,
    sms: smsAlerts,
    sync: alertSync,
    ids: CountingIds('alert'),
    clock: serviceClock,
    logger: logger,
  );

  /// The user with Firebase UID [userId] finished onboarding on this phone
  /// before.
  Future<void> confirmOnboardingHere(String userId) =>
      onboardingStore.confirm(userId, testTime);

  /// For a test app that uses these fakes.
  List<Override> get overrides => [
    fakeMapOverride,
    locationSourceProvider.overrideWithValue(phoneLocation),
    authServiceProvider.overrideWithValue(auth),
    accountServiceProvider.overrideWithValue(service),
    appDatabaseProvider.overrideWithValue(database),
    phoneAccessProvider.overrideWithValue(phone),
    appForegroundProvider.overrideWithValue(foreground),
    onboardingServiceProvider.overrideWithValue(onboarding),
    connectivityMonitorProvider.overrideWithValue(connectivity),
    emergencyServiceProvider.overrideWithValue(emergency),
    safetyCheckServiceProvider.overrideWithValue(safetyChecks),
    powerButtonProvider.overrideWithValue(powerButton),
    backgroundLocationProvider.overrideWithValue(backgroundLocation),
    alertOrchestratorProvider.overrideWithValue(alerts),
    routeSourceProvider.overrideWithValue(routes),
    journeySyncProvider.overrideWithValue(journeySync),
  ];

  Future<void> close() async {
    await connectivity.close();
    await database.close();
  }
}
