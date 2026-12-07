import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/features/home/domain/home_service.dart';

/// [LocalProfile] in the encrypted database (SED-6).
final class ProfileStore implements LocalProfile {
  const ProfileStore(this._database);

  final AppDatabase _database;

  @override
  Future<String?> nameOf(String userId) async {
    final user = await (_database.select(
      _database.users,
    )..where((user) => user.id.equals(userId))).getSingleOrNull();
    return user?.name;
  }
}
