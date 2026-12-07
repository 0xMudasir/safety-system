/// The HTTP methods the backend's REST API uses (SRS 5.3).
enum HttpMethod {
  get('GET'),
  put('PUT'),
  post('POST'),
  delete('DELETE');

  const HttpMethod(this.wireName);

  /// The method as sent over HTTP.
  final String wireName;
}

/// One request to the backend, relative to `/api/v1`. A queued operation keeps
/// its request as JSON, so it can be sent again after a restart (FR-44).
final class ApiRequest {
  const ApiRequest({required this.method, required this.path, this.body});

  const ApiRequest.get(String path) : this(method: HttpMethod.get, path: path);

  const ApiRequest.put(String path, Map<String, Object?> body)
    : this(method: HttpMethod.put, path: path, body: body);

  const ApiRequest.post(String path, Map<String, Object?> body)
    : this(method: HttpMethod.post, path: path, body: body);

  const ApiRequest.delete(String path)
    : this(method: HttpMethod.delete, path: path);

  /// Reads a request written by [toJson]. Throws a [FormatException] for
  /// anything else.
  factory ApiRequest.fromJson(Object? json) {
    if (json case {
      _methodKey: final String method,
      _pathKey: final String path,
      _bodyKey: final Map<String, Object?>? body,
    }) {
      return ApiRequest(
        method: HttpMethod.values.byName(method),
        path: path,
        body: body,
      );
    }
    throw FormatException('Not a queued API request: $json');
  }

  final HttpMethod method;

  /// Starts with `/`, for example `/journeys/<id>`.
  final String path;

  /// The JSON body, or null when the request has none.
  final Map<String, Object?>? body;

  Map<String, Object?> toJson() => {
    _methodKey: method.name,
    _pathKey: path,
    _bodyKey: body,
  };
}

const _methodKey = 'method';
const _pathKey = 'path';
const _bodyKey = 'body';
