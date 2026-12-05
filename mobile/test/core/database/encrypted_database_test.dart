import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/database/database_key.dart';
import 'package:safetysystem/core/database/encrypted_database.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../support/database_rows.dart';
import '../../support/fake_database_key_store.dart';

const _sqliteHeader = 'SQLite format 3';

late Directory _folder;
late File _file;

Future<List<String>> _contactNumbers(AppDatabase database) async {
  final contacts = await database.select(database.trustedContacts).get();
  return contacts.map((contact) => contact.phoneNumber).toList();
}

/// Opens the file with SQLCipher directly and reads it, with [key] or none.
void _readWith(String? key) {
  final database = sqlite3.open(_file.path);
  try {
    if (key != null) {
      database.execute('PRAGMA key = "x\'$key\'"');
    }
    database.select('SELECT phone_number FROM trusted_contacts');
  } finally {
    database.close();
  }
}

Future<FakeDatabaseKeyStore> _databaseWithContact() async {
  final keyStore = FakeDatabaseKeyStore();
  final database = await openEncryptedDatabase(file: _file, keyStore: keyStore);
  await database.into(database.trustedContacts).insert(aContact());
  await database.close();
  return keyStore;
}

void main() {
  setUp(() {
    _folder = Directory.systemTemp.createTempSync('pingo_database_test');
    _file = File('${_folder.path}${Platform.pathSeparator}pingo.db');
  });

  tearDown(() => _folder.deleteSync(recursive: true));

  group('Encrypted local database (CON-2, SED-6)', () {
    test(
      'CON-2 the file holds nothing readable: no SQLite header, no data',
      () async {
        await _databaseWithContact();

        final contents = latin1.decode(_file.readAsBytesSync());

        expect(contents, isNot(contains(_sqliteHeader)));
        expect(contents, isNot(contains(testPhoneNumber)));
      },
    );

    test(
      "SED-6 the file can't be opened without its key, or with another",
      () async {
        await _databaseWithContact();

        expect(() => _readWith(null), throwsA(isA<SqliteException>()));
        expect(
          () => _readWith(generateDatabaseKey()),
          throwsA(isA<SqliteException>()),
        );
      },
    );

    test(
      'SED-6 opens again with the stored key, with the data intact',
      () async {
        final keyStore = await _databaseWithContact();
        final database = await openEncryptedDatabase(
          file: _file,
          keyStore: keyStore,
        );
        addTearDown(database.close);

        expect(await _contactNumbers(database), [testPhoneNumber]);
      },
    );

    test('SED-6 makes a new key on the first run and keeps it', () async {
      final keyStore = await _databaseWithContact();
      final firstKey = keyStore.key;
      final database = await openEncryptedDatabase(
        file: _file,
        keyStore: keyStore,
      );
      addTearDown(database.close);
      await _contactNumbers(database);

      expect(firstKey, isNotNull);
      expect(isDatabaseKey(firstKey!), isTrue);
      expect(keyStore.key, firstKey);
      expect(() => _readWith(firstKey), returnsNormally);
    });

    test(
      'SED-6 replaces a database whose key was lost with a new, empty one',
      () async {
        final oldKeyStore = await _databaseWithContact();
        final newKeyStore = FakeDatabaseKeyStore();

        final database = await openEncryptedDatabase(
          file: _file,
          keyStore: newKeyStore,
        );
        addTearDown(database.close);

        expect(await _contactNumbers(database), isEmpty);
        expect(newKeyStore.key, isNot(oldKeyStore.key));
      },
    );

    test(
      'SED-6 refuses a stored key that is not a valid key, and keeps the file',
      () async {
        await _databaseWithContact();
        final sizeBefore = _file.lengthSync();

        await expectLater(
          openEncryptedDatabase(
            file: _file,
            keyStore: FakeDatabaseKeyStore("abc'; DROP TABLE users; --"),
          ),
          throwsStateError,
        );
        expect(_file.lengthSync(), sizeBefore);
      },
    );
  });
}
