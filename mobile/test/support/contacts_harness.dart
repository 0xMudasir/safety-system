import 'package:flutter_riverpod/misc.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/ids/id_generator.dart';
import 'package:safetysystem/features/contacts/contacts_providers.dart';
import 'package:safetysystem/features/contacts/data/contacts_store.dart';
import 'package:safetysystem/features/contacts/domain/contacts_service.dart';
import 'package:safetysystem/features/contacts/domain/trusted_contact.dart';
import 'package:safetysystem/features/contacts/presentation/localized_invite_texts.dart';

import 'account_harness.dart';
import 'database_rows.dart';
import 'fake_clock.dart';
import 'fake_contacts_backend.dart';
import 'fake_phone_contacts.dart';
import 'fake_sms_sender.dart';
import 'recording_contacts_sync.dart';

/// The trusted contacts feature over fakes, on an [AccountHarness]'s user and
/// database: the backend, the queue, the phone's SMS and its contacts.
final class ContactsHarness {
  ContactsHarness(this.account);

  final AccountHarness account;
  final backend = FakeContactsBackend();
  final sync = RecordingContactsSync();
  final sms = FakeSmsSender();
  final phoneContacts = FakePhoneContacts();
  late final store = ContactsStore(account.database);

  /// Puts [contact] on the phone, as if the user had added them before.
  Future<void> keep(TrustedContact contact) =>
      store.save(account.auth.currentUser!.id, contact, invitedAt: testTime);

  /// Reads the contacts the phone keeps.
  Future<List<TrustedContact>> kept() =>
      store.all(account.auth.currentUser!.id);

  /// For an `AccountApp`, on top of the account's own fakes.
  List<Override> get overrides => [
    contactsServiceProvider.overrideWith(
      (ref) => ContactsService(
        auth: account.auth,
        local: store,
        backend: backend,
        sync: sync,
        sms: sms,
        texts: const LocalizedInviteTexts(),
        ids: _CountingIds(),
        clock: FakeClock(testTime),
      ),
    ),
    invitationServiceProvider.overrideWithValue(InvitationService(backend)),
    phoneContactsProvider.overrideWithValue(phoneContacts),
  ];
}

final class _CountingIds implements IdGenerator {
  var _count = 0;

  @override
  String newId() => 'contact-${++_count}';
}
