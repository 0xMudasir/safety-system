import 'package:safetysystem/core/l10n/generated/app_localizations.dart';

/// [names] as one phrase in the app's language, such as "Ali", "Ali and Hina"
/// or "Ali, Hina and Sara".
String nameListOf(List<String> names, AppLocalizations l10n) => switch (names) {
  [] => '',
  [final only] => only,
  [...final others, final last] => l10n.nameListLast(
    others.join(l10n.nameListSeparator),
    last,
  ),
};
