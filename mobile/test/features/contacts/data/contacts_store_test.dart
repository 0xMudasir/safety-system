import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/features/contacts/data/contacts_store.dart';
import 'package:safetysystem/features/contacts/domain/trusted_contact.dart';

import '../../../support/database_rows.dart';

TrustedContact _contact(String id, {String phoneNumber = '+923334567890'}) =>
    TrustedContact(
      id: id,
      name: 'Bilal Ahmed',
      phoneNumber: phoneNumber,
      status: ContactStatus.invitePending,
      sosSharing: true,
      voiceAuthorized: false,
      inviteCode: 'K7MP2XQ9',
    );

void main() {
  late AppDatabase database;
  late ContactsStore store;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    store = ContactsStore(database);
  });
  tearDown(() => database.close());

  group('ContactsStore (SRS 4.4 TrustedContact)', () {
    test('SRS 4.4 a saved contact reads back the same', () async {
      await store.save(testUserId, _contact('c-1'), invitedAt: testTime);

      expect(await store.find(testUserId, 'c-1'), _contact('c-1'));
    });

    test('SEC-2 a contact is read and removed only for its owner', () async {
      await store.save(testUserId, _contact('c-1'), invitedAt: testTime);

      expect(await store.find('someone-else', 'c-1'), isNull);
      expect(await store.all('someone-else'), isEmpty);
      await store.remove('someone-else', 'c-1');
      expect(await store.find(testUserId, 'c-1'), isNotNull);

      await store.remove(testUserId, 'c-1');
      expect(await store.find(testUserId, 'c-1'), isNull);
    });

    test('UC-13 2a an update keeps the time the contact was invited', () async {
      await store.save(testUserId, _contact('c-1'), invitedAt: testTime);
      final changed = _contact('c-1').copyWith(
        status: ContactStatus.active,
        voiceAuthorized: true,
        inviteCode: () => null,
      );

      await store.save(
        testUserId,
        changed,
        invitedAt: testTime.add(const Duration(days: 1)),
      );

      expect(await store.find(testUserId, 'c-1'), changed);
      final row = await database.select(database.trustedContacts).getSingle();
      expect(row.invitedAt, testTime);
    });

    test('SCR-16 the contacts come in the order they were added', () async {
      await store.save(
        testUserId,
        _contact('c-b', phoneNumber: '+923001111111'),
        invitedAt: testTime.add(const Duration(minutes: 1)),
      );
      await store.save(testUserId, _contact('c-a'), invitedAt: testTime);

      expect((await store.all(testUserId)).map((contact) => contact.id), [
        'c-a',
        'c-b',
      ]);
    });

    test(
      'CLAUDE.md §4.16 the owner is the profile kept on the phone',
      () async {
        expect(await store.owner(testUserId), isNull);

        await database
            .into(database.users)
            .insert(aUser(language: AppLanguage.urdu));

        final owner = await store.owner(testUserId);
        expect(owner?.name, 'Ayesha Khan');
        expect(owner?.phoneNumber, testPhoneNumber);
        expect(owner?.language, AppLanguage.urdu);
      },
    );
  });
}
