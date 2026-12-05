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
}
