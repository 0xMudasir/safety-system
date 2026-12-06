import 'package:drift/drift.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/features/onboarding/domain/onboarding_sources.dart';

/// [LocalOnboarding] in the encrypted database. The Consent row keeps the
/// confirmation made on this phone; signing in copies only the backup choice
/// from the backend, so a new phone goes through onboarding again (D-029).
final class OnboardingStore implements LocalOnboarding {
  const OnboardingStore(this._database);

  final AppDatabase _database;

  @override
  Future<bool> isConfirmed(String userId) async =>
      (await _consentOf(userId))?.onboardingConfirmedAt != null;

  @override
  Future<bool> profileBackupEnabled(String userId) async =>
      (await _consentOf(userId))?.profileBackupEnabled ?? false;

  @override
  Future<void> confirm(String userId, DateTime at) => _database
      .into(_database.consents)
      .insert(
        ConsentsCompanion.insert(
          userId: userId,
          onboardingConfirmedAt: Value(at),
        ),
        onConflict: DoUpdate(
          (_) => ConsentsCompanion(onboardingConfirmedAt: Value(at)),
        ),
      );

  /// An emergency not ended yet, or a journey still active.
  @override
  Future<bool> hasSafetyActivity(String userId) {
    final activeEmergency = existsQuery(
      _database.select(_database.incidents)..where(
        (incident) =>
            incident.userId.equals(userId) & incident.endedAt.isNull(),
      ),
    );
    final activeJourney = existsQuery(
      _database.select(_database.journeys)..where(
        (journey) =>
            journey.userId.equals(userId) &
            journey.status.equalsValue(JourneyStatus.active),
      ),
    );
    final running = activeEmergency | activeJourney;
    return _database
        .selectExpressions([running])
        .map((row) => row.read(running)!)
        .getSingle();
  }

  /// Drift's notice of each write to the two tables. A watched query would
  /// do too, but it leaves a timer behind when it is cancelled.
  @override
  Stream<void> safetyActivityChanges() => _database.tableUpdates(
    TableUpdateQuery.onAllTables([_database.incidents, _database.journeys]),
  );

  Future<ConsentRow?> _consentOf(String userId) => (_database.select(
    _database.consents,
  )..where((consent) => consent.userId.equals(userId))).getSingleOrNull();
}
