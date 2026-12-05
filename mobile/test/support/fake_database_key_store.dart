import 'package:safetysystem/core/database/database_key_store.dart';

/// Keeps the database key in memory, in place of the phone's secure storage.
final class FakeDatabaseKeyStore implements DatabaseKeyStore {
  FakeDatabaseKeyStore([this.key]);

  String? key;

  @override
  Future<String?> read() async => key;

  @override
  Future<void> write(String key) async => this.key = key;
}
