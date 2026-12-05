import 'package:drift/drift.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';

/// SRS 4.4 User: the signed-in user's profile, safety preferences and device,
/// as the backend last returned them. The push token stays on the server.
@DataClassName('UserRow')
class Users extends Table {
  /// The Firebase UID.
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get email => text()();

  /// E.164.
  TextColumn get phoneNumber => text()();
  TextColumn get accountStatus => textEnum<AccountStatus>()();
  TextColumn get language => textEnum<AppLanguage>()();
  IntColumn get safetyCheckTimeoutSeconds => integer()();
  IntColumn get routeDeviationMeters => integer()();
  IntColumn get delayThresholdMinutes => integer()();
  IntColumn get lowBatteryPercent => integer()();
  TextColumn get platform => textEnum<DevicePlatform>()();
  TextColumn get appVersion => text()();
  DateTimeColumn get registeredAt => dateTime()();
  DateTimeColumn get lastActiveAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// SRS 4.4 Consent (FR-57).
@DataClassName('ConsentRow')
class Consents extends Table {
  TextColumn get userId => text()();

  /// Null until the user confirms the mandatory onboarding.
  DateTimeColumn get onboardingConfirmedAt => dateTime().nullable()();
  BoolColumn get profileBackupEnabled =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {userId};
}

/// SRS 4.4 LearnedProfile: the user's learned context for risk detection. It
/// leaves the phone only as the optional backup encrypted with the user's
/// passphrase (FR-58).
@DataClassName('LearnedProfileRow')
class LearnedProfiles extends Table {
  TextColumn get userId => text()();
  BlobColumn get profileData => blob()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {userId};
}
