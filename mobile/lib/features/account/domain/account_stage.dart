/// How far the user has got in signing in (UC-01). Each stage has its own
/// screens, and the user can't reach the rest of the app before the last one.
enum AccountStage {
  /// No one is signed in: SCR-01 Welcome, SCR-02 Sign up, SCR-04 Sign in and
  /// SCR-05 Reset password.
  signedOut,

  /// Signed in, but the email isn't verified yet: SCR-03 (UC-01 E2).
  emailNotVerified,

  /// Verified, but the backend has no profile yet: SCR-06 Profile.
  profileMissing,

  /// Signed in, with the profile on the phone. The user stays here, offline
  /// too, until they sign out (FR-53).
  signedIn,
}
