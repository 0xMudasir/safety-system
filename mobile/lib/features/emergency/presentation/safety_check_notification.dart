import 'dart:ui';

import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/platform/local_notifications.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/domain/safety_check.dart';
import 'package:safetysystem/features/emergency/domain/safety_check_sources.dart';
import 'package:safetysystem/features/emergency/presentation/safety_check_reason.dart';

/// [SafetyCheckNotice] as a notification on the "Safety checks" channel, in
/// the phone's language like the rest of the app (D-023). Tapping it opens
/// the app, which shows SCR-12 while the check waits.
final class SafetyCheckNotification implements SafetyCheckNotice {
  // TODO(P2): follow the language chosen on SCR-30 once the choice is kept.
  SafetyCheckNotification(this._notifications, [AppLocalizations? l10n])
    : _l10n =
          l10n ??
          lookupAppLocalizations(
            AppLanguage.of(PlatformDispatcher.instance.locale).locale,
          );

  final LocalNotifications _notifications;
  final AppLocalizations _l10n;

  @override
  Future<void> show(SafetyCheckPending pending) => _notifications.show(
    AppNotification(
      id: notificationIdFor(pending.check.id),
      channel: NotificationChannel.safetyChecks,
      channelName: _l10n.safetyCheckChannelName,
      channelDescription: _l10n.safetyCheckChannelDescription,
      title: _l10n.safetyCheckTitle,
      body: _l10n.safetyCheckNotificationBody(
        safetyCheckReasonOf(pending.check.reason, _l10n),
      ),
    ),
  );

  @override
  Future<void> clear(SafetyCheck check) =>
      _notifications.cancel(notificationIdFor(check.id));
}
