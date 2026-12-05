/// Why signing up, signing in or saving the profile did not succeed (UC-01
/// exceptions). Each one has its own message, which says what to do next.
enum AccountFailure implements Exception {
  /// The email or the password is wrong; the message never says which (E1,
  /// FR-53).
  wrongCredentials,

  /// An account with this email already exists.
  emailInUse,

  /// Firebase Authentication does not accept the email address.
  invalidEmail,

  /// Firebase Authentication does not accept the password.
  weakPassword,

  /// The user said the email was verified, but it isn't yet (E2).
  emailNotVerified,

  /// There is no connection to Firebase Authentication or the backend (E3).
  noConnection,

  /// Firebase Authentication refuses more attempts for a while.
  tooManyAttempts,

  /// An administrator suspended the account (API-28).
  accountSuspended,

  /// Anything else; the details are in the app's log.
  unexpected,
}
