import 'dart:io';

import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/database/database_key.dart';
import 'package:safetysystem/core/database/database_key_store.dart';
import 'package:sqlite3/sqlite3.dart';

/// The database file, in the app's private support folder.
Future<File> appDatabaseFile() async {
  final folder = await getApplicationSupportDirectory();
  return File.fromUri(folder.uri.resolve(AppConstants.databaseFileName));
}

/// Opens [file] as the app's database, encrypted with SQLCipher (CON-2, SED-6).
///
/// The key comes from [keyStore]. On the first run there is none: a new key
/// is generated and stored before the file is created. A database file left
/// without its key can never be read again, so it is replaced by a new one.
Future<AppDatabase> openEncryptedDatabase({
  required File file,
  required DatabaseKeyStore keyStore,
}) async {
  final key = await _databaseKey(file, keyStore);
  return AppDatabase(
    NativeDatabase.createInBackground(
      file,
      setup: (database) => unlockDatabase(database, key),
    ),
  );
}

/// Unlocks a freshly opened connection with [key]. Throws when SQLCipher is
/// missing, because plain SQLite would ignore the key and store everything
/// readable, and when the key doesn't open the file.
void unlockDatabase(Database database, String key) {
  if (database.select('PRAGMA cipher_version').isEmpty) {
    throw StateError(
      'SQLCipher is missing: the database would not be encrypted.',
    );
  }
  database.execute('PRAGMA key = "x\'$key\'"');
  // Reading the schema proves the key opens the file; a wrong key fails here.
  database.select('SELECT count(*) FROM sqlite_master');
}

Future<String> _databaseKey(File file, DatabaseKeyStore keyStore) async {
  final stored = await keyStore.read();
  if (stored != null) {
    if (!isDatabaseKey(stored)) {
      throw StateError('The stored database key is not a valid key.');
    }
    return stored;
  }
  if (file.existsSync()) {
    file.deleteSync();
  }
  final key = generateDatabaseKey();
  await keyStore.write(key);
  return key;
}
