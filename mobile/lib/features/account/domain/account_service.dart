import 'package:safetysystem/core/platform/device_details.dart';
import 'package:safetysystem/features/account/domain/account.dart';
import 'package:safetysystem/features/account/domain/account_failure.dart';
import 'package:safetysystem/features/account/domain/account_sources.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';
import 'package:safetysystem/features/account/domain/auth_service.dart';

/// Signing up, signing in and saving the profile (FR-53, UC-01). Each step
/// returns the stage the user has reached, and throws an [AccountFailure] when
/// it does not succeed.
final class AccountService {
  const AccountService({
    required this._auth,
    required this._backend,
    required this._localAccount,
    required this._device,
  });

  final AuthService _auth;
  final AccountBackend _backend;
  final LocalAccount _localAccount;
  final DeviceDetails _device;

  /// The signed-in account's email, shown on SCR-03 and SCR-06.
  String get email => _auth.currentUser?.email ?? '';

  /// Fires when Firebase signs the user out.
  Stream<void> get signedOut => _auth.signedOut;

  /// The stage at start-up, from the sign-in Firebase keeps on the phone and
  /// the profile saved here. It needs no network, so a signed-in user stays
  /// signed in offline (FR-53).
  Future<AccountStage> currentStage() async {
    final user = _auth.currentUser;
    if (user == null) {
      return AccountStage.signedOut;
    }
    if (!user.emailVerified) {
      return AccountStage.emailNotVerified;
    }
    return await _localAccount.hasProfile(user.id)
        ? AccountStage.signedIn
        : AccountStage.profileMissing;
  }

  /// UC-01 1a: creates the account and sends the verification link.
  Future<AccountStage> createAccount({
    required String email,
    required String password,
  }) async {
    await _auth.createAccount(email: email, password: password);
    return AccountStage.emailNotVerified;
  }

  /// UC-01 steps 2–5. An unverified account is asked to verify first (E2).
  /// Signing in ends with reading the account from the backend; if that
  /// fails, the user is signed out again, so they never reach the app
  /// half signed in (E3).
  Future<AccountStage> signIn({
    required String email,
    required String password,
  }) async {
    final user = await _auth.signIn(email: email, password: password);
    if (!user.emailVerified) {
      return AccountStage.emailNotVerified;
    }
    try {
      return await _loadAccount();
    } on AccountFailure {
      await _auth.signOut();
      rethrow;
    }
  }

  /// "I've verified my email" on SCR-03.
  Future<AccountStage> confirmEmailVerified() async {
    final user = await _auth.reloadUser();
    if (!user.emailVerified) {
      throw AccountFailure.emailNotVerified;
    }
    return _loadAccount();
  }

  /// "Resend link" on SCR-03.
  Future<void> resendVerificationLink() => _auth.sendVerificationLink();

  /// UC-01 2a: sends the email for setting a new password.
  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordReset(email);

  /// "Save and continue" on SCR-06: stores the profile and this phone's
  /// details on the backend (API-03), then keeps the account on the phone.
  Future<AccountStage> saveProfile(ProfileDetails details) async {
    await _backend.saveProfile(details, _device);
    return _loadAccount();
  }

  Future<AccountStage> signOut() async {
    await _auth.signOut();
    return AccountStage.signedOut;
  }

  /// Reads the account from the backend (API-02) and keeps it on the phone.
  /// A new account has no profile yet, so the user goes on to enter it.
  Future<AccountStage> _loadAccount() async {
    final account = await _backend.fetchAccount();
    final profile = account.profile;
    if (profile == null) {
      return AccountStage.profileMissing;
    }
    await _localAccount.save(profile, account);
    return AccountStage.signedIn;
  }
}
