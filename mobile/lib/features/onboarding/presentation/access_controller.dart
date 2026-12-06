import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/platform/phone_access.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';
import 'package:safetysystem/features/onboarding/domain/access_check.dart';
import 'package:safetysystem/features/onboarding/domain/onboarding_service.dart';
import 'package:safetysystem/features/onboarding/onboarding_providers.dart';

/// The signed-in user's [AccessCheck], or null before the first check. The
/// check runs again when the user signs in, comes back to the app, or starts
/// or ends an emergency or a journey, so the app is blocked as soon as an item
/// is off, and unblocked once it is back (FR-55, UC-14 E1).
class AccessController extends Notifier<AccessCheck?> {
  /// Only the latest check counts, so an older one finishing late, or one for
  /// a user who has since signed out, changes nothing.
  var _checks = 0;
  StreamSubscription<void>? _safetyActivity;

  @override
  AccessCheck? build() {
    final resumed = ref
        .watch(appForegroundProvider)
        .resumed
        .listen((_) => unawaited(refresh()));
    ref
      ..listen(
        accountProvider,
        (_, stage) =>
            stage == AccountStage.signedIn ? unawaited(refresh()) : _forget(),
      )
      ..onDispose(() {
        unawaited(resumed.cancel());
        unawaited(_safetyActivity?.cancel());
      });
    return null;
  }

  OnboardingService get _service => ref.read(onboardingServiceProvider);

  /// Checks the phone again; does nothing while no one is signed in. The app's
  /// start-up awaits it, so the first screen is the right one.
  Future<void> refresh() async {
    if (ref.read(accountProvider) != AccountStage.signedIn) {
      return;
    }
    final check = ++_checks;
    _safetyActivity ??= _service.safetyActivityChanges().listen(
      (_) => unawaited(refresh()),
    );
    final result = await _service.check();
    if (check == _checks) {
      state = result;
    }
  }

  /// "Allow" or "Turn off" on SCR-07. Returns whether [access] is done now.
  Future<bool> allow(RequiredAccess access) async {
    final status = await _service.allow(access);
    await refresh();
    return status == AccessStatus.granted;
  }

  /// "Open phone settings" on SCR-08.
  Future<void> openSettings(RequiredAccess access) =>
      _service.openSettings(access);

  /// Continue on SCR-07. Throws a `QueueSaveFailure` when the confirmation
  /// can't be kept for the backend (FR-44).
  Future<void> confirm() async {
    await _service.confirm();
    await refresh();
  }

  void _forget() {
    _checks++;
    unawaited(_safetyActivity?.cancel());
    _safetyActivity = null;
    state = null;
  }
}

final accessProvider = NotifierProvider<AccessController, AccessCheck?>(
  AccessController.new,
);
