import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/features/account/domain/account_stage.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';
import 'package:safetysystem/features/push/domain/push_registration.dart';
import 'package:safetysystem/features/push/push_providers.dart';

/// Keeps this phone registered for the signed-in user's pushes, and shows the
/// pushes that arrive while the app is on screen (SI-2, FR-22, CI-4).
///
/// The phone registers at start-up and at each sign-in, and each push ID it
/// gets goes to the backend while the user is signed in, new ones too.
/// Signing out unregisters it, so a phone no one is signed in on gets no
/// alerts.
class PushController extends Notifier<void> {
  @override
  void build() {
    final registration = ref.watch(pushRegistrationProvider);
    final pushIds = registration.pushIds.listen((pushId) {
      if (ref.read(accountProvider) == AccountStage.signedIn) {
        unawaited(registration.send(pushId));
      }
    });
    final foregroundPushes = ref
        .watch(pushMessagingProvider)
        .foregroundPushes
        .listen((data) => unawaited(ref.read(pushNotifierProvider).show(data)));
    ref
      ..listen(accountProvider, (previous, stage) {
        if (stage == AccountStage.signedIn) {
          unawaited(registration.register());
        } else if (previous == AccountStage.signedIn) {
          unawaited(registration.unregister());
        }
      })
      ..onDispose(() {
        unawaited(pushIds.cancel());
        unawaited(foregroundPushes.cancel());
      });
  }

  PushRegistration get _registration => ref.read(pushRegistrationProvider);

  /// At start-up: registers the phone when the user is signed in.
  Future<void> start() async {
    if (ref.read(accountProvider) == AccountStage.signedIn) {
      await _registration.register();
    }
  }
}

final pushProvider = NotifierProvider<PushController, void>(PushController.new);
