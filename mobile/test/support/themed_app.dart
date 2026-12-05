import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/theme/app_theme.dart';

/// Shows [child] on a screen of the app, with its theme and texts in
/// [language], at the phone's text size times [textScale].
Future<void> pumpThemed(
  WidgetTester tester,
  Widget child, {
  AppLanguage language = AppLanguage.english,
  double textScale = 1,
}) => tester.pumpWidget(
  MaterialApp(
    theme: buildAppTheme(),
    locale: language.locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    builder: (context, app) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: app!,
    ),
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Align(alignment: Alignment.topCenter, child: child),
      ),
    ),
  ),
);

/// The colour [finder]'s nearest `Material` is filled with, such as a
/// button's.
Color? materialColorOf(WidgetTester tester, Finder finder) => tester
    .widget<Material>(
      find.descendant(of: finder, matching: find.byType(Material)).first,
    )
    .color;
