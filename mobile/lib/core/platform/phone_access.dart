/// The permissions and phone settings the app needs, in the order SCR-07
/// Before you start lists them (FR-50, BR-16).
enum RequiredAccess {
  /// Location "Allow all the time": while the app is in use and in the
  /// background.
  location,
  contacts,
  sms,
  notifications,
  microphone,

  /// Battery optimization, which must be off.
  batteryOptimization,

  /// "Pause app activity if unused", which must be off.
  pauseAppActivity;

  /// Whether this is a phone setting the user turns off, rather than a
  /// permission they allow.
  bool get isSetting =>
      this == RequiredAccess.batteryOptimization ||
      this == RequiredAccess.pauseAppActivity;
}

/// Where a [RequiredAccess] stands on this phone.
enum AccessStatus {
  /// The permission is allowed, or the setting is off.
  granted,

  /// Not yet; asking can still change it.
  denied,

  /// The phone no longer asks; only its settings can change it (UC-14 E2).
  permanentlyDenied,

  /// This phone has no such permission or setting, for example SMS on iOS or
  /// "Pause app activity if unused" before Android 11.
  notApplicable,
}

/// The phone's permission controls (SEC-5). The app only asks the phone and
/// never works around a refusal.
abstract interface class PhoneAccess {
  Future<AccessStatus> statusOf(RequiredAccess access);

  /// Asks the user, with the phone's own prompt or, where the phone has none,
  /// its settings screen, and returns the status afterwards.
  Future<AccessStatus> request(RequiredAccess access);

  /// Opens the phone's settings where the user can change [access].
  Future<void> openSettings(RequiredAccess access);
}
