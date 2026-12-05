import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/app.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/l10n/language_controller.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/app_text_field.dart';
import 'package:safetysystem/core/widgets/prompt_link.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';

import 'account_harness.dart';

/// How far each drag scrolls while looking for a control.
const _scrollStep = 100.0;

/// The whole app over an [AccountHarness], driven the way a user would: by
/// the texts on the screen in [language].
final class AccountApp {
  AccountApp(this.tester, this.harness, {this.language = AppLanguage.english})
    : l10n = lookupAppLocalizations(language.locale);

  final WidgetTester tester;
  final AccountHarness harness;
  final AppLanguage language;
  final AppLocalizations l10n;

  ProviderContainer get _container =>
      ProviderScope.containerOf(tester.element(find.byType(PingoApp)));

  /// Starts the app, as no one is signed in yet: SCR-01 Welcome.
  Future<void> start() async {
    await tester.pumpWidget(
      ProviderScope(overrides: harness.overrides, child: const PingoApp()),
    );
    _container.read(languageProvider.notifier).choose(language);
    await tester.pumpAndSettle();
  }

  /// What `bootstrap.dart` does at start-up: the stage from the sign-in kept
  /// on the phone.
  Future<void> restore() async {
    await _container.read(accountProvider.notifier).restore();
    await tester.pumpAndSettle();
  }

  /// Types [text] into the field labelled [label].
  Future<void> enter(String label, String text) async {
    final field = find.widgetWithText(AppTextField, label);
    await _reveal(field);
    await tester.enterText(
      find.descendant(of: field, matching: find.byType(TextField)),
      text,
    );
    await tester.pump();
  }

  /// Taps the button labelled [label].
  Future<void> tapButton(String label) =>
      _tap(find.widgetWithText(AppButton, label));

  /// Taps the "prompt link" line at the bottom of the screen.
  Future<void> tapPromptLink() => _tap(find.byType(PromptLink));

  /// Taps the text button showing [text].
  Future<void> tapTextButton(String text) =>
      _tap(find.widgetWithText(TextButton, text));

  /// Taps the header's back arrow.
  Future<void> back() => _tap(
    find.descendant(
      of: find.byType(AppHeader),
      matching: find.byType(IconButton),
    ),
  );

  Future<void> _tap(Finder finder) async {
    await _reveal(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Scrolls the screen to [finder], as a user would on a small phone or at a
  /// large text size: from the top, as it may be above what is shown.
  Future<void> _reveal(Finder finder) async {
    final scrollable = find.byType(Scrollable).first;
    if (finder.evaluate().isEmpty) {
      final position = tester.state<ScrollableState>(scrollable).position;
      position.jumpTo(position.minScrollExtent);
      await tester.pump();
    }
    await tester.scrollUntilVisible(
      finder,
      _scrollStep,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();
  }

  /// Goes through SCR-01 to SCR-06 as a new user, calling [check] on each
  /// screen once it shows.
  Future<void> visitEveryScreen(Future<void> Function() check) async {
    harness.auth.addAccount(
      email: testEmail,
      password: testPassword,
      verified: false,
    );
    await start();
    await check();

    await tapButton(l10n.createAccount);
    await check();
    await back();

    await tapButton(l10n.signIn);
    await check();

    await tapTextButton(l10n.forgotPassword);
    await enter(l10n.emailLabel, testEmail);
    await tapButton(l10n.sendResetLink);
    await check();
    await back();

    await enter(l10n.emailLabel, testEmail);
    await enter(l10n.passwordLabel, testPassword);
    await tapButton(l10n.signIn);
    await check();

    harness.auth.openVerificationLink(testEmail);
    await tapButton(l10n.emailVerified);
    await check();
  }
}
