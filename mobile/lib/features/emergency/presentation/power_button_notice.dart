import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/l10n/language_controller.dart';
import 'package:safetysystem/core/platform/power_button.dart';

/// The power-button SOS notification in [l10n]'s language: the pattern that
/// starts SOS (FR-2, DECISIONS A5.9).
PowerButtonNotice powerButtonNoticeOf(AppLocalizations l10n) =>
    PowerButtonNotice(
      title: l10n.powerButtonNoticeTitle,
      text: l10n.powerButtonNoticeText(
        AppConstants.powerButtonSosPresses,
        AppConstants.powerButtonSosWindow.inSeconds,
      ),
      channelName: l10n.powerButtonChannelName,
      channelDescription: l10n.powerButtonChannelDescription,
    );

/// The notification in the app's language: the user's choice, else the
/// phone's (UI-6, D-023). It works without a screen, as power-button SOS
/// runs with the app closed.
final powerButtonNoticeProvider = Provider<PowerButtonNotice>((ref) {
  final language =
      ref.watch(languageProvider) ??
      AppLanguage.of(PlatformDispatcher.instance.locale);
  return powerButtonNoticeOf(lookupAppLocalizations(language.locale));
});
