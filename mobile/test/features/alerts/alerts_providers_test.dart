import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/di/sync_providers.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/features/alerts/domain/alert_orchestrator.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';
import 'package:safetysystem/features/emergency/emergency_providers.dart';

import '../../support/database_rows.dart';
import '../../support/fake_backend.dart';
import '../../support/fake_connectivity_monitor.dart';
import '../../support/recording_logger.dart';

void main() {
  late AppDatabase database;
  late FakeConnectivityMonitor connectivity;
  late FakeBackend backend;
  late RecordingLogger logger;
  late ProviderContainer container;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    connectivity = FakeConnectivityMonitor(connected: true);
    backend = FakeBackend();
    logger = RecordingLogger();
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        connectivityMonitorProvider.overrideWithValue(connectivity),
        apiClientProvider.overrideWithValue(backend),
        appLoggerProvider.overrideWithValue(logger),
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

  test('BR-5 FR-25 without internet, until the SMS (C3) is built, the alerts '
      'wait as pending', () async {
    connectivity.disconnect();

    await startEmergency();

    expect(backend.received, isEmpty);
    expect(await database.select(database.emergencyAlerts).get(), isEmpty);
    expect(logger.entries, [
      (
        LogLevel.warn,
        '1 of 1 emergency alerts wait for a retry: no channel is available',
      ),
    ]);
  });
}
