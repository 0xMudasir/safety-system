import 'package:safetysystem/core/network/api_client.dart';
import 'package:safetysystem/core/network/api_failure.dart';
import 'package:safetysystem/core/network/api_request.dart';

/// Stands in for the backend: a PUT stores the record under its path, so a
/// resend overwrites it instead of adding another (BR-13), and a DELETE
/// removes it. Tests can take it offline or make it refuse a path.
final class FakeBackend implements ApiClient {
  /// The records the backend holds, by path.
  final records = <String, Map<String, Object?>?>{};

  /// Every request that reached the backend, in order.
  final received = <ApiRequest>[];

  /// While true, every request fails as if there were no connection.
  bool unreachable = false;

  /// What the backend answers a GET or POST to each path; null for the others.
  final answers = <String, Object?>{};

  /// The failure each path gets, every time it is sent.
  final failures = <String, ApiFailure>{};

  /// Runs while a request is being sent, before the backend answers.
  Future<void> Function(ApiRequest request)? whileSending;

  @override
  Future<Object?> send(ApiRequest request) async {
    await whileSending?.call(request);
    if (unreachable) {
      throw const ApiUnreachable('offline');
    }
    final failure = failures[request.path];
    if (failure != null) {
      throw failure;
    }
    received.add(request);
    switch (request.method) {
      case HttpMethod.put:
        records[request.path] = request.body;
        return request.body;
      case HttpMethod.delete:
        records.remove(request.path);
        return null;
      case HttpMethod.get || HttpMethod.post:
        return answers[request.path];
    }
  }

  /// The paths of the requests the backend received, in order.
  List<String> get receivedPaths =>
      received.map((request) => request.path).toList();
}

ApiError apiError(int statusCode, ApiErrorCode code) =>
    ApiError(statusCode: statusCode, code: code, message: code.wireName);
