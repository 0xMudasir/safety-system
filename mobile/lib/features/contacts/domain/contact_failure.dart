/// Why adding a contact or answering an invite did not succeed (UC-13
/// exceptions). Each one has its own message, which says what to do next.
enum ContactFailure implements Exception {
  /// The picked entry has no phone number the app can use (E1).
  noPhoneNumber,

  /// The picked number is the user's own (E1).
  ownNumber,

  /// The number is already one of the user's contacts (E1).
  alreadyAdded,

  /// There is no connection to the backend.
  noConnection,

  /// The typed code doesn't look like an invite code (DECISIONS A5.10).
  invalidCode,

  /// No open invite has this code, for example because it was removed.
  unknownInvite,

  /// The code is from the user's own invite.
  ownInvite,

  /// Someone else has already accepted this invite.
  inviteUsed,

  /// Anything else; the details are in the app's log.
  unexpected,
}
