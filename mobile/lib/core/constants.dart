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

  /// The shortest password a new account may have: Firebase Authentication's
  /// own minimum (FR-53).
  static const minimumPasswordLength = 6;

  /// The longest name the backend stores (DECISIONS D-013).
  static const maximumNameLength = 100;

  /// A phone number in E.164 form, such as +923001234567 (CLAUDE.md §4.13);
  /// the backend checks the same pattern.
  static const e164PhoneNumberPattern = r'^\+[1-9][0-9]{1,14}$';

  /// A rough check that a value is an email address before Firebase
  /// Authentication checks it fully (FR-53).
  static const emailAddressPattern = r'^[^@\s]+@[^@\s]+\.[^@\s]+$';

  /// An invite code: 8 letters and digits without look-alikes such as 0/O
  /// and 1/I (DECISIONS A5.10); the backend checks the same pattern.
  static const inviteCodeLength = 8;
  static const inviteCodeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static const inviteCodePattern =
      '^[$inviteCodeAlphabet]{$inviteCodeLength}\$';

  /// A new trusted contact gets the user's alerts but doesn't join SOS voice
  /// until the user allows it (team, D-031).
  static const newContactSosSharing = true;
  static const newContactVoiceAuthorized = false;

  /// SCR-09 Home greets the user by the phone's time of day, as the Figma
  /// does: morning from 05:00, afternoon from 12:00, evening from 17:00.
  static const morningStartHour = 5;
  static const afternoonStartHour = 12;
  static const eveningStartHour = 17;

  /// The SOS button starts an emergency once it has been held this long, so
  /// a brush against it does nothing (FR-1, CLAUDE.md §4.3).
  static const sosHoldDuration = Duration(seconds: 2);

  /// While an emergency goes on, the user's location is recorded and shared
  /// this often, after the reading at its start (FR-24, DECISIONS A5.7).
  static const emergencyLocationInterval = Duration(seconds: 15);

  /// How long the phone may take to find the user's location for one
  /// reading of an emergency, shorter than [emergencyLocationInterval]; after
  /// that the last known location is shared, or the location is recorded as
  /// unavailable, and the emergency goes on (FR-24, FR-36).
  static const emergencyLocationTimeLimit = Duration(seconds: 10);

  /// How long the user has to answer a safety check when the phone can't
  /// read their own preference, which always comes first (BR-2): the default
  /// of DECISIONS A5.1. The check still escalates when it runs out (FR-6).
  static const safetyCheckFallbackTime = Duration(seconds: 60);

  /// SCR-12's countdown shows the time left to the second (FR-5).
  static const safetyCheckTick = Duration(seconds: 1);

  /// Power-button SOS starts an emergency when the power button is pressed
  /// this many times within this long (FR-2, DECISIONS A5.9). Android's own
  /// emergency SOS needs 5 presses, so the two don't meet.
  static const powerButtonSosPresses = 3;
  static const powerButtonSosWindow = Duration(seconds: 3);

  /// The discreet SOS starts an emergency when the greeting on Home is tapped
  /// this many times within this long (FR-3, D-038): a quick triple tap.
  static const discreetSosTaps = 3;
  static const discreetSosWindow = Duration(milliseconds: 1500);

  /// SCR-20 asks the backend for the latest location this often while it is
  /// open: as often as the phone in the emergency shares it (FR-24, DECISIONS
  /// A5.7).
  static const receivedEmergencyRefresh = emergencyLocationInterval;

  /// The start of the Google Maps link in an alert SMS: the location follows
  /// as "latitude,longitude", encoded. Google Maps URLs need no API key (SRS
  /// CI-5).
  static const mapLinkPrefix =
      'https://www.google.com/maps/search/?api=1&query=';

  /// Mapbox's web APIs: the destination search (DECISIONS B-3) and the driving
  /// route (SRS 5.2).
  static const mapboxApiBaseUrl = 'https://api.mapbox.com';

  /// The destination search starts once this many letters are typed, and
  /// shows at most [destinationSearchResults] places (FR-13, DECISIONS B-3).
  static const destinationSearchMinLength = 3;
  static const destinationSearchResults = 5;

  /// The search runs once the user stops typing for this long, so it doesn't
  /// search for every letter (DECISIONS B-3).
  static const destinationSearchPause = Duration(milliseconds: 400);

  /// How close a map shows one marker, and the closest it frames several:
  /// streets and their names (SRS 5.2).
  static const mapZoom = 15.0;

  /// The width of Mapbox's whole world at zoom 0, in logical pixels: each
  /// zoom level doubles it (SRS 5.2).
  static const mapTileSize = 512.0;

  /// How long SCR-10 waits for the phone's location to show it on the map,
  /// after showing the last known one (FR-13).
  static const mapLocationTimeLimit = Duration(seconds: 10);

  /// While a journey goes on, the user's location is read and kept on the
  /// phone this often, after the reading at its start (FR-15, DECISIONS
  /// A5.6; PER-2 asks for at most 30 s).
  static const journeyLocationInterval = Duration(seconds: 15);

  /// How long the phone may take to find the user's location for one
  /// reading of a journey, shorter than [journeyLocationInterval]; without
  /// one in time, nothing is kept and the next reading tries again (FR-15).
  static const journeyLocationTimeLimit = Duration(seconds: 10);

  /// A route deviation is identified only after this many readings in a row
  /// beyond the user's deviation threshold, so a single reading never counts
  /// (FR-16, BR-3, DECISIONS A5.5).
  static const deviationConfirmationReadings = 3;
}
