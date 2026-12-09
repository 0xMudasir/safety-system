import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/features/journey/data/mapbox_place_search.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/domain/place_search.dart';

const _token = 'pk.test-public-token';

final _near = LocationFix(
  latitude: 33.6844,
  longitude: 73.0479,
  accuracyMeters: 20,
  recordedAt: DateTime.utc(2026, 12, 9, 10),
);

Map<String, Object?> _place({
  String? name = 'Air University',
  String? address = 'Islamabad Capital Territory, Pakistan',
  Object? coordinates = const {'latitude': 33.7138, 'longitude': 73},
}) => {
  'type': 'Feature',
  'properties': {
    'name': ?name,
    'place_formatted': ?address,
    'coordinates': ?coordinates,
  },
};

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

Future<ResponseBody> _json(Object body, {int status = 200}) async =>
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

void main() {
  late _FakeAdapter adapter;
  late MapboxPlaceSearch search;

  void answerWith(Future<ResponseBody> Function(RequestOptions) answer) {
    adapter = _FakeAdapter(answer);
    search = MapboxPlaceSearch(
      Dio(BaseOptions(baseUrl: AppConstants.mapboxApiBaseUrl))
        ..httpClientAdapter = adapter,
      accessToken: _token,
    );
  }

  group('Mapbox place search (FR-13, DECISIONS B-3)', () {
    test('FR-13 asks Mapbox Search Box for 5 places in the app language, '
        'near the given location, with the public token', () async {
      answerWith((_) => _json({'features': <Object>[]}));

      await search.find(
        'Air University',
        language: AppLanguage.urdu,
        near: _near,
      );

      final request = adapter.requests.single;
      expect(
        request.uri.toString(),
        startsWith('https://api.mapbox.com/search/searchbox/v1/forward?'),
      );
      expect(request.queryParameters, {
        'q': 'Air University',
        'limit': 5,
        'language': 'ur',
        'proximity': '73.0479,33.6844',
        'access_token': _token,
      });
    });

    test('FR-13 sends Mapbox only its public token, never the user\'s ID '
        'token', () async {
      answerWith((_) => _json({'features': <Object>[]}));

      await search.find('Air', language: AppLanguage.english);

      expect(
        adapter.requests.single.headers.keys.map((key) => key.toLowerCase()),
        isNot(contains('authorization')),
      );
    });

    test('searches anywhere without a location', () async {
      answerWith((_) => _json({'features': <Object>[]}));

      await search.find('Air', language: AppLanguage.english);

      expect(
        adapter.requests.single.queryParameters,
        isNot(contains('proximity')),
      );
    });

    test('reads each place\'s name, address and coordinates, and leaves out '
        'a place without a name or coordinates', () async {
      answerWith(
        (_) => _json({
          'features': [
            _place(),
            _place(name: 'F-9 Park', address: null),
            _place(name: null),
            _place(coordinates: null),
            _place(coordinates: const {'latitude': 33.7}),
            'not a place',
          ],
        }),
      );

      expect(await search.find('Air', language: AppLanguage.english), const [
        Destination(
          name: 'Air University',
          address: 'Islamabad Capital Territory, Pakistan',
          latitude: 33.7138,
          longitude: 73,
        ),
        Destination(
          name: 'F-9 Park',
          address: '',
          latitude: 33.7138,
          longitude: 73,
        ),
      ]);
    });

    for (final status in [401, 403, 429, 500]) {
      test(
        'an error answer ($status) means the search is unavailable',
        () async {
          answerWith((_) => _json({'message': 'No'}, status: status));

          await expectLater(
            search.find('Air', language: AppLanguage.english),
            throwsA(
              isA<PlaceSearchUnavailable>().having(
                (failure) => failure.statusCode,
                'statusCode',
                status,
              ),
            ),
          );
        },
      );
    }

    test('an answer without places can\'t be read: the search is '
        'unavailable', () async {
      answerWith((_) => _json({'message': 'Not a search'}));

      await expectLater(
        search.find('Air', language: AppLanguage.english),
        throwsA(
          isA<PlaceSearchUnavailable>().having(
            (failure) => failure.statusCode,
            'statusCode',
            isNull,
          ),
        ),
      );
    });

    test('FR-13 no connection means Mapbox can\'t be reached', () async {
      answerWith(
        (request) => Future.error(
          DioException.connectionError(
            requestOptions: request,
            reason: 'offline',
          ),
        ),
      );

      await expectLater(
        search.find('Air', language: AppLanguage.english),
        throwsA(isA<PlaceSearchUnreachable>()),
      );
    });
  });
}
