import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/platform/phone_contacts.dart';
import 'package:safetysystem/core/widgets/status_chip.dart';
import 'package:safetysystem/features/contacts/domain/contact_failure.dart';
import 'package:safetysystem/features/contacts/domain/trusted_contact.dart';

/// The message for [failure], which says what to do next (SRS 4.6).
String contactFailureMessage(AppLocalizations l10n, ContactFailure failure) =>
    switch (failure) {
      ContactFailure.noPhoneNumber => l10n.errorContactNoPhoneNumber,
      ContactFailure.ownNumber => l10n.errorContactOwnNumber,
      ContactFailure.alreadyAdded => l10n.errorContactAlreadyAdded,
      ContactFailure.noConnection => l10n.errorNoConnection,
      ContactFailure.invalidCode => l10n.errorInviteCodeInvalid(
        AppConstants.inviteCodeLength,
      ),
      ContactFailure.unknownInvite => l10n.errorInviteUnknown,
      ContactFailure.ownInvite => l10n.errorInviteOwn,
      ContactFailure.inviteUsed => l10n.errorInviteUsed,
      ContactFailure.unexpected => l10n.errorUnexpected,
    };

/// The note on SCR-16 after an invite to [name], or null when there is
/// nothing to say (FR-52, UC-13 E2).
String? inviteOutcomeMessage(
  AppLocalizations l10n,
  InviteOutcome outcome,
  String name,
) => switch (outcome) {
  InviteOutcome.sent => l10n.inviteSentNote(name),
  InviteOutcome.notSent => l10n.inviteNotSentNote(name),
  InviteOutcome.accepted => null,
};

/// The line under a contact's name on SCR-16: what an active contact gets, or
/// where a pending invite stands (SRS 4.5, Fig. 5.16).
String contactDetailLine(AppLocalizations l10n, TrustedContact contact) =>
    switch (contact.status) {
      ContactStatus.active => l10n.contactSummary(
        contact.sosSharing ? l10n.contactAlertsOn : l10n.contactAlertsOff,
        contact.voiceAuthorized ? l10n.contactVoiceOn : l10n.contactVoiceOff,
      ),
      ContactStatus.invitePending => l10n.contactInviteSent,
      ContactStatus.inviteFailed => l10n.contactInviteNotSent,
    };

/// A contact's status chip: Active or Pending (BR-18).
StatusChip contactStatusChip(AppLocalizations l10n, TrustedContact contact) =>
    contact.isActive
    ? StatusChip(
        icon: TablerIcons.check,
        label: l10n.contactActive,
        tone: StatusTone.positive,
      )
    : StatusChip(icon: TablerIcons.clock, label: l10n.contactPending);

/// How SCR-17 names a phone contact: by name, or by number when the phone
/// has no name for them.
String phoneContactTitle(PhoneContact contact) {
  final name = contact.name.trim();
  return name.isEmpty ? contact.phoneNumber : name;
}
