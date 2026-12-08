import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/core/platform/push_messaging.dart';
import 'package:safetysystem/features/alerts/alerts_providers.dart';
import 'package:safetysystem/features/alerts/domain/received_emergency.dart';

import 'account_app.dart';
import 'account_harness.dart';
import 'database_rows.dart';
import 'fake_push_messaging.dart';
import 'fake_received_emergencies.dart';
import 'fake_timers.dart';
import 'recording_logger.dart';

const testIncidentId = 'incident-1';
const testOwnerName = 'Sara Owner';

/// A trusted contact's side of an emergency over fakes: the pushes that
/// arrive while the app is on screen, the emergencies the backend lists
/// (API-21), SCR-20's refresh timers, and the notifications of the
/// [AccountHarness].
final class ReceivedAlerts {
  final messaging = FakePushMessaging();
  final emergencies = FakeReceivedEmergencies();
  final timers = FakeTimers();
  final logger = RecordingLogger();

  List<Override> overridesFor(AccountHarness harness) => [
    localNotificationsProvider.overrideWithValue(harness.notifications),
    pushMessagingProvider.overrideWithValue(messaging),
    timerStarterProvider.overrideWithValue(timers.start),
    receivedEmergencyReaderProvider.overrideWithValue(
      ReceivedEmergencyReader(emergencies: emergencies, logger: logger),
    ),
  ];

  /// The refresh SCR-20 waits to make, if any.
  FakeTimer? get nextRefresh {
    final waiting = timers.started.where(
      (timer) =>
          timer.isActive && timer.wait == AppConstants.receivedEmergencyRefresh,
    );
    return waiting.isEmpty ? null : waiting.last;
  }

  Future<void> close() => messaging.close();
}

/// [testOwnerName]'s emergency as API-21 lists it, at [location] if their
/// phone has shared one.
ReceivedEmergency ownerEmergency({
  String incidentId = testIncidentId,
  LocationFix? location,
}) => ReceivedEmergency(
  incidentId: incidentId,
  userName: testOwnerName,
  startedAt: testTime,
  latestLocation: location,
);

LocationFix locationAt(double latitude, double longitude) => LocationFix(
  latitude: latitude,
  longitude: longitude,
  accuracyMeters: 12,
  recordedAt: testTime,
);

/// The push data the backend sends about [testOwnerName]'s emergency.
PushData ownerPush(String event, {String incidentId = testIncidentId}) => {
  'event': event,
  'incidentId': incidentId,
  'ownerName': testOwnerName,
};

/// A signed-in, onboarded trusted contact on Home, with SCR-20 opening from
/// notification taps and pushes, as `bootstrap.dart` starts it; with an
/// emergency of their own going on when [ownEmergency].
Future<AccountApp> openAsContact(
  WidgetTester tester,
  AccountHarness harness,
  ReceivedAlerts alerts, {
  AppLanguage language = AppLanguage.english,
  bool ownEmergency = false,
}) async {
  final user = harness.auth.addAccount(
    email: testEmail,
    password: testPassword,
  );
  harness.backend.addProfile(user);
  await harness.confirmOnboardingHere(user.id);
  await harness.service.signIn(email: testEmail, password: testPassword);
  if (ownEmergency) {
    await harness.emergency.start(IncidentTrigger.manual);
  }
  final app = AccountApp(
    tester,
    harness,
    language: language,
    overrides: alerts.overridesFor(harness),
  );
  await app.start();
  await app.restore();
  await app.startAlertOpener();
  return app;
}
