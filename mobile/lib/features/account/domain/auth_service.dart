import 'package:safetysystem/core/network/id_token_source.dart';

/// The person signed in to Firebase Authentication (FR-53).
final class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.emailVerified,
  });

  /// The Firebase UID, which is also the user's ID on the backend.
  final String id;
  final String email;
  final bool emailVerified;
}

/// Email and password accounts in Firebase Authentication (FR-53, DEP-1).
/// Firebase keeps the sign-in on the phone, so the user stays signed in
/// offline. Every method throws an `AccountFailure` when it does not succeed.
abstract interface class AuthService implements IdTokenSource {
  /// The signed-in user as last known on the phone, or null; needs no network.
  AuthUser? get currentUser;

  /// Fires when Firebase signs the user out, for example after their account
  /// was deleted.
  Stream<void> get signedOut;

  /// Creates the account, signs in to it and sends the verification link.
  Future<AuthUser> createAccount({
    required String email,
    required String password,
  });

  Future<AuthUser> signIn({required String email, required String password});

  /// Sends the verification link again.
  Future<void> sendVerificationLink();

  /// Asks Firebase whether the email has been verified since. Once it has, the
  /// ID token is renewed so the backend sees it too.
  Future<AuthUser> reloadUser();

  /// Sends the email for setting a new password. It says nothing about
  /// whether an account uses the address.
  Future<void> sendPasswordReset(String email);

  Future<void> signOut();
}
