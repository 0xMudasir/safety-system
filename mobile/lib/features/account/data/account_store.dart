import 'package:drift/drift.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/time/clock.dart';
import 'package:safetysystem/features/account/domain/account.dart';
import 'package:safetysystem/features/account/domain/account_sources.dart';

/// [LocalAccount] in the encrypted database, so the app knows who is signed
/// in without the network (FR-53).
final class AccountStore implements LocalAccount {
  const AccountStore({required this._database, required this._clock});

  final AppDatabase _database;
  final Clock _clock;

  @override
  Future<bool> hasProfile(String userId) async {
    final row = await (_database.select(
      _database.users,
    )..where((user) => user.id.equals(userId))).getSingleOrNull();
    return row != null;
  }

  /// The backend answered, so the account is active.
  @override
  Future<void> save(AccountProfile profile, AccountSnapshot account) =>
      _database.transaction(() async {
        final preferences = account.preferences;
        await _database
            .into(_database.users)
            .insertOnConflictUpdate(
              UsersCompanion.insert(
                id: profile.id,
                name: profile.name,
                email: profile.email,
                phoneNumber: profile.phoneNumber,
                accountStatus: AccountStatus.active,
                language: profile.language,
                safetyCheckTimeoutSeconds:
                    preferences.safetyCheckTimeoutSeconds,
                routeDeviationMeters: preferences.routeDeviationMeters,
                delayThresholdMinutes: preferences.delayThresholdMinutes,
                lowBatteryPercent: preferences.lowBatteryPercent,
                platform: profile.platform,
                appVersion: profile.appVersion,
                registeredAt: profile.registeredAt,
                lastActiveAt: _clock.now(),
              ),
            );
        // Only the backup choice: onboarding is confirmed on each phone, so a
        // new phone goes through it again (FR-50, D-029).
        final consent = account.consent;
        if (consent != null) {
          await _database
              .into(_database.consents)
              .insertOnConflictUpdate(
                ConsentsCompanion.insert(
                  userId: profile.id,
                  profileBackupEnabled: Value(consent.profileBackupEnabled),
                ),
              );
        }
      });
}
