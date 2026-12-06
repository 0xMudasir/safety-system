import 'package:flutter/widgets.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/platform/phone_access.dart';

/// How SCR-07 and SCR-08 show each item (FR-50, FR-55).
extension AccessTexts on RequiredAccess {
  IconData get icon => switch (this) {
    RequiredAccess.location => TablerIcons.map_pin,
    RequiredAccess.contacts => TablerIcons.address_book,
    RequiredAccess.sms => TablerIcons.message,
    RequiredAccess.notifications => TablerIcons.bell,
    RequiredAccess.microphone => TablerIcons.microphone,
    RequiredAccess.batteryOptimization => TablerIcons.battery_2,
    RequiredAccess.pauseAppActivity => TablerIcons.player_pause,
  };

  String title(AppLocalizations l10n) => switch (this) {
    RequiredAccess.location => l10n.accessLocation,
    RequiredAccess.contacts => l10n.accessContacts,
    RequiredAccess.sms => l10n.accessSms,
    RequiredAccess.notifications => l10n.accessNotifications,
    RequiredAccess.microphone => l10n.accessMicrophone,
    RequiredAccess.batteryOptimization => l10n.accessBatteryOptimization,
    RequiredAccess.pauseAppActivity => l10n.accessPauseAppActivity,
  };

  /// Each request explains why the app needs the item (FR-50).
  String purpose(AppLocalizations l10n) => switch (this) {
    RequiredAccess.location => l10n.accessLocationPurpose,
    RequiredAccess.contacts => l10n.accessContactsPurpose,
    RequiredAccess.sms => l10n.accessSmsPurpose,
    RequiredAccess.notifications => l10n.accessNotificationsPurpose,
    RequiredAccess.microphone => l10n.accessMicrophonePurpose,
    RequiredAccess.batteryOptimization => l10n.accessBatteryOptimizationPurpose,
    RequiredAccess.pauseAppActivity => l10n.accessPauseAppActivityPurpose,
  };

  /// After a refusal: what stops working, and what to do (FR-55, USE-6).
  String refusal(AppLocalizations l10n) {
    final withoutIt = switch (this) {
      RequiredAccess.location => l10n.accessLocationNeeded,
      RequiredAccess.contacts => l10n.accessContactsNeeded,
      RequiredAccess.sms => l10n.accessSmsNeeded,
      RequiredAccess.notifications => l10n.accessNotificationsNeeded,
      RequiredAccess.microphone => l10n.accessMicrophoneNeeded,
      RequiredAccess.batteryOptimization =>
        l10n.accessBatteryOptimizationNeeded,
      RequiredAccess.pauseAppActivity => l10n.accessPauseAppActivityNeeded,
    };
    return l10n.twoSentences(withoutIt, l10n.accessRetry(actionLabel(l10n)));
  }

  /// SCR-08's heading.
  String offHeading(AppLocalizations l10n) => switch (this) {
    RequiredAccess.location => l10n.accessLocationOff,
    RequiredAccess.contacts => l10n.accessContactsOff,
    RequiredAccess.sms => l10n.accessSmsOff,
    RequiredAccess.notifications => l10n.accessNotificationsOff,
    RequiredAccess.microphone => l10n.accessMicrophoneOff,
    RequiredAccess.batteryOptimization => l10n.accessBatteryOptimizationOn,
    RequiredAccess.pauseAppActivity => l10n.accessPauseAppActivityOn,
  };

  /// "Allow" for a permission, "Turn off" for a setting (SCR-07).
  String actionLabel(AppLocalizations l10n) =>
      isSetting ? l10n.turnOffSetting : l10n.allowAccess;
}
