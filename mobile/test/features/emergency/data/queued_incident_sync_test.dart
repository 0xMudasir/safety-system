import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/core/sync/queue_processor.dart';
import 'package:safetysystem/core/sync/queued_operation_store.dart';
import 'package:safetysystem/core/sync/sync_queue.dart';
import 'package:safetysystem/features/emergency/data/queued_incident_sync.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';

import '../../../support/database_rows.dart';
import '../../../support/fake_backend.dart';
import '../../../support/fake_clock.dart';
import '../../../support/fake_connectivity_monitor.dart';
import '../../../support/recording_logger.dart';

final _incident = Incident(
  id: 'i-1',
  trigger: IncidentTrigger.manual,
  startedAt: DateTime.utc(2026, 12, 7, 22, 31),
);

void main() {
  late AppDatabase database;
  late SyncQueue queue;
  late QueuedIncidentSync sync;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    final logger = RecordingLogger();
    final store = QueuedOperationStore(database);
    final clock = FakeClock(testTime);
    queue = SyncQueue(
      store: store,
      processor: QueueProcessor(
        store: store,
        apiClient: FakeBackend(),
        clock: clock,
        logger: logger,
      ),
      // Offline, so the operations stay in the queue for the test to read.
      connectivity: FakeConnectivityMonitor(connected: false),
      clock: clock,
      logger: logger,
    );
    sync = QueuedIncidentSync(queue);
  });
  tearDown(() async {
    await queue.dispose();
    await database.close();
  });

  Future<List<QueuedOperationRow>> rows() =>
      database.select(database.queuedOperations).get();

  ApiRequest requestOf(QueuedOperationRow row) =>
      ApiRequest.fromJson(jsonDecode(row.payload));

  group('QueuedIncidentSync (FR-39, FR-48, BR-13)', () {
    test('API-12 an incident is queued as an emergency operation, with its '
        'trigger and times in UTC', () async {
      await sync.putIncident(_incident);

      final row = (await rows()).single;
      expect(row.id, 'incident:i-1');
      expect(row.type, OperationType.syncIncident);
      expect(row.priority, OperationPriority.emergency);
      final request = requestOf(row);
      expect(request.method, HttpMethod.put);
      expect(request.path, '/incidents/i-1');
      expect(request.body, {
        'trigger': 'manual',
        'startedAt': '2026-12-07T22:31:00.000Z',
        'endedAt': null,
      });
    });

    test('API-12 each trigger has the name the backend knows', () async {
      const wireNames = {
        IncidentTrigger.manual: 'manual',
        IncidentTrigger.hardware: 'hardware',
        IncidentTrigger.discreet: 'discreet',
        IncidentTrigger.risk: 'risk',
        IncidentTrigger.safetyCheck: 'safety_check',
      };
      for (final MapEntry(key: trigger, value: wireName) in wireNames.entries) {
        await sync.putIncident(
          Incident(id: trigger.name, trigger: trigger, startedAt: testTime),
        );
        final row = (await rows()).singleWhere(
          (row) => row.id == 'incident:${trigger.name}',
        );
        expect((requestOf(row).body! as Map)['trigger'], wireName);
      }
    });

    test('API-13 a location is queued as an emergency operation, after its '
        'incident', () async {
      final fix = LocationFix(
        latitude: 33.6844,
        longitude: 73.0479,
        accuracyMeters: 12,
        recordedAt: DateTime.utc(2026, 12, 7, 22, 31, 5),
      );
      await sync.putIncident(_incident);

      await sync.putLocation(
        LocationEvidence(
          id: 'e-1',
          incidentId: 'i-1',
          fix: fix,
          recordedAt: fix.recordedAt,
        ),
      );

      final queued = await rows();
      expect(queued.map((row) => row.id), ['incident:i-1', 'evidence:e-1']);
      final row = queued.last;
      expect(row.type, OperationType.syncIncident);
      expect(row.priority, OperationPriority.emergency);
      final request = requestOf(row);
      expect(request.method, HttpMethod.put);
      expect(request.path, '/incidents/i-1/evidence/e-1');
      expect(request.body, {
        'type': 'location',
        'locationAvailable': true,
        'latitude': 33.6844,
        'longitude': 73.0479,
        'accuracyMeters': 12.0,
        'recordedAt': '2026-12-07T22:31:05.000Z',
      });
    });

    test('FR-36 a location the phone could not find is sent as unavailable, '
        'without coordinates', () async {
      await sync.putLocation(
        LocationEvidence(
          id: 'e-1',
          incidentId: 'i-1',
          fix: null,
          recordedAt: DateTime.utc(2026, 12, 7, 22, 31, 10),
        ),
      );

      expect(requestOf((await rows()).single).body, {
        'type': 'location',
        'locationAvailable': false,
        'latitude': null,
        'longitude': null,
        'accuracyMeters': null,
        'recordedAt': '2026-12-07T22:31:10.000Z',
      });
    });
  });
}
