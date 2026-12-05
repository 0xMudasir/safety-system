import 'package:safetysystem/core/constants.dart';

/// How long an operation waits after its [failedAttempts]-th failure in a row:
/// 5 s, then twice as long each time, at most 5 min (DECISIONS A5.8, FR-45).
Duration retryWait(int failedAttempts) {
  var wait = AppConstants.firstRetryWait;
  for (
    var attempt = 1;
    attempt < failedAttempts && wait < AppConstants.maxRetryWait;
    attempt++
  ) {
    wait *= 2;
  }
  return wait < AppConstants.maxRetryWait ? wait : AppConstants.maxRetryWait;
}
