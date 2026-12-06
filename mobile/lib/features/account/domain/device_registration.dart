/// Gives the backend the push ID of the phone the user is signed in on, so
/// emergency alerts for them reach this phone (SI-2, API-03).
abstract interface class DeviceRegistration {
  /// Sends [pushId] as [userId]'s current device. Returns false when the
  /// phone has no profile for them, which happens only before it is saved.
  /// Throws `QueueSaveFailure` when the request can't be kept (FR-44).
  Future<bool> send(String userId, String pushId);
}
