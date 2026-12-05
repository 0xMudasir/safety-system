import 'dart:ui';

/// The app's languages (UI-6). [code] is also what the backend stores as the
/// user's language (`en` or `ur`, API-03).
enum AppLanguage {
  english('en'),
  urdu('ur');

  const AppLanguage(this.code);

  final String code;

  Locale get locale => Locale(code);

  /// The app language shown for [locale]: Urdu for Urdu, English otherwise,
  /// as the app falls back to English (DECISIONS D-023).
  static AppLanguage of(Locale locale) => values.firstWhere(
    (language) => language.code == locale.languageCode,
    orElse: () => english,
  );
}
