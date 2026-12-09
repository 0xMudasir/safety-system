import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/domain/place_search.dart';

/// The destination search of Start journey (SCR-10; FR-13, DECISIONS B-3).
/// Text shorter than [AppConstants.destinationSearchMinLength] is not searched,
/// and places near the phone's last known location come first, without waiting
/// for a new one. A search the service refuses is logged, as it means the app
/// is set up wrongly; one that can't reach it is not, as the user is told to
/// connect.
final class DestinationSearch {
  DestinationSearch({
    required this._places,
    required this._location,
    required this._logger,
  });

  final PlaceSearch _places;
  final LocationSource _location;
  final AppLogger _logger;

  /// The places matching [text] in [language]. Throws a [PlaceSearchFailure]
  /// when the search can't be done.
  Future<List<Destination>> find(
    String text, {
    required AppLanguage language,
  }) async {
    final query = text.trim();
    if (query.length < AppConstants.destinationSearchMinLength) {
      return const [];
    }
    final near = await _location.lastKnown();
    try {
      return await _places.find(query, language: language, near: near);
    } on PlaceSearchUnavailable catch (failure, stackTrace) {
      _logger.error('The destination search was refused', failure, stackTrace);
      rethrow;
    }
  }
}
