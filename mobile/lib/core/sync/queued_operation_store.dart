import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/sync/retry_wait.dart';

/// The queue could not be saved, for example because the phone's storage is
/// full. The user must be told (FR-44).
final class QueueSaveFailure implements Exception {
  const QueueSaveFailure(this.cause);

  final Object cause;

  @override
  String toString() => 'QueueSaveFailure: $cause';
}

/// The operations waiting for the backend, kept in the encrypted local
/// database so they survive a restart (FR-44, REL-2).
///
/// The result of a send (done, wait, set aside) applies only if the operation
/// still holds the request that was sent. A newer change queued meanwhile
/// stays queued and is sent next, so it is never lost.
final class QueuedOperationStore {
  QueuedOperationStore(this._database);

  final AppDatabase _database;

  $QueuedOperationsTable get _operations => _database.queuedOperations;

  /// Queues [request] under [id], the ID of the record it changes. An
  /// operation already queued for that record is not added again: the newer
  /// request replaces it and keeps its place in the queue (FR-44).
  /// Throws [QueueSaveFailure] when it can't be saved.
  Future<void> enqueue({
    required String id,
    required OperationType type,
    required OperationPriority priority,
    required ApiRequest request,
    required DateTime now,
  }) async {
    final payload = jsonEncode(request.toJson());
    try {
      await _database
          .into(_operations)
          .insert(
            QueuedOperationsCompanion.insert(
              id: id,
              type: type,
              payload: payload,
              priority: priority,
              status: OperationStatus.queued,
              nextAttemptAt: now,
              createdAt: now,
            ),
            onConflict: DoUpdate(
              (_) => QueuedOperationsCompanion(
                type: Value(type),
                payload: Value(payload),
                priority: Value(priority),
                status: const Value(OperationStatus.queued),
                attemptCount: const Value(0),
                nextAttemptAt: Value(now),
              ),
            ),
          );
    } on Exception catch (error) {
      throw QueueSaveFailure(error);
    }
  }

  /// Whether an operation for the record [id] is in the queue.
  Future<bool> contains(String id) async =>
      await (_database.select(
        _operations,
      )..where((operation) => operation.id.equals(id))).getSingleOrNull() !=
      null;

  /// The operation to send next: emergency operations first, then the rest in
  /// the order they were queued (FR-48). Set-aside operations wait for
  /// [resumeAll].
  Future<QueuedOperationRow?> next() {
    final query = _database.select(_operations)
      ..where(
        (operation) => operation.status.equalsValue(OperationStatus.queued),
      )
      ..orderBy([
        (operation) => OrderingTerm.desc(
          operation.priority.equalsValue(OperationPriority.emergency),
        ),
        (operation) => OrderingTerm.asc(operation.createdAt),
        (operation) => OrderingTerm.asc(operation.id),
      ])
      ..limit(1);
    return query.getSingleOrNull();
  }

  Future<void> markSending(QueuedOperationRow operation) => _update(
    operation,
    const QueuedOperationsCompanion(status: Value(OperationStatus.sending)),
  );

  /// The backend has the change: the operation leaves the queue.
  Future<void> complete(QueuedOperationRow operation) async {
    final sent = _database.delete(_operations)
      ..where(
        (row) =>
            row.id.equals(operation.id) & row.payload.equals(operation.payload),
      );
    await sent.go();
  }

  /// The backend could not take it now: it waits longer after each failure in
  /// a row before it is tried again (FR-45).
  Future<void> retryLater(QueuedOperationRow operation, DateTime now) {
    final failedAttempts = operation.attemptCount + 1;
    return _update(
      operation,
      QueuedOperationsCompanion(
        status: const Value(OperationStatus.queued),
        attemptCount: Value(failedAttempts),
        nextAttemptAt: Value(now.add(retryWait(failedAttempts))),
      ),
    );
  }

  /// The backend refused it: it is kept, but the rest of the queue goes on
  /// without it until [resumeAll] (DECISIONS D-025).
  Future<void> setAside(QueuedOperationRow operation) => _update(
    operation,
    QueuedOperationsCompanion(
      status: const Value(OperationStatus.failed),
      attemptCount: Value(operation.attemptCount + 1),
    ),
  );

  /// Makes every operation due again at [now], with its waits starting over:
  /// those set aside, those that waited, and any whose sending the app's stop
  /// interrupted (FR-48, REL-2). Called at start-up and when the connection
  /// comes back.
  Future<void> resumeAll(DateTime now) => _database
      .update(_operations)
      .write(
        QueuedOperationsCompanion(
          status: const Value(OperationStatus.queued),
          attemptCount: const Value(0),
          nextAttemptAt: Value(now),
        ),
      );

  Future<void> _update(
    QueuedOperationRow operation,
    QueuedOperationsCompanion changes,
  ) async {
    final sameRequest = _database.update(_operations)
      ..where(
        (row) =>
            row.id.equals(operation.id) & row.payload.equals(operation.payload),
      );
    await sameRequest.write(changes);
  }
}
