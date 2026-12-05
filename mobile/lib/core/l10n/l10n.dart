import 'package:flutter/widgets.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';

/// Every text the user sees comes from `context.l10n`, in the app's language
/// (UI-6). The texts are in lib/core/l10n/arb.
extension AppLocalizationsOf on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
