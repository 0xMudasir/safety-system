import 'package:flutter_riverpod/misc.dart';
import 'package:safetysystem/core/platform/phone_access.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';
import 'package:safetysystem/features/onboarding/domain/access_check.dart';
import 'package:safetysystem/features/onboarding/presentation/access_controller.dart';

/// Starts the app with the user at [stage], as if they had got there.
Override accountAt(AccountStage stage) =>
    accountProvider.overrideWith(() => _AccountAt(stage));

/// Starts the app with the phone already checked as [check].
Override accessAt(AccessCheck check) =>
    accessProvider.overrideWith(() => _AccessAt(check));

/// A phone with every item in [statuses] (all of them, allowed, by default),
/// for a user who finished onboarding on it unless [onboardingConfirmed] says
/// otherwise.
AccessCheck accessCheck({
  Map<RequiredAccess, AccessStatus>? statuses,
  bool onboardingConfirmed = true,
  bool safetyActivityRunning = false,
}) => AccessCheck(
  statuses:
      statuses ??
      {
        for (final access in RequiredAccess.values)
          access: AccessStatus.granted,
      },
  onboardingConfirmed: onboardingConfirmed,
  safetyActivityRunning: safetyActivityRunning,
);

final class _AccountAt extends AccountController {
  _AccountAt(this._stage);

  final AccountStage _stage;

  @override
  AccountStage build() => _stage;
}

final class _AccessAt extends AccessController {
  _AccessAt(this._check);

  final AccessCheck _check;

  @override
  AccessCheck build() => _check;
}
