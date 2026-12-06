import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/features/account/account_providers.dart';
import 'package:safetysystem/features/account/auth_providers.dart';
import 'package:safetysystem/features/push/domain/push_notifier.dart';
import 'package:safetysystem/features/push/domain/push_registration.dart';
import 'package:safetysystem/features/push/presentation/push_notice_texts.dart';

final pushRegistrationProvider = Provider<PushRegistration>(
  (ref) => PushRegistration(
    messaging: ref.watch(pushMessagingProvider),
    devices: ref.watch(deviceRegistrationProvider),
    auth: ref.watch(authServiceProvider),
    logger: ref.watch(appLoggerProvider),
  ),
);

/// Shows the pushes that arrive while the app is on screen. The background
/// handler builds its own (`showBackgroundPush`).
final pushNotifierProvider = Provider<PushNotifier>(
  (ref) => PushNotifier(
    notifications: ref.watch(localNotificationsProvider),
    texts: LocalizedPushNoticeTexts.phoneLanguage(),
    logger: ref.watch(appLoggerProvider),
  ),
);
