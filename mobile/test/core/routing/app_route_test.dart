import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/routing/app_route.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';

void main() {
  group('redirectFor (FR-53, UC-01, SEC-1)', () {
    test('UC-01 each stage starts on its own screen', () {
      expect(AppRoute.startOf(AccountStage.signedOut), AppRoute.welcome);
      expect(
        AppRoute.startOf(AccountStage.emailNotVerified),
        AppRoute.verifyEmail,
      );
      expect(AppRoute.startOf(AccountStage.profileMissing), AppRoute.profile);
      expect(AppRoute.startOf(AccountStage.signedIn), AppRoute.home);
    });

    test('SEC-1 a screen of another stage is never shown', () {
      for (final stage in AccountStage.values) {
        for (final route in AppRoute.values) {
          final redirect = redirectFor(stage, route.path);
          if (route.stage == null || route.stage == stage) {
            expect(redirect, isNull, reason: '${route.name} at ${stage.name}');
          } else {
            expect(
              redirect,
              AppRoute.startOf(stage).path,
              reason: '${route.name} at ${stage.name}',
            );
          }
        }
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
          expect(route.stage, AccountStage.signedOut, reason: route.name);
        }
        expect(AppRoute.verifyEmail.stage, AccountStage.emailNotVerified);
        expect(AppRoute.profile.stage, AccountStage.profileMissing);
        expect(AppRoute.home.stage, AccountStage.signedIn);
      },
    );

    test('SRS 4.5 an unknown path is left to the router', () {
      expect(AppRoute.at('/nowhere'), isNull);
      expect(redirectFor(AccountStage.signedOut, '/nowhere'), isNull);
    });
  });
}
