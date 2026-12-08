import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/routing/app_route.dart';
import 'package:safetysystem/core/routing/app_router.dart';
import 'package:safetysystem/core/routing/app_stage.dart';
import 'package:safetysystem/features/push/domain/received_push.dart';

/// Opens SCR-20 for the emergency a notification or a push is about (FR-22,
/// FR-24): when the user taps "needs help" or "is safe", the tap that
/// started the app included, and when an emergency alert arrives while the
/// app is on screen.
///
/// Only from the main screens: during the user's own emergency, safety check
/// or onboarding, the notification stays for later.
class AlertOpener extends Notifier<void> {
  @override
  void build() {
    final taps = ref.watch(localNotificationsProvider).taps.listen(_open);
    final pushes = ref.watch(pushMessagingProvider).foregroundPushes.listen((
      data,
    ) {
      final push = ReceivedPush.of(data);
      if (push != null && push.event == PushEvent.emergencyAlert) {
        _open(push.incidentId);
      }
    });
    ref.onDispose(() {
      unawaited(taps.cancel());
      unawaited(pushes.cancel());
    });
  }

  /// At start-up, once the first screen is drawn: opens SCR-20 when a tap
  /// on its notification started the app.
  Future<void> start() async {
    final incidentId = await ref.read(localNotificationsProvider).launchTap();
    if (incidentId != null) {
      await WidgetsBinding.instance.endOfFrame;
      _open(incidentId);
    }
  }

  void _open(String incidentId) {
    if (ref.read(appStageProvider) != AppStage.ready) {
      return;
    }
    final router = ref.read(routerProvider);
    final location = AppRoute.emergencyAlertOf(incidentId);
    if (router.state.uri.toString() != location) {
      unawaited(router.push<void>(location));
    }
  }
}

final alertOpenerProvider = NotifierProvider<AlertOpener, void>(
  AlertOpener.new,
);
