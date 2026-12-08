import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/platform/phone_access.dart';
import 'package:safetysystem/core/routing/app_stage.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';
import 'package:safetysystem/features/emergency/domain/safety_check.dart';

import '../../support/account_stage.dart';

const _none = NoEmergency();

final _active = EmergencyActive(
  incident: Incident(
    id: 'i-1',
    trigger: IncidentTrigger.manual,
    startedAt: DateTime.utc(2026, 12, 7, 22, 31),
  ),
);

final _checkStartedAt = DateTime.utc(2026, 12, 7, 22, 31);

final _pending = SafetyCheckPending(
  check: SafetyCheck(
    id: 'check-1',
    reason: RiskEventReason.riskThreshold,
    occurredAt: _checkStartedAt,
  ),
  deadline: _checkStartedAt.add(const Duration(seconds: 60)),
);

void main() {
  group('AppStage (UC-01, UC-02, UC-07, FR-50, FR-55)', () {
    final missingMicrophone = {
      RequiredAccess.location: AccessStatus.granted,
      RequiredAccess.microphone: AccessStatus.denied,
    };

    test('UC-01 before signing in, the stage is the account stage', () {
      for (final check in [null, accessCheck()]) {
        expect(
          AppStage.of(AccountStage.signedOut, check, _none),
          AppStage.signedOut,
        );
        expect(
          AppStage.of(AccountStage.emailNotVerified, check, _none),
          AppStage.emailNotVerified,
        );
        expect(
          AppStage.of(AccountStage.profileMissing, check, _none),
          AppStage.profileMissing,
        );
      }
    });

    test('FR-55 a signed-in user waits for the first check of the phone', () {
      expect(
        AppStage.of(AccountStage.signedIn, null, _none),
        AppStage.checking,
      );
    });

    test('UC-01 5a FR-50 onboarding comes first after the first sign-in on '
        'this phone, even with every item on', () {
      expect(
        AppStage.of(
          AccountStage.signedIn,
          accessCheck(onboardingConfirmed: false),
          _none,
        ),
        AppStage.onboarding,
      );
      expect(
        AppStage.of(
          AccountStage.signedIn,
          accessCheck(onboardingConfirmed: false, statuses: missingMicrophone),
          _none,
        ),
        AppStage.onboarding,
      );
    });

    test('FR-55 after onboarding, an item that is off blocks the app', () {
      expect(
        AppStage.of(
          AccountStage.signedIn,
          accessCheck(statuses: missingMicrophone),
          _none,
        ),
        AppStage.blocked,
      );
      expect(
        AppStage.of(AccountStage.signedIn, accessCheck(), _none),
        AppStage.ready,
      );
    });

    test('FR-55 an emergency or a journey going on puts the block off', () {
      expect(
        AppStage.of(
          AccountStage.signedIn,
          accessCheck(statuses: missingMicrophone, safetyActivityRunning: true),
          _none,
        ),
        AppStage.ready,
      );
    });

    test('UC-02 USE-2 an emergency going on comes before every check of the '
        'phone', () {
      for (final check in [
        null,
        accessCheck(),
        accessCheck(onboardingConfirmed: false),
        accessCheck(statuses: missingMicrophone),
      ]) {
        expect(
          AppStage.of(AccountStage.signedIn, check, _active),
          AppStage.emergency,
        );
      }
    });

    test('FR-3 a quiet emergency, from the discreet SOS, leaves the user '
        'where they are until it is shown', () {
      final quiet = EmergencyActive(incident: _active.incident, quiet: true);
      final stages = {
        null: AppStage.checking,
        accessCheck(safetyActivityRunning: true): AppStage.ready,
        accessCheck(statuses: missingMicrophone, safetyActivityRunning: true):
            AppStage.ready,
        accessCheck(onboardingConfirmed: false): AppStage.onboarding,
      };

      for (final MapEntry(key: check, value: stage) in stages.entries) {
        expect(AppStage.of(AccountStage.signedIn, check, quiet), stage);
        expect(
          AppStage.of(AccountStage.signedIn, check, quiet.shown()),
          AppStage.emergency,
        );
      }
    });

    test('UC-07 FR-5 a safety check waiting for an answer comes before every '
        'check of the phone', () {
      for (final check in [
        null,
        accessCheck(),
        accessCheck(onboardingConfirmed: false),
        accessCheck(statuses: missingMicrophone),
      ]) {
        expect(
          AppStage.of(AccountStage.signedIn, check, _pending),
          AppStage.safetyCheck,
        );
      }
    });

    test('SEC-1 an emergency kept on the phone shows only once signed in', () {
      expect(
        AppStage.of(AccountStage.signedOut, null, _active),
        AppStage.signedOut,
      );
    });

    test(
      'SEC-1 a safety check kept on the phone shows only once signed in',
      () {
        expect(
          AppStage.of(AccountStage.signedOut, null, _pending),
          AppStage.signedOut,
        );
      },
    );
  });
}
