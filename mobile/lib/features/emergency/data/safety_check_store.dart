import 'package:drift/drift.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/features/emergency/domain/safety_check.dart';
import 'package:safetysystem/features/emergency/domain/safety_check_sources.dart';

/// [LocalSafetyChecks] in the encrypted database: the RiskEvents rows, and
/// the response time from the user's profile (SED-6).
final class SafetyCheckStore implements LocalSafetyChecks {
  const SafetyCheckStore(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(String userId, SafetyCheck check) => _database
      .into(_database.riskEvents)
      .insertOnConflictUpdate(
        RiskEventsCompanion.insert(
          id: check.id,
          userId: userId,
          journeyId: Value(check.journeyId),
          incidentId: Value(check.incidentId),
          reason: check.reason,
          occurredAt: check.occurredAt,
          outcome: check.outcome,
          respondedAt: Value(check.respondedAt),
        ),
      );

  @override
  Future<SafetyCheck?> pending(String userId) async {
    final row =
        await (_database.select(_database.riskEvents)
              ..where(
                (event) =>
                    event.userId.equals(userId) &
                    event.outcome.equalsValue(SafetyCheckOutcome.pending),
              )
              ..orderBy([(event) => OrderingTerm.desc(event.occurredAt)])
              ..limit(1))
            .getSingleOrNull();
    return row == null
        ? null
        : SafetyCheck(
            id: row.id,
            reason: row.reason,
            journeyId: row.journeyId,
            occurredAt: row.occurredAt.toUtc(),
          );
  }

  @override
  Future<Duration?> responseTime(String userId) async {
    final user = await (_database.select(
      _database.users,
    )..where((user) => user.id.equals(userId))).getSingleOrNull();
    return user == null
        ? null
        : Duration(seconds: user.safetyCheckTimeoutSeconds);
  }
}
