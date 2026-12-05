import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/l10n/app_language.dart';

/// The language the user chose, or null until they choose one. Until then the
/// app follows the phone's language, or uses English when the phone's language
/// isn't one of the app's (UI-6, DECISIONS D-023).
// TODO(P2): keep the choice made on SCR-30 Language and send it to the backend (API-03).
class LanguageController extends Notifier<AppLanguage?> {
  @override
  AppLanguage? build() => null;

  /// Switches every screen to [language] at once.
  void choose(AppLanguage language) => state = language;
}

final languageProvider = NotifierProvider<LanguageController, AppLanguage?>(
  LanguageController.new,
);
