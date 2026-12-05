import 'package:drift/drift.dart';
import 'package:safetysystem/core/domain/enums.dart';

/// SRS 4.4 QueuedOperation: an operation waiting for internet (FR-44). Its id
/// is also the record id the backend uses to ignore a resent request (BR-13).
@DataClassName('QueuedOperationRow')
class QueuedOperations extends Table {
  TextColumn get id => text()();
  TextColumn get type => textEnum<OperationType>()();

  /// JSON.
  TextColumn get payload => text()();
  TextColumn get priority => textEnum<OperationPriority>()();
  TextColumn get status => textEnum<OperationStatus>()();
  IntColumn get attemptCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextAttemptAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
