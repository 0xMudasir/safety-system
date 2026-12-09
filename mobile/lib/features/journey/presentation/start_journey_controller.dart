import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/l10n/app_texts.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/core/platform/map_view.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/domain/place_search.dart';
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

/// SCR-10 Start journey: the user's position, the destination search and the
/// destination chosen from it (FR-13).
final class StartJourneyState {
  const StartJourneyState({
    this.you,
    this.status = DestinationSearchStatus.idle,
    this.places = const [],
    this.destination,
  });

  /// The phone's location, once known.
  final LocationFix? you;
  final DestinationSearchStatus status;

  /// The places found, while [status] is [DestinationSearchStatus.found].
  final List<Destination> places;
  final Destination? destination;

  /// The map: the user and the chosen destination, framed together.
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
  ]);
}

/// Runs SCR-10. The map shows the phone's last known location at once, then
/// its location now. A search runs once the user stops typing, or at once on
/// the keyboard's search key; the answer to an older search is dropped.
/// Choosing a place makes it the destination; typing again drops it.
class StartJourneyController extends Notifier<StartJourneyState> {
  Timer? _pause;

  /// The latest search; an answer to any other is dropped.
  int _search = 0;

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

  void choose(Destination destination) {
    _stopSearch();
    state = StartJourneyState(you: state.you, destination: destination);
  }

  /// The user emptied the search field.
  void clear() {
    _stopSearch();
    state = StartJourneyState(you: state.you);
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
    state = StartJourneyState(
      you: fix,
      status: state.status,
      places: state.places,
      destination: state.destination,
    );
  }

  void _start(String text, {required bool waitForPause}) {
    final search = _stopSearch();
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
