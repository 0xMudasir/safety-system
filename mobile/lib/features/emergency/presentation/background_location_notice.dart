import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/l10n/app_texts.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/platform/ongoing_notice.dart';

/// The notification while the location is shared in the background, in
/// [l10n]'s language. It says nothing of an emergency, so anyone who sees
/// the phone learns as little as possible (FR-3, D-043).
OngoingNotice backgroundLocationNoticeOf(AppLocalizations l10n) =>
    OngoingNotice(
      title: l10n.backgroundNoticeTitle,
      text: l10n.backgroundNoticeText,
      channelName: l10n.backgroundChannelName,
      channelDescription: l10n.backgroundChannelDescription,
    );

/// The notification in the app's language (UI-6, D-023). It works without a
/// screen, as the emergency may go on with the app closed.
final backgroundLocationNoticeProvider = Provider<OngoingNotice>(
  (ref) => backgroundLocationNoticeOf(ref.watch(appTextsProvider)),
);
