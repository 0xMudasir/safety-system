import 'dart:ui';

import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/features/push/domain/push_notifier.dart';
import 'package:safetysystem/features/push/domain/received_push.dart';

/// [PushNoticeTexts] from the app's translations (UI-6).
final class LocalizedPushNoticeTexts implements PushNoticeTexts {
  const LocalizedPushNoticeTexts(this._l10n);

  /// The texts in the phone's language, which the app shows until the user
  /// chooses one (D-023). They work without a screen, so also in the
  /// background handler.
  // TODO(P2): follow the language chosen on SCR-30 once the choice is kept.
  factory LocalizedPushNoticeTexts.phoneLanguage() => LocalizedPushNoticeTexts(
    lookupAppLocalizations(
      AppLanguage.of(PlatformDispatcher.instance.locale).locale,
    ),
  );

  final AppLocalizations _l10n;

  @override
  String get channelName => _l10n.pushChannelName;

  @override
  String get channelDescription => _l10n.pushChannelDescription;

  @override
  String title(ReceivedPush push) => switch (push.event) {
    PushEvent.emergencyAlert => _l10n.pushEmergencyTitle(push.ownerName),
    PushEvent.userSafe => _l10n.pushSafeTitle(push.ownerName),
  };

  @override
  String body(ReceivedPush push) => switch (push.event) {
    PushEvent.emergencyAlert => _l10n.pushEmergencyBody,
    PushEvent.userSafe => _l10n.pushSafeBody,
  };
}
