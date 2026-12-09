import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Answers a Dio client's requests in place of the network, and keeps them.
final class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this._answer);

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

/// An answer of [status] with [body] as JSON.
Future<ResponseBody> jsonAnswer(Object body, {int status = 200}) async =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

/// No answer at all: the phone has no connection.
Future<ResponseBody> noConnection(RequestOptions request) => Future.error(
  DioException.connectionError(requestOptions: request, reason: 'offline'),
);
