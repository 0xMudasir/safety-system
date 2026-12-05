/// The signed-in user's Firebase ID token, which every protected request
/// carries (SEC-1).
abstract interface class IdTokenSource {
  /// A valid token, or null when no one is signed in.
  Future<String?> idToken();
}
