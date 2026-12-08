import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/di/sync_providers.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/features/alerts/data/queued_alert_sync.dart';
import 'package:safetysystem/features/alerts/domain/alert_orchestrator.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';
import 'package:safetysystem/features/emergency/emergency_providers.dart';

import '../../support/database_rows.dart';
import '../../support/fake_backend.dart';
import '../../support/fake_connectivity_monitor.dart';
import '../../support/fake_location_source.dart';
import '../../support/fake_sms_sender.dart';
import '../../support/recording_logger.dart';

void main() {
  late AppDatabase database;
  late FakeConnectivityMonitor connectivity;
  late FakeBackend backend;
  late RecordingLogger logger;
  late FakeSmsSender sms;
  late FakeLocationSource location;
  late ProviderContainer container;

  // bootstrap.dart loads them at start-up; the SMS shows the location's time.
  setUpAll(initializeDateFormatting);

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    connectivity = FakeConnectivityMonitor(connected: true);
    backend = FakeBackend();
    logger = RecordingLogger();
    sms = FakeSmsSender();
    location = FakeLocationSource();
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        connectivityMonitorProvider.overrideWithValue(connectivity),
        apiClientProvider.overrideWithValue(backend),
        appLoggerProvider.overrideWithValue(logger),
        smsSenderProvider.overrideWithValue(sms),
        locationSourceProvider.overrideWithValue(location),
      ],
    );
    await database.into(database.users).insert(aUser());
    await database.into(database.incidents).insert(anIncident());
    await database.into(database.trustedContacts).insert(aContact());
  });
  tearDown(() async {
    container.dispose();
    await connectivity.close();
    await database.close();
  });

  test('FR-22 FR-23 a started emergency is handed to the alert '
      'orchestration', () {
    expect(
      container.read(emergencyCommunicatorProvider),
      isA<AlertOrchestrator>(),
    );
  });

  Future<void> startEmergency() => container
      .read(emergencyCommunicatorProvider)
      .emergencyStarted(
        Incident(
          id: 'incident-1',
          trigger: IncidentTrigger.manual,
          startedAt: testTime,
        ),
      );

  test('FR-22 API-18 with internet, the alerts are pushed through the '
      'backend', () async {
    backend.answers['/incidents/incident-1/alerts'] = [
      {
        'trustedContactId': 'contact-1',
        'emergencyAlertId': 'server-1',
        'status': 'successful',
      },
    ];

    await startEmergency();

    final alert =
        (await database.select(database.emergencyAlerts).get()).single;
    expect(alert.id, 'server-1');
    expect(alert.channel, AlertChannel.push);
    expect(alert.status, AlertStatus.successful);
  });

  test('FR-23 CI-5 without internet, an SMS with a Google Maps link to the '
      'location goes to each contact, and its result is queued for the '
      'backend (API-19)', () async {
    connectivity.disconnect();
    location.lastKnownFix = LocationFix(
      latitude: 33.6844,
      longitude: 73.0479,
      accuracyMeters: 12,
      recordedAt: testTime,
    );

    await startEmergency();

    expect(backend.received, isEmpty);
    expect(sms.sent.single.phoneNumber, testPhoneNumber);
    expect(
      sms.sent.single.text,
      endsWith(
        'https://www.google.com/maps/search/?api=1&query=33.6844%2C73.0479',
      ),
    );
    final alert =
        (await database.select(database.emergencyAlerts).get()).single;
    expect(alert.channel, AlertChannel.sms);
    expect(alert.status, AlertStatus.successful);
    final queued = await database.select(database.queuedOperations).get();
    expect(queued.single.id, alertOperationId(alert.id));
  });

  test('BR-5 FR-25 without internet, when the phone cannot send an SMS, the '
      'alerts wait as pending', () async {
    connectivity.disconnect();
    sms.available = false;

    await startEmergency();

    expect(sms.sent, isEmpty);
    expect(await database.select(database.emergencyAlerts).get(), isEmpty);
    expect(logger.entries, [
      (
        LogLevel.warn,
        '1 of 1 emergency alerts wait for a retry: no channel is available',
      ),
    ]);
  });
}
