import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/core/network/api_client.dart';
import 'package:safetysystem/core/network/api_failure.dart';
import 'package:safetysystem/core/network/api_paths.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/platform/device_details.dart';
import 'package:safetysystem/features/account/domain/account.dart';
import 'package:safetysystem/features/account/domain/account_failure.dart';
import 'package:safetysystem/features/account/domain/account_sources.dart';

/// [AccountBackend] over the REST API. Both calls are made while the user
/// waits on an account screen, so they go straight to the backend rather than
/// through the offline queue.
final class AccountApi implements AccountBackend {
  const AccountApi({required this._client, required this._logger});

  final ApiClient _client;
  final AppLogger _logger;

  @override
  Future<AccountSnapshot> fetchAccount() => _attempt(() async {
    final answer = await _client.send(const ApiRequest.get(ApiPath.me));
    return accountSnapshotOf(answer);
  });

  /// The phone registers for pushes once the user is signed in, and then
  /// sends its push ID with the profile (D-030), so here it has none yet.
  // TODO(P2): a profile edited on SCR-26 keeps the phone's push ID.
  @override
  Future<void> saveProfile(ProfileDetails details, DeviceDetails device) =>
      _attempt(
        () => _client.send(profileRequest(details, device, pushId: null)),
      );

  Future<T> _attempt<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on ApiUnreachable catch (_, stackTrace) {
      Error.throwWithStackTrace(AccountFailure.noConnection, stackTrace);
    } on ApiError catch (error, stackTrace) {
      // TODO(P2): a 401 "This account no longer exists" (D-021) signs out and clears the local data (CLAUDE.md §4.11).
      if (error.code == ApiErrorCode.forbidden) {
        Error.throwWithStackTrace(AccountFailure.accountSuspended, stackTrace);
      }
      _logger.error('Account request refused', error, stackTrace);
      Error.throwWithStackTrace(AccountFailure.unexpected, stackTrace);
    } on FormatException catch (error, stackTrace) {
      _logger.error('Account answer not understood', error, stackTrace);
      Error.throwWithStackTrace(AccountFailure.unexpected, stackTrace);
    }
  }
}

/// API-03 `PUT /me`: the profile, and this phone as the user's current
/// device, reached through [pushId] (SI-2, D-030).
ApiRequest profileRequest(
  ProfileDetails details,
  DeviceDetails device, {
  required String? pushId,
}) => ApiRequest.put(ApiPath.me, {
  _Field.name: details.name,
  _Field.phoneNumber: details.phoneNumber,
  _Field.language: details.language.code,
  _Field.fcmToken: pushId,
  _Field.platform: device.platform.name,
  _Field.appVersion: device.appVersion,
});

/// Reads the API-02 answer. Throws a [FormatException] for anything else.
AccountSnapshot accountSnapshotOf(Object? json) {
  if (json case {
    _Field.profile: final Object? profile,
    _Field.preferences: {
      _Field.safetyCheckTimeoutSeconds: final int safetyCheckTimeoutSeconds,
      _Field.routeDeviationMeters: final int routeDeviationMeters,
      _Field.delayThresholdMinutes: final int delayThresholdMinutes,
      _Field.lowBatteryPercent: final int lowBatteryPercent,
    },
    _Field.consent: final Object? consent,
  }) {
    return AccountSnapshot(
      profile: profile == null ? null : _profileOf(profile),
      preferences: SafetyPreferences(
        safetyCheckTimeoutSeconds: safetyCheckTimeoutSeconds,
        routeDeviationMeters: routeDeviationMeters,
        delayThresholdMinutes: delayThresholdMinutes,
        lowBatteryPercent: lowBatteryPercent,
      ),
      consent: consent == null ? null : _consentOf(consent),
    );
  }
  throw const FormatException('Not an API-02 account.');
}

AccountProfile _profileOf(Object json) {
  if (json case {
    _Field.id: final String id,
    _Field.name: final String name,
    _Field.email: final String email,
    _Field.phoneNumber: final String phoneNumber,
    _Field.language: final String language,
    _Field.platform: final String platform,
    _Field.appVersion: final String appVersion,
    _Field.registeredAt: final String registeredAt,
  }) {
    return AccountProfile(
      id: id,
      name: name,
      email: email,
      phoneNumber: phoneNumber,
      language: _languageOf(language),
      platform: _platformOf(platform),
      appVersion: appVersion,
      registeredAt: DateTime.parse(registeredAt),
    );
  }
  throw const FormatException('Not an API-02 profile.');
}

AccountConsent _consentOf(Object json) {
  if (json case {
    _Field.onboardingConfirmedAt: final String onboardingConfirmedAt,
    _Field.profileBackupEnabled: final bool profileBackupEnabled,
  }) {
    return AccountConsent(
      onboardingConfirmedAt: DateTime.parse(onboardingConfirmedAt),
      profileBackupEnabled: profileBackupEnabled,
    );
  }
  throw const FormatException('Not an API-02 consent.');
}

AppLanguage _languageOf(String code) => AppLanguage.values.firstWhere(
  (language) => language.code == code,
  orElse: () => throw FormatException('Not a language code: $code'),
);

DevicePlatform _platformOf(String name) => DevicePlatform.values.firstWhere(
  (platform) => platform.name == name,
  orElse: () => throw FormatException('Not a platform: $name'),
);

/// The JSON fields of API-02 and API-03.
abstract final class _Field {
  static const profile = 'profile';
  static const preferences = 'preferences';
  static const consent = 'consent';
  static const id = 'id';
  static const name = 'name';
  static const email = 'email';
  static const phoneNumber = 'phoneNumber';
  static const language = 'language';
  static const fcmToken = 'fcmToken';
  static const platform = 'platform';
  static const appVersion = 'appVersion';
  static const registeredAt = 'registeredAt';
  static const safetyCheckTimeoutSeconds = 'safetyCheckTimeoutSeconds';
  static const routeDeviationMeters = 'routeDeviationMeters';
  static const delayThresholdMinutes = 'delayThresholdMinutes';
  static const lowBatteryPercent = 'lowBatteryPercent';
  static const onboardingConfirmedAt = 'onboardingConfirmedAt';
  static const profileBackupEnabled = 'profileBackupEnabled';
}
