import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/l10n/language_controller.dart';

/// The app's texts in its language, the user's choice, else the phone's
/// (UI-6, D-023), for what shows without a screen, such as the ongoing
/// notifications of power-button SOS and background location, which run
/// with the app closed.
final appTextsProvider = Provider<AppLocalizations>(
  (ref) => lookupAppLocalizations(ref.watch(appLanguageProvider).locale),
);

/// The app's language: the user's choice, else the phone's (UI-6, D-023).
final appLanguageProvider = Provider<AppLanguage>(
  (ref) =>
      ref.watch(languageProvider) ??
      AppLanguage.of(PlatformDispatcher.instance.locale),
);
