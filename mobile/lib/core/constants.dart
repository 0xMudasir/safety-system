/// The app's fixed technical values, each with the requirement it comes from
/// (CLAUDE.md §5). Thresholds the user can change live in their preferences.
abstract final class AppConstants {
  /// Journey location points are deleted this long after the journey ends
  /// (SRS 4.4 Storage and Retention).
  static const journeyTrailRetention = Duration(days: 30);

  /// The local database file, in the app's private support folder (CON-2).
  static const databaseFileName = 'pingo.db';

  /// The secure-storage entry that holds the database key (SED-6).
  static const databaseKeyStorageName = 'database_key';

  /// The database key's length: a 256-bit SQLCipher raw key (SED-6).
  static const databaseKeyBytes = 32;

  /// A queued operation that failed waits this long before its first retry,
  /// twice as long after each further failure, and never longer than
  /// [maxRetryWait] (DECISIONS A5.8, FR-45). There is no limit on attempts.
  static const firstRetryWait = Duration(seconds: 5);
  static const maxRetryWait = Duration(minutes: 5);

  /// How long a request may take to connect, and then to send or receive,
  /// before the backend counts as unreachable (FR-42).
  static const apiConnectTimeout = Duration(seconds: 10);
  static const apiTransferTimeout = Duration(seconds: 15);
}
