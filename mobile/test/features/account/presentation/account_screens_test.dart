import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/widgets/inline_error.dart';
import 'package:safetysystem/features/account/domain/account_failure.dart';
import 'package:safetysystem/features/account/presentation/profile_screen.dart';
import 'package:safetysystem/features/account/presentation/reset_password_screen.dart';
import 'package:safetysystem/features/account/presentation/sign_in_screen.dart';
import 'package:safetysystem/features/account/presentation/sign_up_screen.dart';
import 'package:safetysystem/features/account/presentation/verify_email_screen.dart';
import 'package:safetysystem/features/account/presentation/welcome_screen.dart';
import 'package:safetysystem/features/home/presentation/home_screen.dart';
import 'package:safetysystem/features/onboarding/presentation/before_you_start_screen.dart';

import '../../../support/account_app.dart';
import '../../../support/account_harness.dart';
import '../../../support/fake_account_backend.dart';

/// A phone-sized screen: 360 x 780.
void _usePhoneScreen(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1080, 2340)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  late AccountHarness harness;

  setUp(() => harness = AccountHarness());
  tearDown(() => harness.close());

  group('Account screens SCR-01 to SCR-06 (FR-53, UC-01)', () {
    testWidgets('UC-01 1a 5a a new user signs up, verifies the email, saves '
        'the profile, goes through onboarding and reaches Home (API-03)', (
      tester,
    ) async {
      _usePhoneScreen(tester);
      final app = AccountApp(tester, harness);
      final l10n = app.l10n;
      await app.start();
      expect(find.byType(WelcomeScreen), findsOneWidget);

      await app.tapButton(l10n.createAccount);
      expect(find.byType(SignUpScreen), findsOneWidget);
      await app.enter(l10n.emailLabel, ' $testEmail ');
      await app.enter(l10n.passwordLabel, testPassword);
      await app.tapButton(l10n.createAccount);

      expect(find.byType(VerifyEmailScreen), findsOneWidget);
      expect(find.text(l10n.verifyEmailSent(testEmail)), findsOneWidget);
      expect(harness.auth.verificationLinksSent, 1);

      await app.tapButton(l10n.emailVerified);
      expect(find.byType(VerifyEmailScreen), findsOneWidget);
      expect(find.text(l10n.errorEmailNotVerified), findsOneWidget);

      harness.auth.openVerificationLink(testEmail);
      await app.tapButton(l10n.emailVerified);

      expect(find.byType(ProfileScreen), findsOneWidget);
      expect(find.text(testEmail), findsOneWidget);
      await app.enter(l10n.fullNameLabel, ' Ayesha Khan ');
      await app.enter(l10n.phoneNumberLabel, '+92 300 1234567');
      await app.tapButton(l10n.saveAndContinue);

      expect(find.byType(BeforeYouStartScreen), findsOneWidget);
      await app.tapButton(l10n.continueLabel);
      expect(find.byType(HomeScreen), findsOneWidget);
      final saved = harness.backend.saved.single;
      expect(saved.details.name, 'Ayesha Khan');
      expect(saved.details.phoneNumber, '+923001234567');
      expect(saved.details.language, AppLanguage.english);
      expect(saved.device, same(testDevice));
      expect(
        await harness.store.hasProfile(harness.auth.currentUser!.id),
        isTrue,
      );
    });

    testWidgets('FR-53 a returning user signs in on their phone and reaches '
        'Home', (tester) async {
      final user = harness.auth.addAccount(
        email: testEmail,
        password: testPassword,
      );
      harness.backend.addProfile(user);
      await harness.confirmOnboardingHere(user.id);
      final app = AccountApp(tester, harness);
      final l10n = app.l10n;
      await app.start();

      await app.tapButton(l10n.signIn);
      await app.enter(l10n.emailLabel, testEmail);
      await app.enter(l10n.passwordLabel, testPassword);
      await app.tapButton(l10n.signIn);

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(harness.backend.saved, isEmpty);
    });

    testWidgets('FR-53 a user who signed in before starts where they left '
        'off, without the network', (tester) async {
      final user = harness.auth.addAccount(
        email: testEmail,
        password: testPassword,
      );
      harness.backend.addProfile(user);
      await harness.confirmOnboardingHere(user.id);
      await harness.service.signIn(email: testEmail, password: testPassword);
      harness.backend.failure = AccountFailure.noConnection;
      final app = AccountApp(tester, harness);
      await app.start();

      await app.restore();

      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('FR-53 E1 a wrong password and an unknown email get the same '
        'message, which does not say which was wrong', (tester) async {
      harness.auth.addAccount(email: testEmail, password: testPassword);
      final app = AccountApp(tester, harness);
      final l10n = app.l10n;
      await app.start();
      await app.tapButton(l10n.signIn);

      await app.enter(l10n.emailLabel, testEmail);
      await app.enter(l10n.passwordLabel, 'wrong-password');
      await app.tapButton(l10n.signIn);
      final wrongPassword = tester.widget<InlineError>(
        find.byType(InlineError),
      );

      await app.enter(l10n.emailLabel, 'someone.else@example.com');
      await app.enter(l10n.passwordLabel, testPassword);
      await app.tapButton(l10n.signIn);
      final unknownEmail = tester.widget<InlineError>(find.byType(InlineError));

      expect(find.byType(SignInScreen), findsOneWidget);
      expect(wrongPassword.message, l10n.errorWrongCredentials);
      expect(unknownEmail.message, wrongPassword.message);
    });

    testWidgets('FR-53 E2 a user who has not verified the email is asked to '
        'verify it first', (tester) async {
      harness.auth.addAccount(
        email: testEmail,
        password: testPassword,
        verified: false,
      );
      final app = AccountApp(tester, harness);
      final l10n = app.l10n;
      await app.start();
      await app.tapButton(l10n.signIn);

      await app.enter(l10n.emailLabel, testEmail);
      await app.enter(l10n.passwordLabel, testPassword);
      await app.tapButton(l10n.signIn);

      expect(find.byType(VerifyEmailScreen), findsOneWidget);
    });

    testWidgets('FR-53 E3 without internet the user is told to connect and '
        'try again', (tester) async {
      harness.auth.addAccount(email: testEmail, password: testPassword);
      final app = AccountApp(tester, harness);
      final l10n = app.l10n;
      await app.start();
      await app.tapButton(l10n.signIn);
      harness.auth.failNextRequest = AccountFailure.noConnection;

      await app.enter(l10n.emailLabel, testEmail);
      await app.enter(l10n.passwordLabel, testPassword);
      await app.tapButton(l10n.signIn);

      expect(find.byType(SignInScreen), findsOneWidget);
      expect(find.text(l10n.errorNoConnection), findsOneWidget);
    });

    testWidgets('FR-53 the account screens say what is wrong under each '
        'field, and send nothing until it is right', (tester) async {
      final app = AccountApp(tester, harness);
      final l10n = app.l10n;
      await app.start();
      await app.tapButton(l10n.createAccount);

      await app.tapButton(l10n.createAccount);
      expect(find.text(l10n.errorEmailMissing), findsOneWidget);
      expect(find.text(l10n.errorPasswordMissing), findsOneWidget);

      await app.enter(l10n.emailLabel, 'ayesha');
      await app.enter(l10n.passwordLabel, 'short');
      await app.tapButton(l10n.createAccount);
      expect(find.text(l10n.errorEmailInvalid), findsOneWidget);
      expect(
        find.text(
          l10n.errorPasswordTooShort(AppConstants.minimumPasswordLength),
        ),
        findsOneWidget,
      );
      expect(harness.auth.verificationLinksSent, 0);

      await app.enter(l10n.emailLabel, 'ayesha@example.com');
      expect(find.text(l10n.errorEmailInvalid), findsNothing);
    });

    testWidgets('UI-5 a failure message goes once the form is sent again '
        'with a field to correct', (tester) async {
      harness.auth.addAccount(email: testEmail, password: testPassword);
      final app = AccountApp(tester, harness);
      final l10n = app.l10n;
      await app.start();
      await app.tapButton(l10n.signIn);
      await app.enter(l10n.emailLabel, testEmail);
      await app.enter(l10n.passwordLabel, 'wrong-password');
      await app.tapButton(l10n.signIn);
      expect(find.text(l10n.errorWrongCredentials), findsOneWidget);

      await app.enter(l10n.emailLabel, 'ayesha');
      await app.tapButton(l10n.signIn);

      expect(find.text(l10n.errorEmailInvalid), findsOneWidget);
      expect(find.text(l10n.errorWrongCredentials), findsNothing);
    });

    testWidgets('FR-53 the email in use for another account is reported on '
        'sign up', (tester) async {
      harness.auth.addAccount(email: testEmail, password: testPassword);
      final app = AccountApp(tester, harness);
      final l10n = app.l10n;
      await app.start();
      await app.tapButton(l10n.createAccount);

      await app.enter(l10n.emailLabel, testEmail);
      await app.enter(l10n.passwordLabel, testPassword);
      await app.tapButton(l10n.createAccount);

      expect(find.byType(SignUpScreen), findsOneWidget);
      expect(find.text(l10n.errorEmailInUse), findsOneWidget);
    });

    testWidgets('SCR-06 the profile needs a name and an international phone '
        'number', (tester) async {
      harness.auth.addAccount(email: testEmail, password: testPassword);
      harness.auth.restoreSignIn(testEmail);
      final app = AccountApp(tester, harness);
      final l10n = app.l10n;
      await app.start();
      await app.restore();
      expect(find.byType(ProfileScreen), findsOneWidget);

      await app.tapButton(l10n.saveAndContinue);
      expect(find.text(l10n.errorNameMissing), findsOneWidget);
      expect(find.text(l10n.errorPhoneNumberMissing), findsOneWidget);

      await app.enter(l10n.fullNameLabel, 'Ayesha Khan');
      await app.enter(l10n.phoneNumberLabel, '0300 1234567');
      await app.tapButton(l10n.saveAndContinue);
      expect(find.text(l10n.errorPhoneNumberInvalid), findsOneWidget);
      expect(harness.backend.saved, isEmpty);
    });

    testWidgets('UC-01 2a the reset link is sent to the address entered', (
      tester,
    ) async {
      final app = AccountApp(tester, harness);
      final l10n = app.l10n;
      await app.start();
      await app.tapButton(l10n.signIn);

      await app.tapTextButton(l10n.forgotPassword);
      expect(find.byType(ResetPasswordScreen), findsOneWidget);
      expect(find.text(l10n.resetLinkSent), findsNothing);
      await app.enter(l10n.emailLabel, testEmail);
      await app.tapButton(l10n.sendResetLink);

      expect(harness.auth.passwordResets, [testEmail]);
      expect(find.text(l10n.resetLinkSent), findsOneWidget);

      await app.back();
      expect(find.byType(SignInScreen), findsOneWidget);
    });

    testWidgets('UC-01 E2 the verification link can be sent again', (
      tester,
    ) async {
      final app = AccountApp(tester, harness);
      final l10n = app.l10n;
      await app.start();
      await app.tapButton(l10n.createAccount);
      await app.enter(l10n.emailLabel, testEmail);
      await app.enter(l10n.passwordLabel, testPassword);
      await app.tapButton(l10n.createAccount);
      expect(find.text(l10n.verifyEmailNote), findsOneWidget);

      await app.tapButton(l10n.resendLink);

      expect(harness.auth.verificationLinksSent, 2);
      expect(find.text(l10n.verifyEmailResent), findsOneWidget);
    });

    testWidgets('UC-01 the back arrow on Verify your email and Profile signs '
        'out, back to Welcome', (tester) async {
      harness.auth.addAccount(email: testEmail, password: testPassword);
      harness.auth.addAccount(
        email: 'new.user@example.com',
        password: testPassword,
        verified: false,
      );
      final app = AccountApp(tester, harness);
      final l10n = app.l10n;

      for (final email in [testEmail, 'new.user@example.com']) {
        await app.start();
        await app.tapButton(l10n.signIn);
        await app.enter(l10n.emailLabel, email);
        await app.enter(l10n.passwordLabel, testPassword);
        await app.tapButton(l10n.signIn);
        expect(find.byType(WelcomeScreen), findsNothing);

        await app.back();

        expect(find.byType(WelcomeScreen), findsOneWidget, reason: email);
        expect(harness.auth.currentUser, isNull);
      }
    });

    testWidgets('FR-53 Sign up and Sign in lead to each other', (tester) async {
      final app = AccountApp(tester, harness);
      final l10n = app.l10n;
      await app.start();

      await app.tapButton(l10n.signIn);
      await app.tapPromptLink();
      expect(find.byType(SignUpScreen), findsOneWidget);

      await app.tapPromptLink();
      expect(find.byType(SignInScreen), findsOneWidget);
    });
  });

  group('Account and onboarding screens accessibility (UI-3, UI-6, UI-7)', () {
    testWidgets('UI-7 every screen from SCR-01 to SCR-08 meets the tap target, '
        'label and contrast guidelines', (tester) async {
      _usePhoneScreen(tester);
      final semantics = tester.ensureSemantics();
      final app = AccountApp(tester, harness);

      await app.visitEveryScreen(() async {
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      });

      semantics.dispose();
    });

    testWidgets(
      'UI-3 UI-7 every screen from SCR-01 to SCR-08 fits a small phone at '
      'twice the text size',
      (tester) async {
        tester.view
          ..physicalSize = const Size(720, 1280)
          ..devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final app = AccountApp(tester, harness);

        await app.visitEveryScreen(() async {
          expect(tester.takeException(), isNull);
        });
      },
    );

    testWidgets('UI-6 every screen from SCR-01 to SCR-08 works in Urdu, right '
        'to left', (tester) async {
      _usePhoneScreen(tester);
      final app = AccountApp(tester, harness, language: AppLanguage.urdu);
      var screens = 0;

      await app.visitEveryScreen(() async {
        final screen = tester.element(find.byType(Scaffold).last);
        expect(Directionality.of(screen), TextDirection.rtl);
        expect(tester.takeException(), isNull);
        screens++;
      });

      expect(screens, 8);
    });
  });
}
