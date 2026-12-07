import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/features/emergency/data/safe_audience_store.dart';

import '../../../support/database_rows.dart';

void main() {
  late AppDatabase database;
  late SafeAudienceStore store;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    store = SafeAudienceStore(database);
  });
  tearDown(() => database.close());

  group('SafeAudienceStore (FR-1, BR-6, BR-18, CLAUDE.md §4.16)', () {
    test(
      "FR-1 the user's name and language, and the numbers of the active "
      'contacts selected for SOS sharing, in the order they were added',
      () async {
        await database
            .into(database.users)
            .insert(aUser(language: AppLanguage.urdu));
        await database
            .into(database.trustedContacts)
            .insert(
              aContact(
                id: 'c-2',
                phoneNumber: '+923002222222',
                invitedAt: testTime.add(const Duration(minutes: 1)),
              ),
            );
        await database
            .into(database.trustedContacts)
            .insert(aContact(id: 'c-1', phoneNumber: '+923001111111'));
        await database
            .into(database.trustedContacts)
            .insert(
              aContact(
                id: 'c-3',
                phoneNumber: '+923003333333',
                status: ContactStatus.inviteFailed,
              ),
            );

        final audience = await store.of(testUserId);

        expect(audience?.userName, 'Ayesha Khan');
        expect(audience?.language, AppLanguage.urdu);
        expect(audience?.phoneNumbers, ['+923001111111', '+923002222222']);
      },
    );

    test('FR-1 nothing before the profile is kept on this phone', () async {
      expect(await store.of(testUserId), isNull);
    });
  });
}
