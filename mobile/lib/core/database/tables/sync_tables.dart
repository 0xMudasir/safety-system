import 'package:drift/drift.dart';
import 'package:safetysystem/core/domain/enums.dart';

/// SRS 4.4 QueuedOperation: an operation waiting for the backend (FR-44).
/// Its id is the ID of the record it changes, so a newer change to that record
/// replaces the queued one instead of being added again (FR-44). The request
/// names the same record, so the backend stores a resend once (BR-13).
@DataClassName('QueuedOperationRow')
class QueuedOperations extends Table {
  TextColumn get id => text()();
  TextColumn get type => textEnum<OperationType>()();

  /// The request, as JSON (`ApiRequest.toJson`).
  TextColumn get payload => text()();
  TextColumn get priority => textEnum<OperationPriority>()();
  TextColumn get status => textEnum<OperationStatus>()();
  IntColumn get attemptCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextAttemptAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
