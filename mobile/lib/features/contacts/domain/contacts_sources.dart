import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/features/contacts/domain/trusted_contact.dart';

/// The user's trusted contacts kept on the phone (SRS 4.4 TrustedContact), so
/// emergencies reach them offline too (FR-23).
abstract interface class LocalContacts {
  /// The signed-in user's profile; null before it is saved on this phone.
  Future<ContactOwner?> owner(String userId);

  /// In the order they were added.
  Future<List<TrustedContact>> all(String ownerUserId);

  Future<TrustedContact?> find(String ownerUserId, String contactId);

  /// Adds the contact, invited at [invitedAt], or updates the one with its
  /// ID, whose invite time stays as it was.
  Future<void> save(
    String ownerUserId,
    TrustedContact contact, {
    required DateTime invitedAt,
  });

  Future<void> remove(String ownerUserId, String contactId);
}

/// The contacts on the backend, called while the user waits (API-06, API-07).
/// Every method throws a `ContactFailure` when it does not succeed.
abstract interface class ContactsBackend {
  /// API-06: the user's contacts, without invite codes.
  Future<List<TrustedContact>> list();

  /// API-07: adds or edits the contact; the answer has the invite code while
  /// the invite is open (D-014).
  Future<TrustedContact> put(TrustedContact contact);
}

/// Changes to the contacts sent through the queue, so they reach the backend
/// offline too (FR-44, UC-13 4a). Both throw a `ContactFailure` when the
/// change can't be queued.
abstract interface class ContactsSync {
  /// API-07.
  Future<void> put(TrustedContact contact);

  /// API-08.
  Future<void> remove(String contactId);

  /// Whether a change to the contact is still waiting to be sent.
  Future<bool> isWaiting(String contactId);
}

/// Answering an invite, as the invited person (API-36, API-09). Both return
/// the inviter's name and throw a `ContactFailure` when they don't succeed.
abstract interface class InvitationsBackend {
  Future<String> preview(String inviteCode);

  Future<String> accept(String inviteCode);
}

/// The SMS invite, in the user's language (CLAUDE.md §4.16, CI-6).
abstract interface class InviteTexts {
  String invite({
    required AppLanguage language,
    required String ownerName,
    required String inviteCode,
  });
}
