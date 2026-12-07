import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/sync/queue_processor.dart';
import 'package:safetysystem/core/sync/queued_operation_store.dart';
import 'package:safetysystem/core/sync/sync_queue.dart';
import 'package:safetysystem/features/emergency/data/queued_incident_sync.dart';
import 'package:safetysystem/features/emergency/data/queued_safety_check_sync.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';
import 'package:safetysystem/features/emergency/domain/safety_check.dart';

import '../../../support/database_rows.dart';
import '../../../support/fake_backend.dart';
import '../../../support/fake_clock.dart';
import '../../../support/fake_connectivity_monitor.dart';
import '../../../support/recording_logger.dart';

final _check = SafetyCheck(
  id: 'check-1',
  reason: RiskEventReason.routeDeviation,
  journeyId: 'journey-1',
  occurredAt: DateTime.utc(2026, 12, 7, 22, 31),
);

void main() {
  late AppDatabase database;
  late SyncQueue queue;
  late QueuedSafetyCheckSync sync;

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
    sync = QueuedSafetyCheckSync(queue);
  });
  tearDown(() async {
    await queue.dispose();
    await database.close();
  });

  Future<List<QueuedOperationRow>> rows() =>
      database.select(database.queuedOperations).get();

  ApiRequest requestOf(QueuedOperationRow row) =>
      ApiRequest.fromJson(jsonDecode(row.payload));

  group('QueuedSafetyCheckSync (API-11, BR-13, CLAUDE.md §4.5)', () {
    test('API-11 a check waiting for an answer is queued with its reason, '
        'journey and time in UTC', () async {
      await sync.putRiskEvent(_check);

      final row = (await rows()).single;
      expect(row.id, 'riskEvent:check-1');
      expect(row.type, OperationType.syncJourney);
      expect(row.priority, OperationPriority.normal);
      final request = requestOf(row);
      expect(request.method, HttpMethod.put);
      expect(request.path, '/risk-events/check-1');
      expect(request.body, {
        'journeyId': 'journey-1',
        'incidentId': null,
        'reason': 'route_deviation',
        'occurredAt': '2026-12-07T22:31:00.000Z',
        'outcome': 'pending',
        'respondedAt': null,
      });
    });

    test('BR-13 the outcome replaces the unsent check, with the answer time '
        'and the emergency it led to', () async {
      await sync.putRiskEvent(_check);

      await sync.putRiskEvent(
        _check.closedAs(
          SafetyCheckOutcome.help,
          respondedAt: DateTime.utc(2026, 12, 7, 22, 31, 20),
          incidentId: 'incident-1',
        ),
      );

      final body = requestOf((await rows()).single).body! as Map;
      expect(body['outcome'], 'help');
      expect(body['respondedAt'], '2026-12-07T22:31:20.000Z');
      expect(body['incidentId'], 'incident-1');
    });

    test(
      'API-11 each reason and outcome has the name the backend knows',
      () async {
        const reasons = {
          RiskEventReason.riskThreshold: 'risk_threshold',
          RiskEventReason.routeDeviation: 'route_deviation',
          RiskEventReason.journeyDelay: 'journey_delay',
        };
        const outcomes = {
          SafetyCheckOutcome.pending: 'pending',
          SafetyCheckOutcome.safe: 'safe',
          SafetyCheckOutcome.help: 'help',
          SafetyCheckOutcome.noResponse: 'no_response',
        };
        for (final MapEntry(key: reason, value: wireName) in reasons.entries) {
          final check = SafetyCheck(
            id: reason.name,
            reason: reason,
            occurredAt: testTime,
          );
          await sync.putRiskEvent(check);
          expect(
            await _bodyOf(rows, reason.name),
            containsPair('reason', wireName),
          );
        }
        for (final MapEntry(key: outcome, value: wireName)
            in outcomes.entries) {
          final check = SafetyCheck(
            id: outcome.name,
            reason: RiskEventReason.riskThreshold,
            occurredAt: testTime,
          ).closedAs(outcome);
          await sync.putRiskEvent(check);
          expect(
            await _bodyOf(rows, outcome.name),
            containsPair('outcome', wireName),
          );
        }
      },
    );

    test('CLAUDE.md §4.5 the incident a check led to is sent before the '
        'check', () async {
      await sync.putRiskEvent(_check);
      await QueuedIncidentSync(queue).putIncident(
        Incident(
          id: 'incident-1',
          trigger: IncidentTrigger.safetyCheck,
          startedAt: testTime,
        ),
      );

      final next = await QueuedOperationStore(database).next();

      expect(next?.id, 'incident:incident-1');
    });
  });
}

Future<Map<String, Object?>> _bodyOf(
  Future<List<QueuedOperationRow>> Function() rows,
  String checkId,
) async {
  final row = (await rows()).singleWhere(
    (row) => row.id == riskEventOperationId(checkId),
  );
  return (ApiRequest.fromJson(jsonDecode(row.payload)).body! as Map)
      .cast<String, Object?>();
}
