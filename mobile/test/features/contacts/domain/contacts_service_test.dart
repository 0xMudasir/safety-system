import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/ids/id_generator.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/platform/phone_contacts.dart';
import 'package:safetysystem/core/platform/sms_sender.dart';
import 'package:safetysystem/features/contacts/data/contacts_store.dart';
import 'package:safetysystem/features/contacts/domain/contact_failure.dart';
import 'package:safetysystem/features/contacts/domain/contacts_service.dart';
import 'package:safetysystem/features/contacts/domain/contacts_sources.dart';
import 'package:safetysystem/features/contacts/domain/trusted_contact.dart';

import '../../../support/account_harness.dart';
import '../../../support/database_rows.dart';
import '../../../support/fake_auth_service.dart';
import '../../../support/fake_clock.dart';
import '../../../support/fake_contacts_backend.dart';
import '../../../support/fake_sms_sender.dart';
import '../../../support/recording_contacts_sync.dart';

/// The SMS text shows its parts, so tests can check each one.
final class _Texts implements InviteTexts {
  const _Texts();

  @override
  String invite({
    required AppLanguage language,
    required String ownerName,
    required String inviteCode,
  }) => '${language.code}|$ownerName|$inviteCode';
}

final class _Ids implements IdGenerator {
  var _count = 0;

  @override
  String newId() => 'contact-${++_count}';
}

const _bilal = PhoneContact(name: 'Bilal Ahmed', phoneNumber: '0333 4567890');
const _bilalNumber = '+923334567890';

late AppDatabase _database;
late FakeContactsBackend _backend;
late RecordingContactsSync _sync;
late FakeSmsSender _sms;
late ContactsStore _store;
late ContactsService _service;
late String _userId;

Future<void> _setUp({AppLanguage language = AppLanguage.english}) async {
  _database = AppDatabase(NativeDatabase.memory());
  final auth = FakeAuthService();
  _userId = auth.addAccount(email: testEmail, password: testPassword).id;
  auth.restoreSignIn(testEmail);
  await _database
      .into(_database.users)
      .insert(aUser(id: _userId, language: language));
  _backend = FakeContactsBackend();
  _sync = RecordingContactsSync();
  _sms = FakeSmsSender();
  _store = ContactsStore(_database);
  _service = ContactsService(
    auth: auth,
    local: _store,
    backend: _backend,
    sync: _sync,
    sms: _sms,
    texts: const _Texts(),
    ids: _Ids(),
    clock: FakeClock(testTime),
  );
}

Future<TrustedContact?> _stored(String contactId) =>
    _store.find(_userId, contactId);

void main() {
  group('ContactsService: adding and inviting (FR-52, UC-13)', () {
    setUp(_setUp);
    tearDown(() => _database.close());

    test(
      'FR-52 adding a contact sends them an SMS invite with the code',
      () async {
        expect(await _service.add(_bilal), InviteOutcome.sent);

        final put = _backend.puts.single;
        expect(put.phoneNumber, _bilalNumber);
        expect(put.name, 'Bilal Ahmed');
        expect(_sms.sent.single, (
          phoneNumber: _bilalNumber,
          text: 'en|Ayesha Khan|code-of-contact-1',
        ));
        final stored = await _stored('contact-1');
        expect(stored?.status, ContactStatus.invitePending);
        expect(stored?.inviteCode, 'code-of-contact-1');
        expect(_sync.puts, isEmpty, reason: 'Online, it goes straight.');
      },
    );

    test('D-031 a new contact gets the alerts, but not SOS voice', () async {
      await _service.add(_bilal);

      final stored = await _stored('contact-1');
      expect(stored?.sosSharing, isTrue);
      expect(stored?.voiceAuthorized, isFalse);
    });

    test('BR-18 a new contact is pending, not active', () async {
      await _service.add(_bilal);

      expect((await _stored('contact-1'))?.isActive, isFalse);
    });

    test(
      'FR-52 a contact saved without a name is saved under their number',
      () async {
        await _service.add(
          const PhoneContact(name: ' ', phoneNumber: '0301 2345678'),
        );

        expect((await _stored('contact-1'))?.name, '+923012345678');
      },
    );

    test(
      'FR-52 UC-13 E1 the user\'s own number is refused, even written locally',
      () async {
        await expectLater(
          _service.add(
            const PhoneContact(name: 'Me', phoneNumber: '0300 1234567'),
          ),
          throwsA(ContactFailure.ownNumber),
        );

        expect(_backend.puts, isEmpty);
        expect(_sms.sent, isEmpty);
        expect(await _service.contacts(), isEmpty);
      },
    );

    test('FR-52 UC-13 E1 a contact already added is refused, however the number is written', () async {
      await _service.add(_bilal);

      await expectLater(
        _service.add(
          const PhoneContact(name: 'Bilal', phoneNumber: '+92 333 456 7890'),
        ),
        throwsA(ContactFailure.alreadyAdded),
      );
      expect(_backend.puts, hasLength(1));
      expect(_sms.sent, hasLength(1));
    });

    test('FR-52 UC-13 E1 an entry without a phone number is refused', () async {
      for (final number in ['12', 'call me', '#31#']) {
        await expectLater(
          _service.add(PhoneContact(name: 'Saad', phoneNumber: number)),
          throwsA(ContactFailure.noPhoneNumber),
          reason: number,
        );
      }
      expect(_backend.puts, isEmpty);
    });

    test(
      'API-07 a number the backend already has (409) saves and sends nothing',
      () async {
        _backend.failNext = ContactFailure.alreadyAdded;

        await expectLater(
          _service.add(_bilal),
          throwsA(ContactFailure.alreadyAdded),
        );
        expect(await _service.contacts(), isEmpty);
        expect(_sms.sent, isEmpty);
      },
    );

    test(
      'CLAUDE.md §4.16 the invite is in the language of the user\'s profile',
      () async {
        await _database.close();
        await _setUp(language: AppLanguage.urdu);

        await _service.add(_bilal);

        expect(_sms.sent.single.text, startsWith('ur|'));
      },
    );
  });

  group('ContactsService: an invite that was not sent (UC-13 E2, 4a)', () {
    setUp(_setUp);
    tearDown(() => _database.close());

    test('UC-13 E2 an SMS that failed is kept as not sent, and Resend sends the same code without the backend', () async {
      _sms.outcome = SmsOutcome.failed;
      expect(await _service.add(_bilal), InviteOutcome.notSent);
      expect((await _stored('contact-1'))?.status, ContactStatus.inviteFailed);

      _sms.outcome = SmsOutcome.sent;
      _backend.unreachable = true;
      expect(await _service.resend('contact-1'), InviteOutcome.sent);

      expect(_sms.sent, hasLength(2));
      expect(_sms.sent.last, _sms.sent.first);
      expect(_backend.puts, hasLength(1));
      expect((await _stored('contact-1'))?.status, ContactStatus.invitePending);
    });

    test(
      'CLAUDE.md §7 an SMS closed unsent on iOS is kept as not sent',
      () async {
        _sms.outcome = SmsOutcome.cancelled;

        expect(await _service.add(_bilal), InviteOutcome.notSent);
        expect(
          (await _stored('contact-1'))?.status,
          ContactStatus.inviteFailed,
        );
      },
    );

    test('UC-13 E2 while the SMS is being sent, the invite is not yet shown as sent', () async {
      ContactStatus? whileSending;
      _sms.whileSending = () async =>
          whileSending = (await _stored('contact-1'))?.status;

      await _service.add(_bilal);

      expect(whileSending, ContactStatus.inviteFailed);
      expect((await _stored('contact-1'))?.status, ContactStatus.invitePending);
    });

    test('UC-13 4a a contact added offline is kept and queued, and Resend sends the invite once online', () async {
      _backend.unreachable = true;

      expect(await _service.add(_bilal), InviteOutcome.notSent);
      final stored = await _stored('contact-1');
      expect(stored?.status, ContactStatus.inviteFailed);
      expect(stored?.inviteCode, isNull);
      expect(_sync.puts.single, stored);
      expect(_sms.sent, isEmpty);

      await expectLater(
        _service.resend('contact-1'),
        throwsA(ContactFailure.noConnection),
      );

      _backend.unreachable = false;
      expect(await _service.resend('contact-1'), InviteOutcome.sent);
      expect(_sms.sent.single.text, 'en|Ayesha Khan|code-of-contact-1');
      expect((await _stored('contact-1'))?.status, ContactStatus.invitePending);
    });

    test('BR-18 Resend sends nothing to a contact who has accepted', () async {
      await _service.add(_bilal);
      _backend.contactAccepts('contact-1');
      await _service.refresh();

      expect(await _service.resend('contact-1'), InviteOutcome.accepted);
      expect(_sms.sent, hasLength(1));
    });

    test(
      'BR-18 Resend of a contact who accepted meanwhile saves them as active',
      () async {
        _backend.unreachable = true;
        await _service.add(_bilal);
        _backend
          ..unreachable = false
          ..contacts['contact-1'] = _sync.puts.single.copyWith(
            status: ContactStatus.active,
          );

        expect(await _service.resend('contact-1'), InviteOutcome.accepted);
        expect(_sms.sent, isEmpty);
        expect((await _stored('contact-1'))?.status, ContactStatus.active);
      },
    );
  });

  group('ContactsService: editing and removing (UC-13 2a, 2b)', () {
    setUp(() async {
      await _setUp();
      await _service.add(_bilal);
    });
    tearDown(() => _database.close());

    test(
      'BR-7 FR-30 the SOS alerts and SOS voice switches are saved and queued',
      () async {
        await _service.setSosSharing('contact-1', on: false);
        await _service.setVoiceAuthorized('contact-1', on: true);

        final stored = await _stored('contact-1');
        expect(stored?.sosSharing, isFalse);
        expect(stored?.voiceAuthorized, isTrue);
        expect(_sync.puts.last, stored);
        expect(_sync.puts.first.sosSharing, isFalse);
      },
    );

    test(
      'UC-13 2a an edit keeps the contact\'s status and invite code',
      () async {
        await _service.setVoiceAuthorized('contact-1', on: true);

        final stored = await _stored('contact-1');
        expect(stored?.status, ContactStatus.invitePending);
        expect(stored?.inviteCode, 'code-of-contact-1');
      },
    );

    test(
      'FR-44 a change that cannot be queued is not saved on the phone',
      () async {
        _sync.failNext = ContactFailure.unexpected;

        await expectLater(
          _service.setSosSharing('contact-1', on: false),
          throwsA(ContactFailure.unexpected),
        );
        expect((await _stored('contact-1'))?.sosSharing, isTrue);
      },
    );

    test('UC-13 2b removing a contact queues the removal and deletes them from the phone', () async {
      await _service.remove('contact-1');

      expect(_sync.removals, ['contact-1']);
      expect(await _service.contacts(), isEmpty);
    });

    test('FR-44 a removal that cannot be queued keeps the contact', () async {
      _sync.failNext = ContactFailure.unexpected;

      await expectLater(
        _service.remove('contact-1'),
        throwsA(ContactFailure.unexpected),
      );
      expect(await _stored('contact-1'), isNotNull);
    });
  });

  group('ContactsService: statuses from the backend (BR-18)', () {
    setUp(_setUp);
    tearDown(() => _database.close());

    test(
      'BR-18 a contact who accepted shows as active, and the code is dropped',
      () async {
        await _service.add(_bilal);
        _backend.contactAccepts('contact-1');

        await _service.refresh();

        final stored = await _stored('contact-1');
        expect(stored?.status, ContactStatus.active);
        expect(stored?.inviteCode, isNull);
      },
    );

    test('UC-13 2a the settings changed on the phone are kept', () async {
      await _service.add(_bilal);
      await _service.setSosSharing('contact-1', on: false);
      _backend.contactAccepts('contact-1');

      await _service.refresh();

      final stored = await _stored('contact-1');
      expect(stored?.isActive, isTrue);
      expect(stored?.sosSharing, isFalse);
    });

    test('UC-13 E2 an invite not sent stays not sent until it is', () async {
      _sms.outcome = SmsOutcome.failed;
      await _service.add(_bilal);

      await _service.refresh();

      expect((await _stored('contact-1'))?.status, ContactStatus.inviteFailed);
    });

    test('FR-52 contacts the phone lacks are added, unless their removal is waiting', () async {
      _backend.contacts
        ..['kept-1'] = const TrustedContact(
          id: 'kept-1',
          name: 'Hina',
          phoneNumber: '+923211112222',
          status: ContactStatus.active,
          sosSharing: true,
          voiceAuthorized: false,
        )
        ..['removed-1'] = const TrustedContact(
          id: 'removed-1',
          name: 'Usman',
          phoneNumber: '+923213334444',
          status: ContactStatus.invitePending,
          sosSharing: true,
          voiceAuthorized: false,
        );
      _sync.waiting.add('removed-1');

      await _service.refresh();

      final contacts = await _service.contacts();
      expect(contacts.map((contact) => contact.id), ['kept-1']);
      expect(contacts.single.isActive, isTrue);
    });

    test('FR-42 offline, the contacts stay as the phone has them', () async {
      await _service.add(_bilal);
      _backend
        ..contactAccepts('contact-1')
        ..unreachable = true;

      await _service.refresh();

      expect((await _stored('contact-1'))?.status, ContactStatus.invitePending);
    });
  });

  group('InvitationService (FR-52, UC-13 step 6)', () {
    late FakeContactsBackend backend;
    late InvitationService invitations;

    setUp(() {
      backend = FakeContactsBackend()..invites['K7MP2XQ9'] = 'Ayesha Khan';
      invitations = InvitationService(backend);
    });

    test('A5.10 the code is read without spaces and in capitals', () async {
      expect(await invitations.preview(' k7mp 2xq9 '), 'Ayesha Khan');

      expect(backend.previewed, ['K7MP2XQ9']);
    });

    test('A5.10 a code that cannot be an invite is refused before asking the backend', () async {
      for (final code in ['K7MP', 'K7MP2XQ90', 'K7MP2XQ0', 'K7MP-XQ9']) {
        await expectLater(
          invitations.preview(code),
          throwsA(ContactFailure.invalidCode),
          reason: code,
        );
        await expectLater(
          invitations.accept(code),
          throwsA(ContactFailure.invalidCode),
          reason: code,
        );
      }
      expect(backend.previewed, isEmpty);
      expect(backend.accepted, isEmpty);
    });

    test('BR-18 accepting returns whose contact the user now is', () async {
      expect(await invitations.accept('k7mp2xq9'), 'Ayesha Khan');

      expect(backend.accepted, ['K7MP2XQ9']);
    });

    test('API-09 the backend\'s refusal reaches the screen', () async {
      backend.failNext = ContactFailure.inviteUsed;

      await expectLater(
        invitations.accept('K7MP2XQ9'),
        throwsA(ContactFailure.inviteUsed),
      );
    });
  });
}
