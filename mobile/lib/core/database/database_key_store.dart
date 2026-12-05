import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:safetysystem/core/constants.dart';

/// Where the database key is kept (SED-6).
abstract interface class DatabaseKeyStore {
  /// The stored key, or null when there is none.
  Future<String?> read();

  Future<void> write(String key);
}

/// The phone's secure key storage, through flutter_secure_storage (DECISIONS
/// A3.4): the Android Keystore, or the iOS Keychain. On iOS the key is readable
/// once the phone has been unlocked after starting, so background monitoring
/// works while it is locked, and it never leaves the phone in a backup.
final class SecureDatabaseKeyStore implements DatabaseKeyStore {
  const SecureDatabaseKeyStore([
    this._storage = const FlutterSecureStorage(
      iOptions: IOSOptions(
        accessibility: KeychainAccessibility.first_unlock_this_device,
      ),
    ),
  ]);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() =>
      _storage.read(key: AppConstants.databaseKeyStorageName);

  @override
  Future<void> write(String key) =>
      _storage.write(key: AppConstants.databaseKeyStorageName, value: key);
}
