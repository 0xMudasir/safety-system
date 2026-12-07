import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/ids/id_generator.dart';
import 'package:safetysystem/core/platform/phone_contacts.dart';
import 'package:safetysystem/core/platform/sms_sender.dart';
import 'package:safetysystem/core/time/clock.dart';
import 'package:safetysystem/features/account/domain/auth_service.dart';
import 'package:safetysystem/features/contacts/domain/contact_failure.dart';
import 'package:safetysystem/features/contacts/domain/contact_fields.dart';
import 'package:safetysystem/features/contacts/domain/contacts_sources.dart';
import 'package:safetysystem/features/contacts/domain/trusted_contact.dart';

/// The user's trusted contacts: adding one with an SMS invite, resending it,
/// changing what a contact gets, and removing one (FR-52, UC-13). Used only
/// while a user is signed in.
final class ContactsService {
  ContactsService({
    required this._auth,
    required this._local,
    required this._backend,
    required this._sync,
    required this._sms,
    required this._texts,
    required this._ids,
    required this._clock,
  });

  final AuthService _auth;
  final LocalContacts _local;
  final ContactsBackend _backend;
  final ContactsSync _sync;
  final SmsSender _sms;
  final InviteTexts _texts;
  final IdGenerator _ids;
  final Clock _clock;

  String get _userId =>
      _auth.currentUser?.id ??
      (throw StateError('Contacts are used only while signed in.'));

  Future<List<TrustedContact>> contacts() => _local.all(_userId);

  Future<TrustedContact?> find(String contactId) =>
      _local.find(_userId, contactId);

  /// Takes the statuses from the backend, so a contact who accepted shows as
  /// active (BR-18). The phone's own settings stay as they are. Contacts the
  /// phone doesn't have, such as after reinstalling, are added, unless their
  /// removal is still waiting to be sent. Offline, nothing changes.
  Future<void> refresh() async {
    final userId = _userId;
    final List<TrustedContact> remote;
    try {
      remote = await _backend.list();
    } on ContactFailure {
      // The list stays as the phone has it; the backend layer logged
      // anything other than being offline.
      return;
    }
    final now = _clock.now();
    for (final contact in remote) {
      final mine = await _local.find(userId, contact.id);
      if (mine == null) {
        if (!await _sync.isWaiting(contact.id)) {
          await _local.save(userId, contact, invitedAt: now);
        }
      } else if (contact.isActive && !mine.isActive) {
        await _local.save(
          userId,
          mine.copyWith(status: ContactStatus.active, inviteCode: () => null),
          invitedAt: now,
        );
      }
    }
  }

  /// "Send SMS invite" on SCR-17: checks the entry, adds the contact on the
  /// backend for its invite code, and sends the invite by SMS (UC-13 steps
  /// 4–5). Offline, the contact is kept and queued, and the invite waits for
  /// Resend (4a, E2). Throws a [ContactFailure] for an entry that can't be
  /// added (E1).
  Future<InviteOutcome> add(PhoneContact picked) async {
    final owner = await _owner();
    final phoneNumber =
        internationalNumberOf(
          picked.phoneNumber,
          ownPhoneNumber: owner.phoneNumber,
        ) ??
        (throw ContactFailure.noPhoneNumber);
    if (phoneNumber == owner.phoneNumber) {
      throw ContactFailure.ownNumber;
    }
    final existing = await _local.all(owner.id);
    if (existing.any((contact) => contact.phoneNumber == phoneNumber)) {
      throw ContactFailure.alreadyAdded;
    }
    final contact = TrustedContact(
      id: _ids.newId(),
      name: contactNameOf(picked.name, phoneNumber: phoneNumber),
      phoneNumber: phoneNumber,
      status: ContactStatus.inviteFailed,
      sosSharing: AppConstants.newContactSosSharing,
      voiceAuthorized: AppConstants.newContactVoiceAuthorized,
    );
    try {
      return await _invite(owner, contact);
    } on ContactFailure catch (failure) {
      if (failure != ContactFailure.noConnection) {
        rethrow;
      }
    }
    await _sync.put(contact);
    await _local.save(owner.id, contact, invitedAt: _clock.now());
    return InviteOutcome.notSent;
  }

  /// "Resend" on SCR-16 (UC-13 E2). The kept code goes again, which needs no
  /// connection; a contact added offline gets its code from the backend
  /// first, and throws [ContactFailure.noConnection] while still offline.
  Future<InviteOutcome> resend(String contactId) async {
    final owner = await _owner();
    final contact = await _existing(owner.id, contactId);
    if (contact.isActive) {
      return InviteOutcome.accepted;
    }
    final inviteCode = contact.inviteCode;
    return inviteCode == null
        ? _invite(owner, contact)
        : _sendInvite(owner, contact, inviteCode);
  }

  /// The SOS alerts switch on SCR-18 (BR-7).
  Future<void> setSosSharing(String contactId, {required bool on}) =>
      _change(contactId, (contact) => contact.copyWith(sosSharing: on));

  /// The SOS voice switch on SCR-18 (FR-30).
  Future<void> setVoiceAuthorized(String contactId, {required bool on}) =>
      _change(contactId, (contact) => contact.copyWith(voiceAuthorized: on));

  /// "Remove contact" on SCR-18 (UC-13 2b). Queued first, so a removal never
  /// stays on the phone only.
  Future<void> remove(String contactId) async {
    final userId = _userId;
    await _sync.remove(contactId);
    await _local.remove(userId, contactId);
  }

  /// Gets the invite code from the backend (API-07), then sends the SMS.
  Future<InviteOutcome> _invite(
    ContactOwner owner,
    TrustedContact contact,
  ) async {
    final stored = await _backend.put(contact);
    final inviteCode = stored.inviteCode;
    if (inviteCode == null) {
      await _local.save(
        owner.id,
        contact.copyWith(status: stored.status),
        invitedAt: _clock.now(),
      );
      return InviteOutcome.accepted;
    }
    return _sendInvite(owner, contact, inviteCode);
  }

  /// Kept as not sent until the SMS has gone, so a stop in between never
  /// shows an invite as sent.
  Future<InviteOutcome> _sendInvite(
    ContactOwner owner,
    TrustedContact contact,
    String inviteCode,
  ) async {
    final unsent = contact.copyWith(
      status: ContactStatus.inviteFailed,
      inviteCode: () => inviteCode,
    );
    await _local.save(owner.id, unsent, invitedAt: _clock.now());
    final outcome = await _sms.send(
      phoneNumber: contact.phoneNumber,
      text: _texts.invite(
        language: owner.language,
        ownerName: owner.name,
        inviteCode: inviteCode,
      ),
    );
    if (outcome != SmsOutcome.sent) {
      return InviteOutcome.notSent;
    }
    await _local.save(
      owner.id,
      unsent.copyWith(status: ContactStatus.invitePending),
      invitedAt: _clock.now(),
    );
    return InviteOutcome.sent;
  }

  /// Queued first: should the app stop in between, the phone shows the old
  /// setting, and changing it again sends the same request (BR-13).
  Future<void> _change(
    String contactId,
    TrustedContact Function(TrustedContact contact) change,
  ) async {
    final userId = _userId;
    final changed = change(await _existing(userId, contactId));
    await _sync.put(changed);
    await _local.save(userId, changed, invitedAt: _clock.now());
  }

  Future<ContactOwner> _owner() async =>
      await _local.owner(_userId) ??
      (throw StateError('Contacts are used only after the profile is saved.'));

  Future<TrustedContact> _existing(String userId, String contactId) async =>
      await _local.find(userId, contactId) ??
      (throw StateError('The contact is not on this phone.'));
}

/// The invited person's side: seeing whose invite a code is, and accepting it
/// (FR-52, UC-13 step 6, BR-18).
final class InvitationService {
  const InvitationService(this._backend);

  final InvitationsBackend _backend;

  /// The inviter's name. Throws a [ContactFailure].
  Future<String> preview(String typedCode) async =>
      _backend.preview(inviteCodeOf(typedCode));

  /// Makes the user the inviter's active contact; returns the inviter's name.
  /// Throws a [ContactFailure].
  Future<String> accept(String typedCode) async =>
      _backend.accept(inviteCodeOf(typedCode));
}
