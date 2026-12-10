import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/sync/queue_processor.dart';
import 'package:safetysystem/core/sync/queued_operation_store.dart';
import 'package:safetysystem/core/sync/sync_queue.dart';
import 'package:safetysystem/features/emergency/data/queued_safety_check_sync.dart';
import 'package:safetysystem/features/emergency/domain/safety_check.dart';
import 'package:safetysystem/features/journey/data/queued_journey_sync.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/domain/journey.dart';

import '../../../support/database_rows.dart';
import '../../../support/fake_backend.dart';
import '../../../support/fake_clock.dart';
import '../../../support/fake_connectivity_monitor.dart';
import '../../../support/fake_route_source.dart';
import '../../../support/recording_logger.dart';

Journey _journey({DateTime? startedAt}) {
  final start = startedAt ?? DateTime.utc(2026, 12, 9, 17, 30);
  return Journey(
    id: 'journey-1',
    destination: const Destination(
      name: 'Air University',
      address: 'Islamabad Capital Territory, Pakistan',
      latitude: 33.7138,
      longitude: 73.0247,
    ),
    route: testRoute,
    startedAt: start,
    expectedArrivalAt: start.add(testRoute.travelTime),
  );
}

void main() {
  late AppDatabase database;
  late FakeClock clock;
  late SyncQueue queue;
  late QueuedJourneySync sync;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    final logger = RecordingLogger();
    final store = QueuedOperationStore(database);
    clock = FakeClock(testTime);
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
    sync = QueuedJourneySync(queue);
  });
  tearDown(() async {
    await queue.dispose();
    await database.close();
  });

  Future<List<QueuedOperationRow>> rows() =>
      database.select(database.queuedOperations).get();

  ApiRequest requestOf(QueuedOperationRow row) =>
      ApiRequest.fromJson(jsonDecode(row.payload));

  group('QueuedJourneySync (API-10, FR-21, BR-13, CLAUDE.md §4.6)', () {
    test('API-10 FR-21 a started journey is queued as its summary only, '
        'active: never its route or trail', () async {
      await sync.putJourney(_journey());

      final row = (await rows()).single;
      expect(row.id, 'journey:journey-1');
      expect(journeyOperationId('journey-1'), row.id);
      expect(row.type, OperationType.syncJourney);
      expect(row.priority, OperationPriority.normal);
      final request = requestOf(row);
      expect(request.method, HttpMethod.put);
      expect(request.path, '/journeys/journey-1');
      expect(request.body, {
        'destinationName': 'Air University',
        'destinationLatitude': 33.7138,
        'destinationLongitude': 73.0247,
        'startedAt': '2026-12-09T17:30:00.000Z',
        'endedAt': null,
        'status': 'active',
      });
    });

    test('API-10 the start time is sent in UTC', () async {
      final startedAt = DateTime(2026, 12, 9, 22, 30);

      await sync.putJourney(_journey(startedAt: startedAt));

      final body = requestOf((await rows()).single).body! as Map;
      expect(body['startedAt'], startedAt.toUtc().toIso8601String());
    });

    test('BR-13 queuing the journey again replaces the unsent '
        'summary', () async {
      await sync.putJourney(_journey());

      await sync.putJourney(_journey());

      expect(await rows(), hasLength(1));
    });

    test('API-11 the journey reaches the backend before a safety check '
        'that names it', () async {
      await sync.putJourney(_journey());
      clock.advance(const Duration(minutes: 5));
      await QueuedSafetyCheckSync(queue).putRiskEvent(
        SafetyCheck(
          id: 'check-1',
          reason: RiskEventReason.routeDeviation,
          journeyId: 'journey-1',
          occurredAt: clock.now(),
        ),
      );

      final next = await QueuedOperationStore(database).next();

      expect(next?.id, 'journey:journey-1');
    });
  });
}
