import 'package:dio/dio.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/domain/place_search.dart';

/// [PlaceSearch] over Mapbox's Search Box API, which finds named places as
/// well as addresses, each with its coordinates in one request (DECISIONS
/// B-3). It has its own `dio`, so the user's ID token never goes to Mapbox;
/// the public access token goes with each search, as Mapbox requires.
final class MapboxPlaceSearch implements PlaceSearch {
  MapboxPlaceSearch(this._dio, {required this._accessToken});

  /// A search against Mapbox's API with the app's public [accessToken].
  factory MapboxPlaceSearch.create({required String accessToken}) =>
      MapboxPlaceSearch(
        Dio(
          BaseOptions(
            baseUrl: AppConstants.mapboxApiBaseUrl,
            connectTimeout: AppConstants.apiConnectTimeout,
            sendTimeout: AppConstants.apiTransferTimeout,
            receiveTimeout: AppConstants.apiTransferTimeout,
          ),
        ),
        accessToken: accessToken,
      );

  final Dio _dio;
  final String _accessToken;

  @override
  Future<List<Destination>> find(
    String text, {
    required AppLanguage language,
    LocationFix? near,
  }) async {
    final Response<Object?> response;
    try {
      response = await _dio.get<Object?>(
        _forwardPath,
        queryParameters: {
          _queryParameter: text,
          _limitParameter: AppConstants.destinationSearchResults,
          _languageParameter: language.code,
          if (near != null)
            _proximityParameter: '${near.longitude},${near.latitude}',
          _accessTokenParameter: _accessToken,
        },
      );
    } on DioException catch (exception, stackTrace) {
      Error.throwWithStackTrace(_failureOf(exception), stackTrace);
    }
    return _destinationsOf(response.data);
  }
}

/// Unavailable when Mapbox answered with an error; unreachable when no answer
/// came.
PlaceSearchFailure _failureOf(DioException exception) =>
    switch (exception.response) {
      final response? => PlaceSearchUnavailable(response.statusCode),
      null => PlaceSearchUnreachable(exception),
    };

/// The places of a Search Box answer, a GeoJSON feature collection. A place
/// without a name or coordinates is left out.
List<Destination> _destinationsOf(Object? answer) {
  if (answer case {_featuresKey: final List<Object?> features}) {
    return [
      for (final feature in features)
        if (feature case {
          _propertiesKey:
              {
                _nameKey: final String name,
                _coordinatesKey: {
                  _latitudeKey: final num latitude,
                  _longitudeKey: final num longitude,
                },
              } &&
              final properties,
        })
          Destination(
            name: name,
            address: switch (properties) {
              {_placeKey: final String address} => address,
              _ => '',
            },
            latitude: latitude.toDouble(),
            longitude: longitude.toDouble(),
          ),
    ];
  }
  throw const PlaceSearchUnavailable(null);
}

// The Search Box API's forward search (https://docs.mapbox.com/api/search/search-box/).
const _forwardPath = '/search/searchbox/v1/forward';
const _queryParameter = 'q';
const _limitParameter = 'limit';
const _languageParameter = 'language';
const _proximityParameter = 'proximity';
const _accessTokenParameter = 'access_token';
const _featuresKey = 'features';
const _propertiesKey = 'properties';
const _nameKey = 'name';
const _placeKey = 'place_formatted';
const _coordinatesKey = 'coordinates';
const _latitudeKey = 'latitude';
const _longitudeKey = 'longitude';
