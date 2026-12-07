import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/sync/queued_operation_store.dart';

import '../../support/queued_requests.dart';

final _start = DateTime.utc(2026, 12, 5, 9);

late AppDatabase _database;
late QueuedOperationStore _store;

DateTime _at(int seconds) => _start.add(Duration(seconds: seconds));

Future<List<QueuedOperationRow>> _rows() =>
    _database.select(_database.queuedOperations).get();

ApiRequest _requestOf(QueuedOperationRow operation) =>
    ApiRequest.fromJson(jsonDecode(operation.payload));

/// Takes the operations out in the order the queue gives them.
Future<List<String>> _drain() async {
  final ids = <String>[];
  for (
    var next = await _store.next();
    next != null;
    next = await _store.next()
  ) {
    ids.add(next.id);
    await _store.complete(next);
  }
  return ids;
}

void main() {
  setUp(() {
    _database = AppDatabase(NativeDatabase.memory());
    _store = QueuedOperationStore(_database);
  });
  tearDown(() => _database.close());

  group('Queued operations (FR-44, FR-45, FR-48)', () {
    test('FR-44 keeps a new operation with its request, due at once', () async {
      await queue(_store, 'j-1', journeyPut('j-1'), now: _start);

      final operation = (await _rows()).single;
      expect(operation.id, 'j-1');
      expect(operation.type, OperationType.syncJourney);
      expect(operation.priority, OperationPriority.normal);
      expect(operation.status, OperationStatus.queued);
      expect(operation.attemptCount, 0);
      expect(operation.nextAttemptAt, _start);
      expect(_requestOf(operation).path, '/journeys/j-1');
    });

    test('FR-44 an operation already queued is not added again: the newer request replaces it and keeps its place', () async {
      await queue(_store, 'j-1', journeyPut('j-1'), now: _at(0));
      await queue(_store, 'j-2', journeyPut('j-2'), now: _at(1));
      await queue(
        _store,
        'j-1',
        journeyPut('j-1', status: 'ended'),
        now: _at(2),
      );

      final rows = await _rows();
      expect(rows, hasLength(2));
      final first = (await _store.next())!;
      expect(first.id, 'j-1');
      expect(first.createdAt, _at(0));
      expect(_requestOf(first).body?['status'], 'ended');
    });

    test('FR-45 a newer change to a waiting or set-aside operation is due at once, its waits starting over', () async {
      await queue(_store, 'j-1', journeyPut('j-1'), now: _at(0));
      await _store.retryLater((await _store.next())!, _at(0));
      await _store.setAside((await _rows()).single);

      await queue(
        _store,
        'j-1',
        journeyPut('j-1', status: 'ended'),
        now: _at(2),
      );

      final operation = (await _rows()).single;
      expect(operation.status, OperationStatus.queued);
      expect(operation.attemptCount, 0);
      expect(operation.nextAttemptAt, _at(2));
    });

    test('FR-48 gives emergency operations first, then the rest in the order they were queued', () async {
      await queue(_store, 'n-1', journeyPut('n-1'), now: _at(0));
      await queue(
        _store,
        'e-1',
        alertPut('e-1'),
        now: _at(1),
        priority: OperationPriority.emergency,
      );
      await queue(_store, 'n-2', journeyPut('n-2'), now: _at(2));
      await queue(
        _store,
        'e-2',
        alertPut('e-2'),
        now: _at(3),
        priority: OperationPriority.emergency,
      );

      expect(await _drain(), ['e-1', 'e-2', 'n-1', 'n-2']);
    });

    test('FR-45 an operation that failed waits 5 s, then twice as long after the next failure', () async {
      await queue(_store, 'j-1', journeyPut('j-1'), now: _start);

      await _store.retryLater((await _store.next())!, _at(0));
      var operation = (await _rows()).single;
      expect(operation.attemptCount, 1);
      expect(operation.nextAttemptAt, _at(5));
      expect(operation.status, OperationStatus.queued);

      await _store.retryLater(operation, _at(5));
      operation = (await _rows()).single;
      expect(operation.attemptCount, 2);
      expect(operation.nextAttemptAt, _at(15));
    });

    test('D-025 a set-aside operation is kept but skipped, until everything resumes in its old place', () async {
      await queue(_store, 'j-1', journeyPut('j-1'), now: _at(0));
      await queue(_store, 'j-2', journeyPut('j-2'), now: _at(1));

      await _store.setAside((await _store.next())!);
      expect((await _store.next())!.id, 'j-2');
      expect(
        (await _rows()).firstWhere((row) => row.id == 'j-1').status,
        OperationStatus.failed,
      );

      await _store.resumeAll(_at(10));
      expect(await _drain(), ['j-1', 'j-2']);
    });

    test('REL-2 resuming makes an interrupted send and every wait due again, with the waits starting over', () async {
      await queue(_store, 'j-1', journeyPut('j-1'), now: _at(0));
      await queue(_store, 'j-2', journeyPut('j-2'), now: _at(1));
      await _store.markSending((await _store.next())!);
      final waiting = (await _rows()).firstWhere((row) => row.id == 'j-2');
      await _store.retryLater(waiting.copyWith(attemptCount: 6), _at(1));

      await _store.resumeAll(_at(20));

      for (final operation in await _rows()) {
        expect(operation.status, OperationStatus.queued);
        expect(operation.attemptCount, 0);
        expect(operation.nextAttemptAt, _at(20));
      }
    });

    test('BR-13 the result of a send applies only to the request that was sent, so a newer change is never lost', () async {
      await queue(_store, 'j-1', journeyPut('j-1'), now: _at(0));
      final sent = (await _store.next())!;
      await _store.markSending(sent);
      await queue(
        _store,
        'j-1',
        journeyPut('j-1', status: 'ended'),
        now: _at(1),
      );

      await _store.complete(sent);
      await _store.retryLater(sent, _at(2));
      await _store.setAside(sent);

      final operation = (await _rows()).single;
      expect(_requestOf(operation).body?['status'], 'ended');
      expect(operation.status, OperationStatus.queued);
      expect(operation.attemptCount, 0);
    });

    test(
      'FR-44 tells whether a record still has an operation waiting',
      () async {
        await queue(_store, 'j-1', journeyPut('j-1'), now: _start);

        expect(await _store.contains('j-1'), isTrue);
        expect(await _store.contains('j-2'), isFalse);

        await _store.complete((await _rows()).single);
        expect(await _store.contains('j-1'), isFalse);
      },
    );

    test("FR-44 tells the caller when the queue can't be saved", () async {
      await _database.customStatement(
        'CREATE TRIGGER storage_full BEFORE INSERT ON queued_operations '
        "BEGIN SELECT RAISE(ABORT, 'database or disk is full'); END",
      );

      await expectLater(
        queue(_store, 'j-1', journeyPut('j-1'), now: _start),
        throwsA(isA<QueueSaveFailure>()),
      );
    });
  });
}
