import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/sync/queue_processor.dart';
import 'package:safetysystem/core/sync/queued_operation_store.dart';
import 'package:safetysystem/core/sync/sync_queue.dart';
import 'package:safetysystem/features/alerts/data/queued_alert_sync.dart';
import 'package:safetysystem/features/alerts/domain/emergency_alert.dart';
import 'package:safetysystem/features/emergency/data/queued_incident_sync.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';

import '../../../support/database_rows.dart';
import '../../../support/fake_backend.dart';
import '../../../support/fake_clock.dart';
import '../../../support/fake_connectivity_monitor.dart';
import '../../../support/recording_logger.dart';

EmergencyAlert _smsAlert({
  AlertStatus status = AlertStatus.successful,
  String? failureReason,
}) => EmergencyAlert(
  id: 'alert-1',
  incidentId: 'i-1',
  trustedContactId: 'contact-1',
  channel: AlertChannel.sms,
  status: status,
  attemptCount: 1,
  createdAt: DateTime.utc(2026, 12, 7, 22, 31, 2),
  // In local time, to show the request carries it in UTC.
  lastAttemptAt: DateTime.utc(2026, 12, 7, 22, 31, 3).toLocal(),
  failureReason: failureReason,
);

void main() {
  late AppDatabase database;
  late QueuedOperationStore store;
  late FakeClock clock;
  late SyncQueue queue;
  late QueuedAlertSync sync;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    final logger = RecordingLogger();
    store = QueuedOperationStore(database);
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
    sync = QueuedAlertSync(queue);
  });
  tearDown(() async {
    await queue.dispose();
    await database.close();
  });

  Future<List<QueuedOperationRow>> rows() =>
      database.select(database.queuedOperations).get();

  ApiRequest requestOf(QueuedOperationRow row) =>
      ApiRequest.fromJson(jsonDecode(row.payload));

  group('QueuedAlertSync (FR-23, FR-48, BR-13)', () {
    test('API-19 an SMS result is queued as an emergency operation under the '
        'ID the phone made, with its times in UTC', () async {
      await sync.smsAlertChanged(_smsAlert());

      final row = (await rows()).single;
      expect(row.id, 'alert:alert-1');
      expect(row.type, OperationType.sendAlert);
      expect(row.priority, OperationPriority.emergency);
      final request = requestOf(row);
      expect(request.method, HttpMethod.put);
      expect(request.path, '/emergency-alerts/alert-1');
      expect(request.body, {
        'incidentId': 'i-1',
        'trustedContactId': 'contact-1',
        'channel': 'sms',
        'status': 'successful',
        'attemptCount': 1,
        'lastAttemptAt': '2026-12-07T22:31:03.000Z',
        'failureReason': null,
      });
    });

    test('API-19 FR-27 a failed SMS goes with the reason it failed', () async {
      await sync.smsAlertChanged(
        _smsAlert(
          status: AlertStatus.failed,
          failureReason: SmsFailureReason.notSent,
        ),
      );

      final body = requestOf((await rows()).single).body! as Map;
      expect(body['status'], 'failed');
      expect(body['failureReason'], 'sms_not_sent');
    });

    test('API-19 FR-27 an alert not tried yet goes with no attempts and no '
        'attempt time', () async {
      await sync.smsAlertChanged(
        EmergencyAlert(
          id: 'alert-1',
          incidentId: 'i-1',
          trustedContactId: 'contact-1',
          channel: AlertChannel.sms,
          status: AlertStatus.pending,
          attemptCount: 0,
          createdAt: DateTime.utc(2026, 12, 7, 22, 31, 2),
        ),
      );

      final body = requestOf((await rows()).single).body! as Map;
      expect(body['attemptCount'], 0);
      expect(body['lastAttemptAt'], isNull);
    });

    test('API-19 each status has the name the backend knows', () async {
      const wireNames = {
        AlertStatus.pending: 'pending',
        AlertStatus.successful: 'successful',
        AlertStatus.failed: 'failed',
        AlertStatus.retrying: 'retrying',
      };
      for (final MapEntry(key: status, value: wireName) in wireNames.entries) {
        await sync.smsAlertChanged(_smsAlert(status: status));
        expect(
          (requestOf((await rows()).single).body! as Map)['status'],
          wireName,
        );
      }
    });

    test('FR-44 a later result of the same alert takes the place of the one '
        'still waiting', () async {
      await sync.smsAlertChanged(
        _smsAlert(
          status: AlertStatus.failed,
          failureReason: SmsFailureReason.notSent,
        ),
      );

      await sync.smsAlertChanged(_smsAlert());

      final body = requestOf((await rows()).single).body! as Map;
      expect(body['status'], 'successful');
      expect(body['failureReason'], isNull);
    });

    test('BR-13 the backend has the incident first: the SMS result, queued '
        'after it, is sent after it', () async {
      await QueuedIncidentSync(queue).putIncident(
        Incident(
          id: 'i-1',
          trigger: IncidentTrigger.manual,
          startedAt: testTime,
        ),
      );
      clock.advance(const Duration(milliseconds: 1));

      await sync.smsAlertChanged(_smsAlert());

      expect((await store.next())?.id, 'incident:i-1');
    });
  });
}
