import 'dart:ui';

/// The app's languages (UI-6). [code] is also what the backend stores as the
/// user's language (`en` or `ur`, API-03).
enum AppLanguage {
  english('en'),
  urdu('ur');

  const AppLanguage(this.code);

  final String code;

  Locale get locale => Locale(code);
}
