import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';

/// Finds places by name or address, for the destination of a journey (FR-13,
/// DECISIONS B-3).
abstract interface class PlaceSearch {
  /// The places matching [text], named in [language], those nearest [near]
  /// first when it is given. Throws a [PlaceSearchFailure] when the search
  /// can't be done.
  Future<List<Destination>> find(
    String text, {
    required AppLanguage language,
    LocationFix? near,
  });
}

/// The destination search could not be done.
sealed class PlaceSearchFailure implements Exception {
  const PlaceSearchFailure();
}

/// The search service could not be reached: no internet, or no answer in
/// time.
final class PlaceSearchUnreachable extends PlaceSearchFailure {
  const PlaceSearchUnreachable(this.cause);

  final Object cause;

  @override
  String toString() => 'PlaceSearchUnreachable: $cause';
}

/// The search service answered, but with an error, such as a refused token
/// or too many searches, or with an answer the app can't read.
final class PlaceSearchUnavailable extends PlaceSearchFailure {
  const PlaceSearchUnavailable(this.statusCode);

  /// The HTTP status of the answer; null when the answer couldn't be read.
  final int? statusCode;

  @override
  String toString() => 'PlaceSearchUnavailable: HTTP $statusCode';
}
