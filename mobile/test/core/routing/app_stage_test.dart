import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/platform/phone_access.dart';
import 'package:safetysystem/core/routing/app_stage.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';

import '../../support/account_stage.dart';

void main() {
  group('AppStage (UC-01, FR-50, FR-55)', () {
    final missingMicrophone = {
      RequiredAccess.location: AccessStatus.granted,
      RequiredAccess.microphone: AccessStatus.denied,
    };

    test('UC-01 before signing in, the stage is the account stage', () {
      for (final check in [null, accessCheck()]) {
        expect(AppStage.of(AccountStage.signedOut, check), AppStage.signedOut);
        expect(
          AppStage.of(AccountStage.emailNotVerified, check),
          AppStage.emailNotVerified,
        );
        expect(
          AppStage.of(AccountStage.profileMissing, check),
          AppStage.profileMissing,
        );
      }
    });

    test('FR-55 a signed-in user waits for the first check of the phone', () {
      expect(AppStage.of(AccountStage.signedIn, null), AppStage.checking);
    });

    test('UC-01 5a FR-50 onboarding comes first after the first sign-in on '
        'this phone, even with every item on', () {
      expect(
        AppStage.of(
          AccountStage.signedIn,
          accessCheck(onboardingConfirmed: false),
        ),
        AppStage.onboarding,
      );
      expect(
        AppStage.of(
          AccountStage.signedIn,
          accessCheck(onboardingConfirmed: false, statuses: missingMicrophone),
        ),
        AppStage.onboarding,
      );
    });

    test('FR-55 after onboarding, an item that is off blocks the app', () {
      expect(
        AppStage.of(
          AccountStage.signedIn,
          accessCheck(statuses: missingMicrophone),
        ),
        AppStage.blocked,
      );
      expect(AppStage.of(AccountStage.signedIn, accessCheck()), AppStage.ready);
    });

    test('FR-55 an emergency or a journey going on puts the block off', () {
      expect(
        AppStage.of(
          AccountStage.signedIn,
          accessCheck(statuses: missingMicrophone, safetyActivityRunning: true),
        ),
        AppStage.ready,
      );
    });
  });
}
