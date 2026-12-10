import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/app.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/l10n/language_controller.dart';
import 'package:safetysystem/core/platform/phone_access.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/app_navigation_bar.dart';
import 'package:safetysystem/core/widgets/app_text_field.dart';
import 'package:safetysystem/core/widgets/prompt_link.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';
import 'package:safetysystem/features/alerts/presentation/alert_opener.dart';
import 'package:safetysystem/features/alerts/presentation/alert_retry_controller.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_controller.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_location_sharing_provider.dart';
import 'package:safetysystem/features/emergency/presentation/power_button_sos_controller.dart';
import 'package:safetysystem/features/journey/presentation/active_journey_controller.dart';
import 'package:safetysystem/features/journey/presentation/journey_tracking_provider.dart';
import 'package:safetysystem/features/onboarding/presentation/access_controller.dart';
import 'package:safetysystem/features/onboarding/presentation/access_row.dart';

import 'account_harness.dart';

/// How far each drag scrolls while looking for a control.
const _scrollStep = 100.0;

/// The whole app over an [AccountHarness], driven the way a user would: by
/// the texts on the screen in [language].
final class AccountApp {
  AccountApp(
    this.tester,
    this.harness, {
    this.language = AppLanguage.english,
    this.overrides = const [],
  }) : l10n = lookupAppLocalizations(language.locale);

  final WidgetTester tester;
  final AccountHarness harness;
  final AppLanguage language;

  /// More fakes, for the features after onboarding.
  final List<Override> overrides;
  final AppLocalizations l10n;

  ProviderContainer get _container =>
      ProviderScope.containerOf(tester.element(find.byType(PingoApp)));

  /// Starts the app, as no one is signed in yet: SCR-01 Welcome.
  Future<void> start() async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [...harness.overrides, ...overrides],
        child: const PingoApp(),
      ),
    );
    _container.read(languageProvider.notifier).choose(language);
    await tester.pumpAndSettle();
  }

  /// What `bootstrap.dart` does at start-up: the stage from the sign-in kept
  /// on the phone, any emergency going on, the retries of its alerts and the
  /// sharing of its location, any journey going on and its tracking, the
  /// check of the phone's permissions and settings, then power-button SOS.
  Future<void> restore() async {
    await _container.read(accountProvider.notifier).restore();
    await _container.read(emergencyProvider.notifier).restore();
    await _container.read(activeJourneyProvider.notifier).restore();
    _container
      ..read(alertRetryProvider)
      ..read(emergencyLocationSharingProvider)
      ..read(journeyTrackingProvider);
    await _container.read(accessProvider.notifier).refresh();
    await _container.read(powerButtonSosProvider.notifier).start();
    await tester.pumpAndSettle();
  }

  /// What `bootstrap.dart` does once the app is drawn: SCR-20 opens from a
  /// notification tap, the tap that started the app included, and from an
  /// emergency alert push. Needs the `ReceivedAlerts` overrides.
  Future<void> startAlertOpener() async {
    final starting = _container.read(alertOpenerProvider.notifier).start();
    await tester.pumpAndSettle();
    await starting;
    await tester.pumpAndSettle();
  }

  /// The user comes back to the app, for example from the phone's settings.
  Future<void> resume() async {
    harness.foreground.resume();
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

  /// Taps [tab] in the bottom navigation.
  Future<void> openTab(AppTab tab) => _tap(
    find.descendant(
      of: find.byType(AppNavigationBar),
      matching: find.text(tab.label(l10n)),
    ),
  );

  /// Taps what [finder] finds, scrolling to it first.
  Future<void> tap(Finder finder) => _tap(finder);

  /// Taps the button labelled [label].
  Future<void> tapButton(String label) =>
      _tap(find.widgetWithText(AppButton, label));

  /// Taps "Allow" or "Turn off" in the SCR-07 card titled [title].
  Future<void> tapAccessButton(String title) => _tap(
    find.descendant(
      of: find.widgetWithText(AccessRow, title),
      matching: find.byType(AppButton),
    ),
  );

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

  /// Goes through SCR-01 to SCR-08 as a new user, calling [check] on each
  /// screen once it shows: SCR-07 with one item still to allow, and SCR-08
  /// after location is turned off in the phone's settings.
  Future<void> visitEveryScreen(Future<void> Function() check) async {
    harness.auth.addAccount(
      email: testEmail,
      password: testPassword,
      verified: false,
    );
    harness.phone.set(RequiredAccess.microphone, AccessStatus.denied);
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

    await enter(l10n.fullNameLabel, 'Ayesha Khan');
    await enter(l10n.phoneNumberLabel, '+923001234567');
    await tapButton(l10n.saveAndContinue);
    await check();

    await tapAccessButton(l10n.accessMicrophone);
    await tapButton(l10n.continueLabel);
    harness.phone.set(RequiredAccess.location, AccessStatus.denied);
    await resume();
    await check();
  }
}
