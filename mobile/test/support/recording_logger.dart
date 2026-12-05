import 'package:safetysystem/core/logging/app_logger.dart';

enum LogLevel { info, warn, error }

/// Keeps what was logged, for tests to check.
final class RecordingLogger implements AppLogger {
  final entries = <(LogLevel, String)>[];

  @override
  void info(String message) => entries.add((LogLevel.info, message));

  @override
  void warn(String message) => entries.add((LogLevel.warn, message));

  @override
  void error(String message, Object error, StackTrace stackTrace) =>
      entries.add((LogLevel.error, message));
}
