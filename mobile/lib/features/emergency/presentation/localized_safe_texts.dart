import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/features/emergency/domain/emergency_sources.dart';

/// [SafeTexts] from the app's translations, in the language of the user's
/// profile rather than the phone's (CLAUDE.md §4.16, UI-6).
final class LocalizedSafeTexts implements SafeTexts {
  const LocalizedSafeTexts();

  @override
  String userSafe({required AppLanguage language, required String userName}) =>
      lookupAppLocalizations(language.locale).userSafeSms(userName);
}
