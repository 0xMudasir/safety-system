import 'dart:developer' as developer;

/// The app's log, at the three levels allowed (CLAUDE.md §4.12). A message
/// never holds a location, incident text, password, token or passphrase
/// (SEC-8).
abstract interface class AppLogger {
  void info(String message);

  void warn(String message);

  void error(String message, Object error, StackTrace stackTrace);
}

/// Writes to the platform log through `dart:developer`.
final class DeveloperAppLogger implements AppLogger {
  const DeveloperAppLogger();

  static const _name = 'pingo';

  // The level numbers of `package:logging`, which `dart:developer` uses.
  static const _infoLevel = 800;
  static const _warnLevel = 900;
  static const _errorLevel = 1000;

  @override
  void info(String message) =>
      developer.log(message, name: _name, level: _infoLevel);

  @override
  void warn(String message) =>
      developer.log(message, name: _name, level: _warnLevel);

  @override
  void error(String message, Object error, StackTrace stackTrace) =>
      developer.log(
        message,
        name: _name,
        level: _errorLevel,
        error: error,
        stackTrace: stackTrace,
      );
}
