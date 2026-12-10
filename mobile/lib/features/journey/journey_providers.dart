import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/di/sync_providers.dart';
import 'package:safetysystem/features/account/auth_providers.dart';
import 'package:safetysystem/features/journey/data/journey_store.dart';
import 'package:safetysystem/features/journey/data/mapbox_directions.dart';
import 'package:safetysystem/features/journey/data/mapbox_place_search.dart';
import 'package:safetysystem/features/journey/data/queued_journey_sync.dart';
import 'package:safetysystem/features/journey/domain/destination_search.dart';
import 'package:safetysystem/features/journey/domain/journey_service.dart';
import 'package:safetysystem/features/journey/domain/journey_sources.dart';
import 'package:safetysystem/features/journey/domain/place_search.dart';
import 'package:safetysystem/features/journey/domain/route_source.dart';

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

/// Mapbox's driving directions, with the app's public token (SRS 5.2).
final routeSourceProvider = Provider<RouteSource>(
  (ref) => MapboxDirections.create(
    accessToken: ref.watch(appConfigProvider).mapboxAccessToken,
  ),
);

/// Sends each journey's summary to the backend through the queue (API-10).
final journeySyncProvider = Provider<JourneySync>(
  (ref) => QueuedJourneySync(ref.watch(syncQueueProvider)),
);

/// Starts monitored journeys, keeps their trail and gives what their
/// monitoring needs (FR-13, FR-15 to FR-18).
final journeyServiceProvider = Provider<JourneyService>(
  (ref) => JourneyService(
    auth: ref.watch(authServiceProvider),
    local: JourneyStore(ref.watch(appDatabaseProvider)),
    routes: ref.watch(routeSourceProvider),
    location: ref.watch(locationSourceProvider),
    sync: ref.watch(journeySyncProvider),
    ids: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
    logger: ref.watch(appLoggerProvider),
  ),
);
