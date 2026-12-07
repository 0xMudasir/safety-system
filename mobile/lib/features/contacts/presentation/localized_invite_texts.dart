import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/features/contacts/domain/contacts_sources.dart';

/// [InviteTexts] from the app's translations, in the language of the user's
/// profile rather than the phone's (CLAUDE.md §4.16, UI-6).
final class LocalizedInviteTexts implements InviteTexts {
  const LocalizedInviteTexts();

  @override
  String invite({
    required AppLanguage language,
    required String ownerName,
    required String inviteCode,
  }) =>
      lookupAppLocalizations(language.locale).inviteSms(ownerName, inviteCode);
}
