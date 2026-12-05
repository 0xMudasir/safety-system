import 'package:safetysystem/core/platform/device_details.dart';
import 'package:safetysystem/features/account/domain/account.dart';

/// The user's own account on the backend (API-02, API-03). Each call throws an
/// `AccountFailure` when it does not succeed.
abstract interface class AccountBackend {
  /// API-02: the profile, preferences and consent.
  Future<AccountSnapshot> fetchAccount();

  /// API-03: creates or updates the profile, with this phone's details.
  Future<void> saveProfile(ProfileDetails details, DeviceDetails device);
}

/// The account kept on the phone (SRS 4.4 User and Consent).
abstract interface class LocalAccount {
  /// Whether the profile of the user with Firebase UID [userId] is here.
  Future<bool> hasProfile(String userId);

  /// Keeps [profile], with the preferences and consent of [account].
  Future<void> save(AccountProfile profile, AccountSnapshot account);
}
