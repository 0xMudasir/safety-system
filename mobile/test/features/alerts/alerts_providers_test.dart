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
import '../../support/fake_connectivity_monitor.dart';
import '../../support/recording_logger.dart';

void main() {
  late AppDatabase database;
  late FakeConnectivityMonitor connectivity;
  late RecordingLogger logger;
  late ProviderContainer container;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    connectivity = FakeConnectivityMonitor(connected: true);
    logger = RecordingLogger();
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        connectivityMonitorProvider.overrideWithValue(connectivity),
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

  test('BR-5 FR-25 until the push (C2) and the SMS (C3) are built, the alerts '
      'wait as pending', () async {
    await container
        .read(emergencyCommunicatorProvider)
        .emergencyStarted(
          Incident(
            id: 'incident-1',
            trigger: IncidentTrigger.manual,
            startedAt: testTime,
          ),
        );

    expect(await database.select(database.emergencyAlerts).get(), isEmpty);
    expect(logger.entries, [
      (
        LogLevel.warn,
        '1 of 1 emergency alerts wait for a retry: no channel is available',
      ),
    ]);
  });
}
