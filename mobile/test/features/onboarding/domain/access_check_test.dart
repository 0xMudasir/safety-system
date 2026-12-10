import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/platform/phone_access.dart';

import '../../../support/account_stage.dart';

void main() {
  group('AccessCheck (FR-50, FR-55)', () {
    final someMissing = {
      RequiredAccess.location: AccessStatus.granted,
      RequiredAccess.contacts: AccessStatus.denied,
      RequiredAccess.sms: AccessStatus.granted,
      RequiredAccess.microphone: AccessStatus.permanentlyDenied,
    };

    test('FR-50 counts the items done and lists the rest in SCR-07 order', () {
      final check = accessCheck(statuses: someMissing);

      expect(check.items, [
        RequiredAccess.location,
        RequiredAccess.contacts,
        RequiredAccess.sms,
        RequiredAccess.microphone,
      ]);
      expect(check.missing, [
        RequiredAccess.contacts,
        RequiredAccess.microphone,
      ]);
      expect(check.doneCount, 2);
      expect(check.allDone, isFalse);
      expect(accessCheck().allDone, isTrue);
    });

    test('FR-15 UC-06 E4 tells whether an item is turned off; one this '
        'phone doesn\'t have never is', () {
      final check = accessCheck(statuses: someMissing);

      expect(check.isOff(RequiredAccess.location), isFalse);
      expect(check.isOff(RequiredAccess.contacts), isTrue);
      expect(check.isOff(RequiredAccess.microphone), isTrue);
      expect(check.isOff(RequiredAccess.notifications), isFalse);
    });

    test('FR-55 a missing item blocks the app only after onboarding, and not '
        'while an emergency or a journey is going on', () {
      expect(accessCheck(statuses: someMissing).isBlocked, isTrue);
      expect(accessCheck().isBlocked, isFalse);
      expect(
        accessCheck(
          statuses: someMissing,
          onboardingConfirmed: false,
        ).isBlocked,
        isFalse,
      );
      expect(
        accessCheck(
          statuses: someMissing,
          safetyActivityRunning: true,
        ).isBlocked,
        isFalse,
      );
    });
  });
}
