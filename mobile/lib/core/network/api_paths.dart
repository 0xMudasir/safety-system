/// The backend's endpoints the app calls, relative to `/api/v1` (SRS 5.3).
abstract final class ApiPath {
  /// API-02 (GET) and API-03 (PUT): the user's own account.
  static const me = '/me';
}
