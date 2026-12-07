import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/features/emergency/data/sos_recipients.dart';
import 'package:safetysystem/features/emergency/domain/emergency_sources.dart';

/// [LocalSafeAudience] from the encrypted database: the user's name and
/// language from their profile, and their SOS contacts' numbers.
final class SafeAudienceStore implements LocalSafeAudience {
  const SafeAudienceStore(this._database);

  final AppDatabase _database;

  @override
  Future<SafeAudience?> of(String userId) async {
    final user = await (_database.select(
      _database.users,
    )..where((user) => user.id.equals(userId))).getSingleOrNull();
    if (user == null) {
      return null;
    }
    final recipients = await sosRecipientsOf(_database, userId);
    return SafeAudience(
      userName: user.name,
      language: user.language,
      phoneNumbers: [for (final contact in recipients) contact.phoneNumber],
    );
  }
}
