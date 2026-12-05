import 'package:dio/dio.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/network/api_failure.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/network/id_token_source.dart';

/// Sends requests to the backend's REST API (SRS 5.3).
abstract interface class ApiClient {
  /// Sends [request] and returns the decoded JSON answer, or null when there
  /// is none (204). Throws an [ApiFailure] when it does not succeed.
  Future<Object?> send(ApiRequest request);
}

/// [ApiClient] over `dio` (DECISIONS A3.3).
final class DioApiClient implements ApiClient {
  DioApiClient(this._dio);

  /// A client for the API at [baseUrl] that adds the signed-in user's ID
  /// token to every request.
  factory DioApiClient.create({
    required Uri baseUrl,
    required IdTokenSource idTokenSource,
  }) => DioApiClient(
    createApiDio(baseUrl: baseUrl, idTokenSource: idTokenSource),
  );

  final Dio _dio;

  @override
  Future<Object?> send(ApiRequest request) async {
    try {
      final response = await _dio.request<Object?>(
        request.path,
        data: request.body,
        options: Options(method: request.method.wireName),
      );
      return response.data;
    } on DioException catch (exception, stackTrace) {
      Error.throwWithStackTrace(apiFailureOf(exception), stackTrace);
    }
  }
}

/// The `dio` set up for the backend: its address, the timeouts after which it
/// counts as unreachable, and the ID token on every request.
Dio createApiDio({
  required Uri baseUrl,
  required IdTokenSource idTokenSource,
}) => Dio(
  BaseOptions(
    baseUrl: baseUrl.toString(),
    connectTimeout: AppConstants.apiConnectTimeout,
    sendTimeout: AppConstants.apiTransferTimeout,
    receiveTimeout: AppConstants.apiTransferTimeout,
  ),
)..interceptors.add(IdTokenInterceptor(idTokenSource));

/// Adds `Authorization: Bearer <ID token>` when someone is signed in.
final class IdTokenInterceptor extends Interceptor {
  IdTokenInterceptor(this._idTokenSource);

  final IdTokenSource _idTokenSource;

  static const _authorizationHeader = 'Authorization';
  static const _bearerPrefix = 'Bearer ';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final token = await _idTokenSource.idToken();
      if (token != null) {
        options.headers[_authorizationHeader] = '$_bearerPrefix$token';
      }
      handler.next(options);
    } on Exception catch (error, stackTrace) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }
}

/// The [ApiFailure] for a failed `dio` request. An error answer in the SRS 5.3
/// form becomes an [ApiError]; anything else means the backend could not be
/// reached (FR-42).
ApiFailure apiFailureOf(DioException exception) {
  final response = exception.response;
  if (exception.type == DioExceptionType.badResponse && response != null) {
    if (response.data case {
      _errorKey: {
        _codeKey: final String code,
        _messageKey: final String message,
      },
    }) {
      final errorCode = ApiErrorCode.fromWireName(code);
      final statusCode = response.statusCode;
      if (errorCode != null && statusCode != null) {
        return ApiError(
          statusCode: statusCode,
          code: errorCode,
          message: message,
        );
      }
    }
  }
  return ApiUnreachable(exception);
}

// The SRS 5.3 error answer: { "error": { "code", "message" } }.
const _errorKey = 'error';
const _codeKey = 'code';
const _messageKey = 'message';
