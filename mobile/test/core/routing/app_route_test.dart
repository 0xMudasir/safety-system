import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/routing/app_route.dart';
import 'package:safetysystem/core/routing/app_stage.dart';

void main() {
  group('redirectFor (FR-53, FR-55, UC-01, SEC-1)', () {
    test('UC-01 FR-50 FR-55 each stage starts on its own screen', () {
      expect(AppRoute.startOf(AppStage.signedOut), AppRoute.welcome);
      expect(AppRoute.startOf(AppStage.emailNotVerified), AppRoute.verifyEmail);
      expect(AppRoute.startOf(AppStage.profileMissing), AppRoute.profile);
      expect(AppRoute.startOf(AppStage.onboarding), AppRoute.beforeYouStart);
      expect(AppRoute.startOf(AppStage.blocked), AppRoute.appBlocked);
      expect(AppRoute.startOf(AppStage.ready), AppRoute.home);
    });

    test('SEC-1 a screen of another stage is never shown', () {
      for (final stage in AppStage.values) {
        if (stage == AppStage.checking) {
          continue;
        }
        for (final route in AppRoute.values) {
          final redirect = redirectFor(stage, route.path);
          if (route.stage == null || route.stage == stage) {
            expect(redirect, isNull, reason: '${route.name} at ${stage.name}');
          } else {
            expect(
              redirect,
              AppRoute.startOf(stage)!.path,
              reason: '${route.name} at ${stage.name}',
            );
          }
        }
      }
    });

    test('FR-55 while the phone is being checked, the user stays where they '
        'are', () {
      expect(AppRoute.startOf(AppStage.checking), isNull);
      for (final route in AppRoute.values) {
        expect(redirectFor(AppStage.checking, route.path), isNull);
      }
    });

    test(
      'FR-53 the screens before the profile are for the signed-out user',
      () {
        for (final route in [
          AppRoute.welcome,
          AppRoute.signUp,
          AppRoute.signIn,
          AppRoute.resetPassword,
        ]) {
          expect(route.stage, AppStage.signedOut, reason: route.name);
        }
        expect(AppRoute.verifyEmail.stage, AppStage.emailNotVerified);
        expect(AppRoute.profile.stage, AppStage.profileMissing);
        expect(AppRoute.beforeYouStart.stage, AppStage.onboarding);
        expect(AppRoute.appBlocked.stage, AppStage.blocked);
        expect(AppRoute.home.stage, AppStage.ready);
      },
    );

    test('FR-52 BR-10 the trusted contact screens are for the ready user', () {
      for (final route in [
        AppRoute.trustedContacts,
        AppRoute.addContact,
        AppRoute.contactDetails,
        AppRoute.invitations,
      ]) {
        expect(route.stage, AppStage.ready, reason: route.name);
      }
    });

    test(
      'BR-10 SCR-18 names its contact in a query, so the stage check applies',
      () {
        final location = Uri.parse(AppRoute.contactDetailsOf('c-1'));

        expect(location.path, AppRoute.contactDetails.path);
        expect(location.queryParameters, {AppRoute.contactIdParameter: 'c-1'});
        expect(
          redirectFor(AppStage.signedOut, location.path),
          AppRoute.welcome.path,
        );
      },
    );

    test('SRS 4.5 an unknown path is left to the router', () {
      expect(AppRoute.at('/nowhere'), isNull);
      expect(redirectFor(AppStage.signedOut, '/nowhere'), isNull);
    });
  });
}
