import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/features/journey/data/mapbox_place_search.dart';
import 'package:safetysystem/features/journey/domain/destination_search.dart';
import 'package:safetysystem/features/journey/domain/place_search.dart';

/// Mapbox's place search, with the app's public token (DECISIONS B-3).
final placeSearchProvider = Provider<PlaceSearch>(
  (ref) => MapboxPlaceSearch.create(
    accessToken: ref.watch(appConfigProvider).mapboxAccessToken,
  ),
);

/// The destination search of Start journey (SCR-10).
final destinationSearchProvider = Provider<DestinationSearch>(
  (ref) => DestinationSearch(
    places: ref.watch(placeSearchProvider),
    location: ref.watch(locationSourceProvider),
    logger: ref.watch(appLoggerProvider),
  ),
);
