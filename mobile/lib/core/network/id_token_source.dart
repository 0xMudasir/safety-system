/// The signed-in user's Firebase ID token, which every protected request
/// carries (SEC-1).
abstract interface class IdTokenSource {
  /// A valid token, or null when no one is signed in.
  Future<String?> idToken();
}

/// No one can sign in yet, so requests go without a token.
// TODO(F6): read the Firebase ID token once sign-in exists.
final class SignedOutIdTokenSource implements IdTokenSource {
  const SignedOutIdTokenSource();

  @override
  Future<String?> idToken() async => null;
}
