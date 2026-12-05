import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/network/api_failure.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/sync/queue_processor.dart';
import 'package:safetysystem/core/sync/queued_operation_store.dart';

import '../../support/fake_backend.dart';
import '../../support/fake_clock.dart';
import '../../support/queued_requests.dart';
import '../../support/recording_logger.dart';

final _start = DateTime.utc(2026, 12, 5, 9);

late AppDatabase _database;
late QueuedOperationStore _store;
late FakeBackend _backend;
late FakeClock _clock;
late RecordingLogger _logger;
late QueueProcessor _processor;

Future<void> _queue(
  String id,
  ApiRequest request, {
  OperationPriority priority = OperationPriority.normal,
}) async {
  await queue(_store, id, request, now: _clock.now(), priority: priority);
  _clock.advance(const Duration(seconds: 1));
}

Future<List<QueuedOperationRow>> _rows() =>
    _database.select(_database.queuedOperations).get();

Future<QueuedOperationRow> _row(String id) async =>
    (await _rows()).singleWhere((row) => row.id == id);

void main() {
  setUp(() {
    _database = AppDatabase(NativeDatabase.memory());
    _store = QueuedOperationStore(_database);
    _backend = FakeBackend();
    _clock = FakeClock(_start);
    _logger = RecordingLogger();
    _processor = QueueProcessor(
      store: _store,
      apiClient: _backend,
      clock: _clock,
      logger: _logger,
    );
  });
  tearDown(() => _database.close());

  group('Sending the queue (FR-45, FR-48)', () {
    test('FR-48 sends emergency operations first, then the rest in the order they were queued, and empties the queue', () async {
      await _queue('j-1', journeyPut('j-1'));
      await _queue(
        'a-1',
        alertPut('a-1'),
        priority: OperationPriority.emergency,
      );
      await _queue('j-2', journeyPut('j-2'));
      await _queue(
        'a-2',
        alertPut('a-2'),
        priority: OperationPriority.emergency,
      );

      await _processor.processDue();

      expect(_backend.receivedPaths, [
        '/emergency-alerts/a-1',
        '/emergency-alerts/a-2',
        '/journeys/j-1',
        '/journeys/j-2',
      ]);
      expect(await _rows(), isEmpty);
    });

    test("FR-45 when the backend can't be reached, the operation waits 5 s and nothing after it is sent", () async {
      await _queue('j-1', journeyPut('j-1'));
      await _queue('j-2', journeyPut('j-2'));
      _backend.unreachable = true;

      await _processor.processDue();

      final failed = await _row('j-1');
      expect(failed.attemptCount, 1);
      expect(
        failed.nextAttemptAt,
        _clock.now().add(const Duration(seconds: 5)),
      );
      expect(failed.status, OperationStatus.queued);
      expect((await _row('j-2')).attemptCount, 0);
      expect(_backend.received, isEmpty);
    });

    test(
      'FR-45 sends nothing before the wait is over, and everything once it is',
      () async {
        await _queue('j-1', journeyPut('j-1'));
        await _queue('j-2', journeyPut('j-2'));
        _backend.unreachable = true;
        await _processor.processDue();
        _backend.unreachable = false;

        _clock.advance(const Duration(seconds: 4));
        await _processor.processDue();
        expect(_backend.received, isEmpty);

        _clock.advance(const Duration(seconds: 1));
        await _processor.processDue();
        expect(_backend.receivedPaths, ['/journeys/j-1', '/journeys/j-2']);
      },
    );

    test('FR-45 an expired sign-in (401) or a server error (500) waits like a lost connection', () async {
      for (final failure in [
        apiError(401, ApiErrorCode.unauthenticated),
        apiError(500, ApiErrorCode.internalError),
      ]) {
        await _queue('j-1', journeyPut('j-1'));
        await _queue('j-2', journeyPut('j-2'));
        _backend.failures['/journeys/j-1'] = failure;

        await _processor.processDue();

        expect((await _row('j-1')).attemptCount, 1, reason: '$failure');
        expect(_backend.received, isEmpty, reason: '$failure');
        await _database.delete(_database.queuedOperations).go();
      }
    });

    test('D-025 a refused operation is set aside and logged without its content, and the rest are sent', () async {
      for (final failure in [
        apiError(400, ApiErrorCode.validationFailed),
        apiError(403, ApiErrorCode.forbidden),
        apiError(404, ApiErrorCode.notFound),
        apiError(409, ApiErrorCode.conflict),
      ]) {
        _logger.entries.clear();
        _backend.received.clear();
        await _queue('j-1', journeyPut('j-1'));
        await _queue('j-2', journeyPut('j-2'));
        _backend.failures['/journeys/j-1'] = failure;

        await _processor.processDue();

        final setAside = await _row('j-1');
        expect(setAside.status, OperationStatus.failed, reason: '$failure');
        expect(setAside.attemptCount, 1);
        expect(_backend.receivedPaths, ['/journeys/j-2']);
        final (level, message) = _logger.entries.single;
        expect(level, LogLevel.warn);
        expect(message, contains('j-1'));
        expect(message, isNot(contains('Home')));
        await _database.delete(_database.queuedOperations).go();
      }
    });

    test('D-016 a DELETE of something the backend no longer has (404) leaves the queue', () async {
      const unshare = ApiRequest.delete('/incidents/i-1/shares/c-1');
      await _queue('share-i-1-c-1', unshare);
      _backend.failures[unshare.path] = apiError(404, ApiErrorCode.notFound);

      await _processor.processDue();

      expect(await _rows(), isEmpty);
      expect(_logger.entries, isEmpty);
    });

    test('BR-13 a change queued while the older one was being sent is sent next, and the backend keeps one record', () async {
      await _queue('j-1', journeyPut('j-1'));
      var changedWhileSending = false;
      _backend.whileSending = (request) async {
        if (!changedWhileSending) {
          changedWhileSending = true;
          await _queue('j-1', journeyPut('j-1', status: 'ended'));
        }
      };

      await _processor.processDue();

      expect(_backend.receivedPaths, ['/journeys/j-1', '/journeys/j-1']);
      expect(_backend.records, {
        '/journeys/j-1': journeyPut('j-1', status: 'ended').body,
      });
      expect(await _rows(), isEmpty);
    });

    test(
      'D-025 an operation that cannot be read is set aside and logged',
      () async {
        await _database
            .into(_database.queuedOperations)
            .insert(
              QueuedOperationsCompanion.insert(
                id: 'broken',
                type: OperationType.syncJourney,
                payload: 'not JSON',
                priority: OperationPriority.normal,
                status: OperationStatus.queued,
                nextAttemptAt: _start,
                createdAt: _start,
              ),
            );
        await _queue('j-1', journeyPut('j-1'));

        await _processor.processDue();

        expect((await _row('broken')).status, OperationStatus.failed);
        expect(_backend.receivedPaths, ['/journeys/j-1']);
        expect(_logger.entries.single.$1, LogLevel.warn);
      },
    );
  });
}
