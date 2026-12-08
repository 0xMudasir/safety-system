import 'package:safetysystem/core/logging/app_logger.dart';

/// Runs [step], and logs [failure] if it throws, so a step that can fail on
/// its own, such as saving or queueing, never stops an emergency or a safety
/// check (BR-14).
Future<void> runIsolated(
  AppLogger logger,
  Future<void> Function() step,
  String failure,
) async {
  try {
    await step();
  } on Exception catch (error, stackTrace) {
    logger.error(failure, error, stackTrace);
  }
}
