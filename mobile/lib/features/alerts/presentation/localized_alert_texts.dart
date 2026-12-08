import 'package:safetysystem/core/formatting/coordinates.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/features/alerts/domain/alert_sources.dart';

/// [AlertTexts] from the app's translations, in the language of the user's
/// profile rather than the phone's (CLAUDE.md §4.16, UI-6). The time is the
/// phone's local time; the coordinates and the link stay as they are (CI-5).
final class LocalizedAlertTexts implements AlertTexts {
  const LocalizedAlertTexts();

  @override
  String emergency({
    required AppLanguage language,
    required String userName,
    required LocationFix? location,
  }) {
    final texts = lookupAppLocalizations(language.locale);
    if (location == null) {
      return texts.emergencySmsNoLocation(userName);
    }
    return texts.emergencySms(
      userName,
      location.recordedAt.toLocal(),
      coordinatesOf(location.latitude, location.longitude),
      mapLinkOf(location.latitude, location.longitude),
    );
  }
}
