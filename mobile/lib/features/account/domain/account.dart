import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';

/// What the user enters on SCR-06 Profile (FR-53, API-03).
final class ProfileDetails {
  const ProfileDetails({
    required this.name,
    required this.phoneNumber,
    required this.language,
  });

  final String name;

  /// E.164.
  final String phoneNumber;

  /// The language the app is showing, which the backend also uses for the
  /// user's SMS text (UI-6).
  final AppLanguage language;
}

/// The profile the backend holds (API-02).
final class AccountProfile {
  const AccountProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.language,
    required this.platform,
    required this.appVersion,
    required this.registeredAt,
  });

  final String id;
  final String name;
  final String email;
  final String phoneNumber;
  final AppLanguage language;
  final DevicePlatform platform;
  final String appVersion;
  final DateTime registeredAt;
}

/// The user's safety preferences, with the system defaults for any they
/// haven't changed (BR-2, API-02).
final class SafetyPreferences {
  const SafetyPreferences({
    required this.safetyCheckTimeoutSeconds,
    required this.routeDeviationMeters,
    required this.delayThresholdMinutes,
    required this.lowBatteryPercent,
  });

  final int safetyCheckTimeoutSeconds;
  final int routeDeviationMeters;
  final int delayThresholdMinutes;
  final int lowBatteryPercent;
}

/// The onboarding confirmation and the backup choice (FR-50, FR-57).
final class AccountConsent {
  const AccountConsent({
    required this.onboardingConfirmedAt,
    required this.profileBackupEnabled,
  });

  final DateTime onboardingConfirmedAt;
  final bool profileBackupEnabled;
}

/// Everything the backend knows about the account (API-02). A new account has
/// no profile until SCR-06 Profile saves it, and no consent until onboarding.
final class AccountSnapshot {
  const AccountSnapshot({
    required this.profile,
    required this.preferences,
    required this.consent,
  });

  final AccountProfile? profile;
  final SafetyPreferences preferences;
  final AccountConsent? consent;
}
