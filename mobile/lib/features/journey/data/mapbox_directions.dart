import 'package:dio/dio.dart';
import 'package:safetysystem/core/geo/geo_point.dart';
import 'package:safetysystem/core/geo/polyline.dart';
import 'package:safetysystem/features/journey/data/mapbox_dio.dart';
import 'package:safetysystem/features/journey/domain/planned_route.dart';
import 'package:safetysystem/features/journey/domain/route_source.dart';

/// [RouteSource] over Mapbox's Directions API, driving profile only (SRS 5.2,
/// ADR-9), over [createMapboxDio]. The route's full path comes in Mapbox's
/// `polyline6` format, which the phone keeps as it is.
final class MapboxDirections implements RouteSource {
  MapboxDirections(this._dio, {required this._accessToken});

  /// Directions from Mapbox's API with the app's public [accessToken].
  factory MapboxDirections.create({required String accessToken}) =>
      MapboxDirections(createMapboxDio(), accessToken: accessToken);

  final Dio _dio;
  final String _accessToken;

  @override
  Future<PlannedRoute> drivingRoute({
    required GeoPoint from,
    required GeoPoint to,
  }) async {
    final Response<Object?> response;
    try {
      response = await _dio.get<Object?>(
        '$_drivingPath/${_coordinatesOf(from)};${_coordinatesOf(to)}',
        queryParameters: {
          _geometriesParameter: _polyline6,
          _overviewParameter: _fullOverview,
          _accessTokenParameter: _accessToken,
        },
      );
    } on DioException catch (exception, stackTrace) {
      Error.throwWithStackTrace(_failureOf(exception), stackTrace);
    }
    return _routeOf(response.data);
  }
}

String _coordinatesOf(GeoPoint point) => '${point.longitude},${point.latitude}';

/// Unreachable when no answer came. Mapbox refuses a destination too far to
/// drive to with "invalid input": the user chooses another one. Any other
/// error means the service isn't working.
RouteFailure _failureOf(DioException exception) {
  final response = exception.response;
  if (response == null) {
    return RouteUnreachable(exception);
  }
  return response.statusCode == _invalidInputStatus
      ? const RouteNotFound()
      : RouteUnavailable(response.statusCode);
}

/// The first route of a Directions answer. An answer without routes means no
/// road leads there; one the app can't read means the service isn't working.
PlannedRoute _routeOf(Object? answer) {
  switch (answer) {
    case {
      _routesKey: [
        {
          _geometryKey: final String geometry,
          _distanceKey: final num distance,
          _durationKey: final num duration,
        },
        ...,
      ],
    }:
      try {
        decodePolyline6(geometry);
      } on FormatException {
        throw const RouteUnavailable(null);
      }
      return PlannedRoute(
        encoded: geometry,
        distanceMeters: distance.toDouble(),
        travelTime: Duration(
          milliseconds: (duration * Duration.millisecondsPerSecond).round(),
        ),
      );
    case {_routesKey: []}:
      throw const RouteNotFound();
    default:
      throw const RouteUnavailable(null);
  }
}

// The Directions API (https://docs.mapbox.com/api/navigation/directions/).
const _drivingPath = '/directions/v5/mapbox/driving';
const _geometriesParameter = 'geometries';
const _polyline6 = 'polyline6';
const _overviewParameter = 'overview';
const _fullOverview = 'full';
const _accessTokenParameter = 'access_token';
const _routesKey = 'routes';
const _geometryKey = 'geometry';
const _distanceKey = 'distance';
const _durationKey = 'duration';
const _invalidInputStatus = 422;
