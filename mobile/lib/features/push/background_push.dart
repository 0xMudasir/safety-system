import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/core/platform/local_notifications.dart';
import 'package:safetysystem/core/platform/push_messaging.dart';
import 'package:safetysystem/features/push/domain/push_notifier.dart';
import 'package:safetysystem/features/push/presentation/push_notice_texts.dart';

/// Shows a push that arrives while the app is in the background or closed
/// (FR-22). The push service runs it on its own, without the app's screens,
/// so it builds what it needs itself.
@pragma('vm:entry-point')
Future<void> showBackgroundPush(RemoteMessage message) => PushNotifier(
  notifications: PluginLocalNotifications(),
  texts: LocalizedPushNoticeTexts.phoneLanguage(),
  logger: const DeveloperAppLogger(),
).show(pushDataOf(message));
