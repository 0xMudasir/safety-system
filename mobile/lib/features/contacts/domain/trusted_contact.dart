import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';

/// One of the user's trusted contacts (SRS 4.4 TrustedContact, FR-52).
final class TrustedContact {
  const TrustedContact({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.status,
    required this.sosSharing,
    required this.voiceAuthorized,
    this.inviteCode,
  });

  /// Made on the phone (BR-13).
  final String id;
  final String name;

  /// E.164 (CLAUDE.md §4.13).
  final String phoneNumber;
  final ContactStatus status;

  /// Gets the user's alerts and location in an emergency (BR-6, BR-7).
  final bool sosSharing;

  /// May join the user's SOS voice (FR-30, BR-9).
  final bool voiceAuthorized;

  /// The code in the SMS invite, kept while the invite is open, so a resend
  /// needs no connection (DECISIONS A5.10, D-014).
  final String? inviteCode;

  /// Only an active contact gets anything from the user (BR-18).
  bool get isActive => status == ContactStatus.active;

  TrustedContact copyWith({
    ContactStatus? status,
    bool? sosSharing,
    bool? voiceAuthorized,
    String? Function()? inviteCode,
  }) => TrustedContact(
    id: id,
    name: name,
    phoneNumber: phoneNumber,
    status: status ?? this.status,
    sosSharing: sosSharing ?? this.sosSharing,
    voiceAuthorized: voiceAuthorized ?? this.voiceAuthorized,
    inviteCode: inviteCode == null ? this.inviteCode : inviteCode(),
  );

  @override
  bool operator ==(Object other) =>
      other is TrustedContact &&
      other.id == id &&
      other.name == name &&
      other.phoneNumber == phoneNumber &&
      other.status == status &&
      other.sosSharing == sosSharing &&
      other.voiceAuthorized == voiceAuthorized &&
      other.inviteCode == inviteCode;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    phoneNumber,
    status,
    sosSharing,
    voiceAuthorized,
    inviteCode,
  );
}

/// The signed-in user, as an invite needs them: the SMS carries their name in
/// their language (CLAUDE.md §4.16), and their own number can't be added
/// (FR-52).
final class ContactOwner {
  const ContactOwner({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.language,
  });

  final String id;
  final String name;

  /// E.164.
  final String phoneNumber;
  final AppLanguage language;
}

/// What became of an SMS invite (FR-52, CI-6).
enum InviteOutcome {
  /// The SMS went; the contact shows as pending until they accept.
  sent,

  /// The SMS could not go, or the user closed it unsent on iOS, or the phone
  /// was offline. The contact shows "Invite not sent" with Resend (UC-13 E2).
  notSent,

  /// Nothing to send: the contact has accepted meanwhile.
  accepted,
}
