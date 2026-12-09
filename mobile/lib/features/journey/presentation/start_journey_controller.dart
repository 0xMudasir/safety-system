import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/geo/geo_point.dart';
import 'package:safetysystem/core/l10n/app_texts.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/core/platform/map_view.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/domain/place_search.dart';
import 'package:safetysystem/features/journey/domain/planned_route.dart';
import 'package:safetysystem/features/journey/domain/route_source.dart';
import 'package:safetysystem/features/journey/journey_providers.dart';

/// Where the destination search of SCR-10 stands.
enum DestinationSearchStatus {
  /// Nothing to search yet, or a destination was chosen.
  idle,
  searching,
  found,

  /// FR-13: the destination can't be found; the user is told what to correct.
  nothingFound,

  /// The search service can't be reached: the user is told to connect.
  unreachable,

  /// The search service answered with an error.
  unavailable,
}

/// Where the driving route to the chosen destination stands (FR-13).
enum RouteStatus {
  /// No destination is chosen.
  none,
  finding,
  found,

  /// The user's location isn't known, so no route can start from it.
  noLocation,

  /// FR-13, USE-6: no internet; the user is told to connect and try again.
  unreachable,

  /// The route service answered with an error.
  unavailable,

  /// FR-13: no road leads to the destination; the user chooses another.
  notFound,
}

/// SCR-10 Start journey: the user's position, the destination search, the
/// destination chosen from it and the driving route there (FR-13).
final class StartJourneyState {
  const StartJourneyState({
    this.you,
    this.status = DestinationSearchStatus.idle,
    this.places = const [],
    this.destination,
    this.routeStatus = RouteStatus.none,
    this.route,
    this.starting = false,
  });

  /// The phone's location, once known.
  final LocationFix? you;
  final DestinationSearchStatus status;

  /// The places found, while [status] is [DestinationSearchStatus.found].
  final List<Destination> places;
  final Destination? destination;
  final RouteStatus routeStatus;

  /// The route to [destination], while [routeStatus] is [RouteStatus.found].
  final PlannedRoute? route;

  /// Start monitoring was pressed, and the journey is starting.
  final bool starting;

  /// Start monitoring can be pressed: a destination is chosen, and nothing
  /// is under way. A route that failed is tried again.
  bool get canStart =>
      destination != null && routeStatus != RouteStatus.finding && !starting;

  /// The map: the user, the chosen destination and the route between them,
  /// framed together.
  MapScene get scene => MapScene([
    if (you case final you?)
      MapMarker(
        MapMarkerKind.you,
        latitude: you.latitude,
        longitude: you.longitude,
      ),
    if (destination case final destination?)
      MapMarker(
        MapMarkerKind.destination,
        latitude: destination.latitude,
        longitude: destination.longitude,
      ),
  ], route: route?.path ?? const []);

  StartJourneyState _withYou(LocationFix you) => StartJourneyState(
    you: you,
    status: status,
    places: places,
    destination: destination,
    routeStatus: routeStatus,
    route: route,
    starting: starting,
  );

  StartJourneyState _withRoute(RouteStatus routeStatus, PlannedRoute? route) =>
      StartJourneyState(
        you: you,
        destination: destination,
        routeStatus: routeStatus,
        route: route,
      );
}

/// Runs SCR-10. The map shows the phone's last known location at once, then
/// its location now. A search runs once the user stops typing, or at once on
/// the keyboard's search key; the answer to an older search is dropped.
/// Choosing a place makes it the destination and shows the driving route
/// there; typing again drops both. Start monitoring takes the route again,
/// so the journey keeps the route as it is when it starts (FR-13).
class StartJourneyController extends Notifier<StartJourneyState> {
  Timer? _pause;

  /// The latest search; an answer to any other is dropped.
  int _search = 0;

  /// The latest route request; an answer to any other is dropped.
  int _routeRequest = 0;

  @override
  StartJourneyState build() {
    ref.onDispose(() => _pause?.cancel());
    unawaited(_locate());
    return const StartJourneyState();
  }

  /// The user typed [text].
  void type(String text) => _start(text, waitForPause: true);

  /// The user pressed the keyboard's search key with [text].
  void submit(String text) => _start(text, waitForPause: false);

  /// The user chose [destination] from the places found: the route there
  /// is found and shown.
  void choose(Destination destination) {
    _stopSearch();
    final request = _stopRoute();
    state = StartJourneyState(
      you: state.you,
      destination: destination,
      routeStatus: RouteStatus.finding,
    );
    unawaited(_showRoute(destination, request));
  }

  /// The user emptied the search field.
  void clear() {
    _stopSearch();
    _stopRoute();
    state = StartJourneyState(you: state.you);
  }

  /// Start monitoring (FR-13): the route is taken again now and the journey
  /// starts with it, kept on the phone. Without a route the journey doesn't
  /// start, and the user is told why. Returns whether a journey goes on now:
  /// the one started, or one started before (DECISIONS D-045).
  Future<bool> startMonitoring() async {
    final destination = state.destination;
    if (destination == null || !state.canStart) {
      return false;
    }
    final request = _routeRequest;
    state = StartJourneyState(
      you: state.you,
      destination: destination,
      routeStatus: state.routeStatus,
      route: state.route,
      starting: true,
    );
    final (status, route) = await _routeTo(destination);
    if (!ref.mounted || request != _routeRequest) {
      return false;
    }
    if (route == null) {
      state = state._withRoute(status, null);
      return false;
    }
    await ref.read(journeyServiceProvider).start(destination, route);
    return true;
  }

  Future<void> _locate() async {
    final location = ref.read(locationSourceProvider);
    _showYou(await location.lastKnown());
    _showYou(
      await location.current(timeLimit: AppConstants.mapLocationTimeLimit),
    );
  }

  void _showYou(LocationFix? fix) {
    if (fix == null || !ref.mounted) {
      return;
    }
    state = state._withYou(fix);
  }

  void _start(String text, {required bool waitForPause}) {
    final search = _stopSearch();
    _stopRoute();
    if (text.trim().length < AppConstants.destinationSearchMinLength) {
      state = StartJourneyState(you: state.you);
      return;
    }
    state = StartJourneyState(
      you: state.you,
      status: DestinationSearchStatus.searching,
    );
    if (waitForPause) {
      _pause = ref.read(timerStarterProvider)(
        AppConstants.destinationSearchPause,
        () => unawaited(_find(text, search)),
      );
    } else {
      unawaited(_find(text, search));
    }
  }

  /// Stops the search waiting or under way, and returns the next one's number.
  int _stopSearch() {
    _pause?.cancel();
    return ++_search;
  }

  /// Drops the answer to the route request under way, and returns the next
  /// one's number.
  int _stopRoute() => ++_routeRequest;

  Future<void> _showRoute(Destination destination, int request) async {
    final (status, route) = await _routeTo(destination);
    if (!ref.mounted || request != _routeRequest) {
      return;
    }
    state = state._withRoute(status, route);
  }

  /// The driving route from the user's location to [destination], or why
  /// there is none.
  Future<(RouteStatus, PlannedRoute?)> _routeTo(Destination destination) async {
    final from = await _startingPoint();
    if (from == null) {
      return (RouteStatus.noLocation, null);
    }
    try {
      final route = await ref
          .read(journeyServiceProvider)
          .routeTo(destination, from: from);
      return (RouteStatus.found, route);
    } on RouteUnreachable {
      return (RouteStatus.unreachable, null);
    } on RouteUnavailable {
      return (RouteStatus.unavailable, null);
    } on RouteNotFound {
      return (RouteStatus.notFound, null);
    }
  }

  /// Where the route starts: the user's location, found now when it isn't
  /// known yet.
  Future<GeoPoint?> _startingPoint() async {
    if (state.you == null) {
      _showYou(
        await ref
            .read(locationSourceProvider)
            .current(timeLimit: AppConstants.mapLocationTimeLimit),
      );
      if (!ref.mounted) {
        return null;
      }
    }
    final you = state.you;
    return you == null ? null : GeoPoint(you.latitude, you.longitude);
  }

  Future<void> _find(String text, int search) async {
    final (status, places) = await _placesFor(text);
    if (!ref.mounted || search != _search) {
      return;
    }
    state = StartJourneyState(you: state.you, status: status, places: places);
  }

  Future<(DestinationSearchStatus, List<Destination>)> _placesFor(
    String text,
  ) async {
    try {
      final places = await ref
          .read(destinationSearchProvider)
          .find(text, language: ref.read(appLanguageProvider));
      return places.isEmpty
          ? (DestinationSearchStatus.nothingFound, places)
          : (DestinationSearchStatus.found, places);
    } on PlaceSearchUnreachable {
      return (DestinationSearchStatus.unreachable, const <Destination>[]);
    } on PlaceSearchUnavailable {
      return (DestinationSearchStatus.unavailable, const <Destination>[]);
    }
  }
}

final startJourneyProvider =
    NotifierProvider.autoDispose<StartJourneyController, StartJourneyState>(
      StartJourneyController.new,
    );
