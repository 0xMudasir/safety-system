import 'package:drift/drift.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/features/contacts/domain/contacts_sources.dart';
import 'package:safetysystem/features/contacts/domain/trusted_contact.dart';

/// [LocalContacts] in the encrypted database (SED-6).
final class ContactsStore implements LocalContacts {
  const ContactsStore(this._database);

  final AppDatabase _database;

  $TrustedContactsTable get _contacts => _database.trustedContacts;

  @override
  Future<ContactOwner?> owner(String userId) async {
    final user = await (_database.select(
      _database.users,
    )..where((user) => user.id.equals(userId))).getSingleOrNull();
    return user == null
        ? null
        : ContactOwner(
            id: user.id,
            name: user.name,
            phoneNumber: user.phoneNumber,
            language: user.language,
          );
  }

  @override
  Future<List<TrustedContact>> all(String ownerUserId) async {
    final rows =
        await (_database.select(_contacts)
              ..where((contact) => contact.ownerUserId.equals(ownerUserId))
              ..orderBy([
                (contact) => OrderingTerm.asc(contact.invitedAt),
                (contact) => OrderingTerm.asc(contact.id),
              ]))
            .get();
    return rows.map(_contactOf).toList();
  }

  @override
  Future<TrustedContact?> find(String ownerUserId, String contactId) async {
    final row = await _query(ownerUserId, contactId).getSingleOrNull();
    return row == null ? null : _contactOf(row);
  }

  @override
  Future<void> save(
    String ownerUserId,
    TrustedContact contact, {
    required DateTime invitedAt,
  }) => _database
      .into(_contacts)
      .insert(
        TrustedContactsCompanion.insert(
          id: contact.id,
          ownerUserId: ownerUserId,
          contactName: contact.name,
          phoneNumber: contact.phoneNumber,
          status: contact.status,
          sosSharing: contact.sosSharing,
          voiceAuthorized: contact.voiceAuthorized,
          inviteCode: Value(contact.inviteCode),
          invitedAt: invitedAt,
        ),
        onConflict: DoUpdate(
          (_) => TrustedContactsCompanion(
            contactName: Value(contact.name),
            phoneNumber: Value(contact.phoneNumber),
            status: Value(contact.status),
            sosSharing: Value(contact.sosSharing),
            voiceAuthorized: Value(contact.voiceAuthorized),
            inviteCode: Value(contact.inviteCode),
          ),
          where: (existing) => existing.ownerUserId.equals(ownerUserId),
        ),
      );

  @override
  Future<void> remove(String ownerUserId, String contactId) =>
      (_database.delete(_contacts)..where(
            (contact) =>
                contact.ownerUserId.equals(ownerUserId) &
                contact.id.equals(contactId),
          ))
          .go();

  SimpleSelectStatement<$TrustedContactsTable, TrustedContactRow> _query(
    String ownerUserId,
    String contactId,
  ) => _database.select(_contacts)
    ..where(
      (contact) =>
          contact.ownerUserId.equals(ownerUserId) &
          contact.id.equals(contactId),
    );

  TrustedContact _contactOf(TrustedContactRow row) => TrustedContact(
    id: row.id,
    name: row.contactName,
    phoneNumber: row.phoneNumber,
    status: row.status,
    sosSharing: row.sosSharing,
    voiceAuthorized: row.voiceAuthorized,
    inviteCode: row.inviteCode,
  );
}
