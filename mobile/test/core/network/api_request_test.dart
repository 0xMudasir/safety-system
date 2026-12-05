import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/network/api_request.dart';

void main() {
  group('Queued API request (FR-44)', () {
    test('FR-44 a request reads back the same from its JSON, with or without a body', () {
      const put = ApiRequest.put('/journeys/j-1', {'status': 'active'});
      const delete = ApiRequest.delete('/incidents/i-1/shares/c-1');

      for (final request in [put, delete]) {
        final copy = ApiRequest.fromJson(request.toJson());

        expect(copy.method, request.method);
        expect(copy.path, request.path);
        expect(copy.body, request.body);
      }
    });

    test('FR-44 refuses JSON that is not a request', () {
      for (final json in [
        null,
        'PUT /journeys',
        {'method': 'put'},
        {'method': 'PATCH', 'path': '/journeys/j-1', 'body': null},
        {'method': 'put', 'path': 7, 'body': null},
      ]) {
        expect(
          () => ApiRequest.fromJson(json),
          throwsA(anyOf(isFormatException, isArgumentError)),
          reason: '$json',
        );
      }
    });

    test('SRS 5.3 sends each method by its HTTP name', () {
      expect(HttpMethod.values.map((method) => method.wireName), [
        'GET',
        'PUT',
        'POST',
        'DELETE',
      ]);
    });
  });
}
