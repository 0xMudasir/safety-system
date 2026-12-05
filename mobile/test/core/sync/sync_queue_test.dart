import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/network/api_failure.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/sync/queue_processor.dart';
import 'package:safetysystem/core/sync/queued_operation_store.dart';
import 'package:safetysystem/core/sync/sync_queue.dart';

import '../../support/fake_backend.dart';
import '../../support/fake_clock.dart';
import '../../support/fake_connectivity_monitor.dart';
import '../../support/fake_timers.dart';
import '../../support/queued_requests.dart';
import '../../support/recording_logger.dart';

late AppDatabase _database;
late FakeBackend _backend;
late FakeClock _clock;
late FakeConnectivityMonitor _connectivity;
late FakeTimers _timers;
late RecordingLogger _logger;
final _queues = <SyncQueue>[];
final _folders = <Directory>[];

/// Starts a queue on [_database], as the app does at start-up.
Future<SyncQueue> _startQueue() async {
  final store = QueuedOperationStore(_database);
  final queue = SyncQueue(
    store: store,
    processor: QueueProcessor(
      store: store,
      apiClient: _backend,
      clock: _clock,
      logger: _logger,
    ),
    connectivity: _connectivity,
    clock: _clock,
    logger: _logger,
    startTimer: _timers.start,
  );
  _queues.add(queue);
  await queue.start();
  await queue.idle;
  return queue;
}

Future<void> _enqueue(
  SyncQueue queue,
  String id,
  ApiRequest request, {
  OperationPriority priority = OperationPriority.normal,
}) async {
  await queue.enqueue(
    id: id,
    type: priority == OperationPriority.emergency
        ? OperationType.sendAlert
        : OperationType.syncJourney,
    priority: priority,
    request: request,
  );
  await queue.idle;
  _clock.advance(const Duration(seconds: 1));
}

Future<List<QueuedOperationRow>> _rows() =>
    _database.select(_database.queuedOperations).get();

void main() {
  setUp(() {
    _database = AppDatabase(NativeDatabase.memory());
    _backend = FakeBackend();
    _clock = FakeClock(DateTime.utc(2026, 12, 5, 9));
    _connectivity = FakeConnectivityMonitor(connected: true);
    _timers = FakeTimers();
    _logger = RecordingLogger();
  });

  tearDown(() async {
    for (final queue in _queues) {
      await queue.dispose();
    }
    _queues.clear();
    await _connectivity.close();
    await _database.close();
    for (final folder in _folders) {
      folder.deleteSync(recursive: true);
    }
    _folders.clear();
  });

  group('Sync queue (FR-43, FR-44, FR-45, FR-48, REL-2, REL-5)', () {
    test(
      'FR-44 sends a new operation at once when the phone is connected',
      () async {
        final queue = await _startQueue();

        await _enqueue(queue, 'j-1', journeyPut('j-1'));

        expect(_backend.receivedPaths, ['/journeys/j-1']);
        expect(await _rows(), isEmpty);
      },
    );

    test('FR-43 FR-44 keeps operations while the phone is offline and sends nothing', () async {
      _connectivity.disconnect();
      final queue = await _startQueue();

      await _enqueue(queue, 'j-1', journeyPut('j-1'));
      await _enqueue(
        queue,
        'a-1',
        alertPut('a-1'),
        priority: OperationPriority.emergency,
      );

      expect(_backend.received, isEmpty);
      expect(await _rows(), hasLength(2));
    });

    test('FR-48 sends the queue when the connection comes back, emergency operations first', () async {
      _connectivity.disconnect();
      final queue = await _startQueue();
      await _enqueue(queue, 'j-1', journeyPut('j-1'));
      await _enqueue(
        queue,
        'a-1',
        alertPut('a-1'),
        priority: OperationPriority.emergency,
      );
      await _enqueue(queue, 'j-2', journeyPut('j-2'));
      await _enqueue(
        queue,
        'a-2',
        alertPut('a-2'),
        priority: OperationPriority.emergency,
      );

      _connectivity.connect();
      await queue.idle;

      expect(_backend.receivedPaths, [
        '/emergency-alerts/a-1',
        '/emergency-alerts/a-2',
        '/journeys/j-1',
        '/journeys/j-2',
      ]);
      expect(await _rows(), isEmpty);
    });

    test('FR-48 when the connection comes back, operations that were waiting or set aside are sent at once', () async {
      final queue = await _startQueue();
      _backend.failures['/journeys/j-1'] = apiError(409, ApiErrorCode.conflict);
      await _enqueue(queue, 'j-1', journeyPut('j-1'));
      _backend.unreachable = true;
      await _enqueue(queue, 'j-2', journeyPut('j-2'));
      expect(_backend.received, isEmpty);
      expect(
        (await _rows()).map((row) => (row.id, row.status, row.attemptCount)),
        unorderedEquals([
          ('j-1', OperationStatus.failed, 1),
          ('j-2', OperationStatus.queued, 1),
        ]),
      );
      _backend
        ..failures.clear()
        ..unreachable = false;

      _connectivity
        ..disconnect()
        ..connect();
      await queue.idle;

      expect(_backend.receivedPaths, ['/journeys/j-1', '/journeys/j-2']);
    });

    test('FR-45 tries again when the wait is over, and waits longer after each failure', () async {
      final queue = await _startQueue();
      _backend.unreachable = true;
      await _enqueue(queue, 'j-1', journeyPut('j-1'));
      expect(_timers.active?.wait, const Duration(seconds: 5));

      _clock.advance(const Duration(seconds: 4));
      _timers.active!.fire();
      await queue.idle;
      expect(_timers.active?.wait, const Duration(seconds: 10));

      _backend.unreachable = false;
      _clock.advance(const Duration(seconds: 10));
      _timers.active!.fire();
      await queue.idle;
      expect(_backend.receivedPaths, ['/journeys/j-1']);
      expect(_timers.active, isNull);
    });

    test(
      'REL-2 queued operations survive an app restart and are sent after it',
      () async {
        final folder = Directory.systemTemp.createTempSync('pingo_queue_test');
        _folders.add(folder);
        final file = File('${folder.path}${Platform.pathSeparator}pingo.db');
        await _database.close();
        _database = AppDatabase(NativeDatabase(file));
        _connectivity.disconnect();
        final beforeRestart = await _startQueue();
        await _enqueue(beforeRestart, 'j-1', journeyPut('j-1'));
        await _enqueue(
          beforeRestart,
          'a-1',
          alertPut('a-1'),
          priority: OperationPriority.emergency,
        );

        await beforeRestart.dispose();
        _queues.remove(beforeRestart);
        await _database.close();
        _database = AppDatabase(NativeDatabase(file));
        _connectivity.connect();
        await _startQueue();

        expect(_backend.receivedPaths, [
          '/emergency-alerts/a-1',
          '/journeys/j-1',
        ]);
        expect(await _rows(), isEmpty);
      },
    );

    test('REL-5 BR-13 an operation whose sending was cut off is sent again after a restart, and the backend keeps one record', () async {
      final store = QueuedOperationStore(_database);
      final request = journeyPut('j-1');
      await queue(store, 'j-1', request, now: _clock.now());
      await store.markSending((await store.next())!);
      await _backend.send(request);

      await _startQueue();

      expect(_backend.receivedPaths, ['/journeys/j-1', '/journeys/j-1']);
      expect(_backend.records, {'/journeys/j-1': request.body});
      expect(await _rows(), isEmpty);
    });

    test(
      'D-025 a set-aside operation is tried again after a restart',
      () async {
        final beforeRestart = await _startQueue();
        _backend.failures['/journeys/j-1'] = apiError(
          400,
          ApiErrorCode.validationFailed,
        );
        await _enqueue(beforeRestart, 'j-1', journeyPut('j-1'));
        expect((await _rows()).single.status, OperationStatus.failed);
        _backend.failures.clear();
        await beforeRestart.dispose();
        _queues.remove(beforeRestart);

        await _startQueue();

        expect(_backend.receivedPaths, ['/journeys/j-1']);
        expect(await _rows(), isEmpty);
      },
    );

    test('REL-6 a queue that cannot be read is logged as an error and does not stop the app', () async {
      final queue = await _startQueue();
      await _database.customStatement('DROP TABLE queued_operations');
      _connectivity
        ..disconnect()
        ..connect();
      await queue.idle;

      expect(_logger.entries.single.$1, LogLevel.error);
    });
  });
}
