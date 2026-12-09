import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/domain/place_search.dart';

/// A place search that answers with [places], or throws [failure], and keeps
/// what it was asked.
final class FakePlaceSearch implements PlaceSearch {
  List<Destination> places = const [];
  PlaceSearchFailure? failure;
  final searches = <(String, AppLanguage, LocationFix?)>[];

  @override
  Future<List<Destination>> find(
    String text, {
    required AppLanguage language,
    LocationFix? near,
  }) async {
    searches.add((text, language, near));
    if (failure case final failure?) {
      throw failure;
    }
    return places;
  }
}
