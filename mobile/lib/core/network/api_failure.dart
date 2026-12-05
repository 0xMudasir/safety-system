/// The error codes of the backend's answers (SRS 5.3).
enum ApiErrorCode {
  validationFailed('VALIDATION_FAILED'),
  unauthenticated('UNAUTHENTICATED'),
  forbidden('FORBIDDEN'),
  notFound('NOT_FOUND'),
  conflict('CONFLICT'),
  internalError('INTERNAL_ERROR');

  const ApiErrorCode(this.wireName);

  /// The code as the backend writes it.
  final String wireName;

  /// The code named [wireName], or null for one the app doesn't know.
  static ApiErrorCode? fromWireName(String wireName) {
    for (final code in values) {
      if (code.wireName == wireName) {
        return code;
      }
    }
    return null;
  }
}

/// Why a request to the backend did not succeed.
sealed class ApiFailure implements Exception {
  const ApiFailure();
}

/// The backend could not be reached: no connection, a timeout, or an answer
/// that is not the backend's own, for example a proxy's error page. The
/// backend then counts as unavailable (FR-42).
final class ApiUnreachable extends ApiFailure {
  const ApiUnreachable(this.cause);

  final Object cause;

  @override
  String toString() => 'ApiUnreachable: $cause';
}

/// The backend answered with an error (SRS 5.3:
/// `{ "error": { "code", "message" } }`).
final class ApiError extends ApiFailure {
  const ApiError({
    required this.statusCode,
    required this.code,
    required this.message,
  });

  final int statusCode;
  final ApiErrorCode code;
  final String message;

  @override
  String toString() => 'ApiError: $statusCode ${code.wireName}';
}
