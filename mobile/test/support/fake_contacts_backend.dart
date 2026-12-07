import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/features/contacts/domain/contact_failure.dart';
import 'package:safetysystem/features/contacts/domain/contacts_sources.dart';
import 'package:safetysystem/features/contacts/domain/trusted_contact.dart';

/// Stands in for the backend's contacts and invites (API-06, API-07, API-09,
/// API-36), as D-014 describes them: a contact keeps one invite code while
/// the invite is open, and the code is never shown once they accepted.
final class FakeContactsBackend implements ContactsBackend, InvitationsBackend {
  /// The user's contacts on the backend, by ID.
  final contacts = <String, TrustedContact>{};

  /// The open invites the user may answer: inviter's name by code.
  final invites = <String, String>{};

  /// Every contact sent with API-07, in order.
  final puts = <TrustedContact>[];

  /// Every code sent with API-36 and API-09, in order.
  final previewed = <String>[];
  final accepted = <String>[];

  /// While true, every call fails as if there were no connection.
  bool unreachable = false;

  /// The next call throws this, then calls work again.
  ContactFailure? failNext;

  /// The contact with ID [contactId] accepts their invite.
  void contactAccepts(String contactId) =>
      contacts[contactId] = contacts[contactId]!.copyWith(
        status: ContactStatus.active,
        inviteCode: () => null,
      );

  /// The code API-07 gives the contact with ID [contactId].
  static String inviteCodeOf(String contactId) => 'code-of-$contactId';

  @override
  Future<List<TrustedContact>> list() async {
    _check();
    return [
      for (final contact in contacts.values)
        contact.copyWith(inviteCode: () => null),
    ];
  }

  @override
  Future<TrustedContact> put(TrustedContact contact) async {
    _check();
    puts.add(contact);
    final status = contacts[contact.id]?.status ?? ContactStatus.invitePending;
    final stored = contact.copyWith(
      status: status,
      inviteCode: () =>
          status == ContactStatus.active ? null : inviteCodeOf(contact.id),
    );
    contacts[contact.id] = stored;
    return stored;
  }

  @override
  Future<String> preview(String inviteCode) async {
    _check();
    previewed.add(inviteCode);
    return invites[inviteCode] ?? (throw ContactFailure.unknownInvite);
  }

  @override
  Future<String> accept(String inviteCode) async {
    _check();
    accepted.add(inviteCode);
    return invites.remove(inviteCode) ?? (throw ContactFailure.unknownInvite);
  }

  void _check() {
    if (unreachable) {
      throw ContactFailure.noConnection;
    }
    final failure = failNext;
    if (failure != null) {
      failNext = null;
      throw failure;
    }
  }
}
