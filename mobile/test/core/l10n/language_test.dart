import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/app.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/language_controller.dart';
import 'package:safetysystem/features/account/presentation/welcome_screen.dart';

Future<void> _startApp(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: PingoApp()));
  await tester.pumpAndSettle();
}

void _setPhoneLanguage(WidgetTester tester, Locale locale) {
  tester.platformDispatcher.localesTestValue = [locale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
}

/// The first screen, SCR-01 Welcome, as no one is signed in.
BuildContext _home(WidgetTester tester) =>
    tester.element(find.byType(WelcomeScreen));

Future<void> _choose(WidgetTester tester, AppLanguage language) async {
  ProviderScope.containerOf(_home(tester))
      .read(languageProvider.notifier)
      .choose(language);
  await tester.pumpAndSettle();
}

void main() {
  group('Language (UI-6)', () {
    test('UI-6 has no language of its own until the user chooses one', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(languageProvider), isNull);

      container.read(languageProvider.notifier).choose(AppLanguage.urdu);

      expect(container.read(languageProvider), AppLanguage.urdu);
    });

    testWidgets('UI-6 choosing Urdu lays the screens out right to left', (
      tester,
    ) async {
      _setPhoneLanguage(tester, const Locale('en', 'US'));
      await _startApp(tester);
      expect(Directionality.of(_home(tester)), TextDirection.ltr);

      await _choose(tester, AppLanguage.urdu);

      expect(Localizations.localeOf(_home(tester)), AppLanguage.urdu.locale);
      expect(Directionality.of(_home(tester)), TextDirection.rtl);
    });

    testWidgets('UI-6 follows the phone when its language is Urdu', (
      tester,
    ) async {
      _setPhoneLanguage(tester, const Locale('ur', 'PK'));

      await _startApp(tester);

      expect(Localizations.localeOf(_home(tester)), AppLanguage.urdu.locale);
      expect(Directionality.of(_home(tester)), TextDirection.rtl);
    });

    testWidgets(
      "UI-6 uses English when the phone's language is not one of the app's",
      (tester) async {
        _setPhoneLanguage(tester, const Locale('fr', 'FR'));

        await _startApp(tester);

        expect(
          Localizations.localeOf(_home(tester)),
          AppLanguage.english.locale,
        );
        expect(Directionality.of(_home(tester)), TextDirection.ltr);
      },
    );

    testWidgets("UI-6 the user's choice wins over the phone's language", (
      tester,
    ) async {
      _setPhoneLanguage(tester, const Locale('ur', 'PK'));
      await _startApp(tester);

      await _choose(tester, AppLanguage.english);

      expect(Localizations.localeOf(_home(tester)), AppLanguage.english.locale);
      expect(Directionality.of(_home(tester)), TextDirection.ltr);
    });

    testWidgets('UI-6 takes the app title from the localization files', (
      tester,
    ) async {
      await _startApp(tester);

      expect(tester.widget<Title>(find.byType(Title)).title, 'PINGO');
    });
  });
}
