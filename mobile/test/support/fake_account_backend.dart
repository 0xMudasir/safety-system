import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/platform/device_details.dart';
import 'package:safetysystem/features/account/domain/account.dart';
import 'package:safetysystem/features/account/domain/account_failure.dart';
import 'package:safetysystem/features/account/domain/account_sources.dart';
import 'package:safetysystem/features/account/domain/auth_service.dart';

/// The system defaults the backend returns for a new account (DECISIONS A5).
const testPreferences = SafetyPreferences(
  safetyCheckTimeoutSeconds: 60,
  routeDeviationMeters: 100,
  delayThresholdMinutes: 10,
  lowBatteryPercent: 15,
);

/// This phone, as the tests see it.
const testDevice = DeviceDetails(
  platform: DevicePlatform.android,
  appVersion: '0.1.0+1',
);

/// Stands in for the backend's API-02 and API-03, for the signed-in user of
/// [auth]: the profile is stored by user, as the backend does.
final class FakeAccountBackend implements AccountBackend {
  FakeAccountBackend(this._auth);

  final AuthService _auth;
  final _profiles = <String, AccountProfile>{};

  /// Every profile saved with API-03, with the phone's details.
  final saved = <({ProfileDetails details, DeviceDetails device})>[];

  /// While set, every request fails with it.
  AccountFailure? failure;

  /// Gives the account of [user] a profile, as if it was saved before.
  void addProfile(AuthUser user, {String name = 'Ayesha Khan'}) =>
      _profiles[user.id] = AccountProfile(
        id: user.id,
        name: name,
        email: user.email,
        phoneNumber: '+923001234567',
        language: AppLanguage.english,
        platform: DevicePlatform.android,
        appVersion: '0.1.0+1',
        registeredAt: DateTime.utc(2026, 12, 1),
      );

  @override
  Future<AccountSnapshot> fetchAccount() async {
    _failIfAsked();
    return AccountSnapshot(
      profile: _profiles[_signedInUser().id],
      preferences: testPreferences,
      consent: null,
    );
  }

  @override
  Future<void> saveProfile(ProfileDetails details, DeviceDetails device) async {
    _failIfAsked();
    saved.add((details: details, device: device));
    final user = _signedInUser();
    _profiles[user.id] = AccountProfile(
      id: user.id,
      name: details.name,
      email: user.email,
      phoneNumber: details.phoneNumber,
      language: details.language,
      platform: device.platform,
      appVersion: device.appVersion,
      registeredAt: DateTime.utc(2026, 12, 5),
    );
  }

  AuthUser _signedInUser() {
    final user = _auth.currentUser;
    if (user == null || !user.emailVerified) {
      // The backend refuses a missing or unverified token (D-012).
      throw AccountFailure.unexpected;
    }
    return user;
  }

  void _failIfAsked() {
    final failure = this.failure;
    if (failure != null) {
      throw failure;
    }
  }
}
