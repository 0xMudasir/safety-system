import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/geo/geo_point.dart';
import 'package:safetysystem/features/journey/data/mapbox_directions.dart';
import 'package:safetysystem/features/journey/domain/planned_route.dart';
import 'package:safetysystem/features/journey/domain/route_source.dart';

import '../../../support/fake_http_adapter.dart';

const _token = 'pk.test-public-token';
const _here = GeoPoint(33.6844, 73.0479);
const _airUniversity = GeoPoint(33.7138, 73.0247);

/// A route as Mapbox sends it, with Google's example path.
const _geometry = r'_p~iF~ps|U_ulLnnqC_mqNvxq`@';

Map<String, Object?> _route({
  Object? geometry = _geometry,
  Object? distance = 12431.7,
  Object? duration = 1497.3,
}) => {
  'geometry': ?geometry,
  'distance': ?distance,
  'duration': ?duration,
  'weight': 1600.2,
  'weight_name': 'auto',
  'legs': <Object>[],
};

Map<String, Object?> _answer(List<Object?> routes, {String code = 'Ok'}) => {
  'code': code,
  'routes': routes,
  'waypoints': <Object>[],
  'uuid': 'route-request-1',
};

void main() {
  late FakeHttpAdapter adapter;
  late MapboxDirections directions;

  void answerWith(Future<ResponseBody> Function(RequestOptions) answer) {
    adapter = FakeHttpAdapter(answer);
    directions = MapboxDirections(
      Dio(BaseOptions(baseUrl: AppConstants.mapboxApiBaseUrl))
        ..httpClientAdapter = adapter,
      accessToken: _token,
    );
  }

  Future<PlannedRoute> route() =>
      directions.drivingRoute(from: _here, to: _airUniversity);

  group('Mapbox driving directions (FR-13, SRS 5.2, ADR-9)', () {
    test('SRS 5.2 asks Mapbox for the driving route from the user to the '
        'destination, its full path in polyline6, with the public '
        'token', () async {
      answerWith((_) => jsonAnswer(_answer([_route()])));

      await route();

      final request = adapter.requests.single;
      expect(request.method, 'GET');
      expect(
        request.uri.toString(),
        startsWith(
          'https://api.mapbox.com/directions/v5/mapbox/driving/'
          '73.0479,33.6844;73.0247,33.7138?',
        ),
      );
      expect(request.queryParameters, {
        'geometries': 'polyline6',
        'overview': 'full',
        'access_token': _token,
      });
    });

    test('FR-13 sends Mapbox only its public token, never the user\'s ID '
        'token', () async {
      answerWith((_) => jsonAnswer(_answer([_route()])));

      await route();

      expect(
        adapter.requests.single.headers.keys.map((key) => key.toLowerCase()),
        isNot(contains('authorization')),
      );
    });

    test('FR-13 FR-17 reads the first route: its path as Mapbox gives it, '
        'its distance in metres and its travel time', () async {
      answerWith(
        (_) => jsonAnswer(
          _answer([
            _route(),
            _route(geometry: '??', distance: 9000, duration: 900),
          ]),
        ),
      );

      final planned = await route();

      expect(
        planned,
        PlannedRoute(
          encoded: _geometry,
          distanceMeters: 12431.7,
          travelTime: const Duration(milliseconds: 1497300),
        ),
      );
      expect(planned.path, const [
        GeoPoint(3.85, -12.02),
        GeoPoint(4.07, -12.095),
        GeoPoint(4.3252, -12.6453),
      ]);
    });

    test('reads whole numbers of metres and seconds', () async {
      answerWith(
        (_) => jsonAnswer(_answer([_route(distance: 850, duration: 300)])),
      );

      final planned = await route();

      expect(planned.distanceMeters, 850);
      expect(planned.travelTime, const Duration(minutes: 5));
    });

    test('FR-13 no road to the destination means no route', () async {
      answerWith((_) => jsonAnswer(_answer(const [], code: 'NoRoute')));

      await expectLater(route(), throwsA(isA<RouteNotFound>()));
    });

    test('FR-13 a destination too far to drive to means no route', () async {
      answerWith(
        (_) => jsonAnswer({
          'code': 'InvalidInput',
          'message': 'Route exceeds maximum distance limitation',
        }, status: 422),
      );

      await expectLater(route(), throwsA(isA<RouteNotFound>()));
    });

    for (final status in [401, 403, 429, 500]) {
      test(
        'an error answer ($status) means the service isn\'t working',
        () async {
          answerWith((_) => jsonAnswer({'message': 'No'}, status: status));

          await expectLater(
            route(),
            throwsA(
              isA<RouteUnavailable>().having(
                (failure) => failure.statusCode,
                'statusCode',
                status,
              ),
            ),
          );
        },
      );
    }

    for (final (name, answer) in [
      ('without routes', <String, Object?>{'message': 'Not directions'}),
      ('with a route without its path', _answer([_route(geometry: null)])),
      ('with a route without its distance', _answer([_route(distance: null)])),
      (
        'with a route without its travel time',
        _answer([_route(duration: null)]),
      ),
      ('with a path cut short', _answer([_route(geometry: '_p~iF~ps|')])),
      ('with a path of the wrong kind', _answer([_route(geometry: 42)])),
    ]) {
      test('an answer $name can\'t be read: the service isn\'t '
          'working', () async {
        answerWith((_) => jsonAnswer(answer));

        await expectLater(
          route(),
          throwsA(
            isA<RouteUnavailable>().having(
              (failure) => failure.statusCode,
              'statusCode',
              isNull,
            ),
          ),
        );
      });
    }

    test('FR-13 USE-6 no connection means Mapbox can\'t be reached', () async {
      answerWith(noConnection);

      await expectLater(route(), throwsA(isA<RouteUnreachable>()));
    });
  });
}
