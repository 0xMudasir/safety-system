import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/features/home/data/profile_store.dart';

import '../../../support/database_rows.dart';

void main() {
  late AppDatabase database;
  late ProfileStore store;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    store = ProfileStore(database);
  });
  tearDown(() => database.close());

  group('ProfileStore (SRS 4.4 User)', () {
    test("SCR-09 reads the user's name from the phone", () async {
      await database.into(database.users).insert(aUser());
      await database.into(database.users).insert(aUser(id: 'user-2'));

      expect(await store.nameOf(testUserId), 'Ayesha Khan');
    });

    test('SCR-09 a user without a profile on the phone has no name', () async {
      await database.into(database.users).insert(aUser(id: 'user-2'));

      expect(await store.nameOf(testUserId), isNull);
    });
  });
}
