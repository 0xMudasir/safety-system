import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/network/api_client.dart';
import 'package:safetysystem/core/network/api_failure.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/network/id_token_source.dart';

final _baseUrl = Uri.parse('http://backend.test/api/v1');
const _token = 'id-token-1';
const _journey = ApiRequest.put('/journeys/j-1', {'status': 'active'});

/// Answers requests in place of the network.
final class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this._answer);

  final Future<ResponseBody> Function(RequestOptions request) _answer;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return _answer(options);
  }

  @override
  void close({bool force = false}) {}
}

final class _Tokens implements IdTokenSource {
  const _Tokens(this._token);

  final String? _token;

  @override
  Future<String?> idToken() async => _token;
}

final class _BrokenTokens implements IdTokenSource {
  @override
  Future<String?> idToken() async => throw const FormatException('broken');
}

Future<ResponseBody> _json(int statusCode, Object? body) async =>
    ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

(DioApiClient, _FakeAdapter) _client(
  Future<ResponseBody> Function(RequestOptions request) answer, {
  IdTokenSource tokens = const _Tokens(_token),
}) {
  final adapter = _FakeAdapter(answer);
  final dio = createApiDio(baseUrl: _baseUrl, idTokenSource: tokens)
    ..httpClientAdapter = adapter;
  return (DioApiClient(dio), adapter);
}

Future<ApiFailure> _failureOf(DioApiClient client) async {
  try {
    await client.send(_journey);
  } on ApiFailure catch (failure) {
    return failure;
  }
  fail('The request should have failed.');
}

void main() {
  group('API client (SRS 5.3, FR-42)', () {
    test('SEC-1 sends the request to the API with the ID token, and returns the answer', () async {
      final (client, adapter) = _client(
        (request) => _json(200, {'id': 'j-1', 'status': 'active'}),
      );

      final answer = await client.send(_journey);

      final request = adapter.requests.single;
      expect(request.uri.toString(), 'http://backend.test/api/v1/journeys/j-1');
      expect(request.method, 'PUT');
      expect(request.data, {'status': 'active'});
      expect(request.headers['Authorization'], 'Bearer $_token');
      expect(answer, {'id': 'j-1', 'status': 'active'});
    });

    test('SEC-1 sends no token when no one is signed in', () async {
      final (client, adapter) = _client(
        (request) => _json(200, null),
        tokens: const SignedOutIdTokenSource(),
      );

      await client.send(_journey);

      expect(adapter.requests.single.headers, isNot(contains('Authorization')));
    });

    test(
      'FR-42 gives up on the backend after the timeouts of the constants file',
      () async {
        final (client, adapter) = _client((request) => _json(200, null));

        await client.send(_journey);

        final request = adapter.requests.single;
        expect(request.connectTimeout, AppConstants.apiConnectTimeout);
        expect(request.sendTimeout, AppConstants.apiTransferTimeout);
        expect(request.receiveTimeout, AppConstants.apiTransferTimeout);
      },
    );

    test('SRS 5.3 an answer without content (204) returns nothing', () async {
      final (client, _) = _client(
        (request) async => ResponseBody.fromString('', 204),
      );

      expect(
        await client.send(const ApiRequest.delete('/contacts/c-1')),
        isNull,
      );
    });

    test('SRS 5.3 turns each error code into a typed failure', () async {
      const statusCodes = {
        ApiErrorCode.validationFailed: 400,
        ApiErrorCode.unauthenticated: 401,
        ApiErrorCode.forbidden: 403,
        ApiErrorCode.notFound: 404,
        ApiErrorCode.conflict: 409,
        ApiErrorCode.internalError: 500,
      };
      for (final MapEntry(key: code, value: statusCode)
          in statusCodes.entries) {
        final (client, _) = _client(
          (request) => _json(statusCode, {
            'error': {'code': code.wireName, 'message': 'Refused.'},
          }),
        );

        final failure = await _failureOf(client);

        expect(failure, isA<ApiError>(), reason: code.wireName);
        failure as ApiError;
        expect(failure.code, code);
        expect(failure.statusCode, statusCode);
        expect(failure.message, 'Refused.');
      }
    });

    test(
      "FR-42 an answer that is not the backend's own counts as unreachable",
      () async {
        final answers = <Future<ResponseBody> Function(RequestOptions)>[
          (request) async => ResponseBody.fromString(
            '<html>502 Bad Gateway</html>',
            502,
            headers: {
              Headers.contentTypeHeader: ['text/html'],
            },
          ),
          (request) => _json(503, {'message': 'down'}),
          (request) => _json(400, {
            'error': {'code': 'NOT_A_CODE', 'message': 'x'},
          }),
        ];
        for (final answer in answers) {
          final (client, _) = _client(answer);

          expect(await _failureOf(client), isA<ApiUnreachable>());
        }
      },
    );

    test('FR-42 no connection or a timeout counts as unreachable', () async {
      final errors = <DioException Function(RequestOptions)>[
        (request) => DioException.connectionError(
          requestOptions: request,
          reason: 'Network is unreachable',
        ),
        (request) => DioException.connectionTimeout(
          timeout: AppConstants.apiConnectTimeout,
          requestOptions: request,
        ),
        (request) => DioException.receiveTimeout(
          timeout: AppConstants.apiTransferTimeout,
          requestOptions: request,
        ),
      ];
      for (final error in errors) {
        final (client, _) = _client((request) async => throw error(request));

        expect(await _failureOf(client), isA<ApiUnreachable>());
      }
    });

    test('FR-42 a token that cannot be read stops the request, which counts as unreachable', () async {
      final (client, adapter) = _client(
        (request) => _json(200, null),
        tokens: _BrokenTokens(),
      );

      expect(await _failureOf(client), isA<ApiUnreachable>());
      expect(adapter.requests, isEmpty);
    });
  });
}
