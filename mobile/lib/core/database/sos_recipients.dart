import 'package:drift/drift.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';

/// The user's contacts who get the alerts and see the location in an
/// emergency: active, and selected for SOS sharing (BR-6, BR-18). In the order
/// they were added.
Future<List<TrustedContactRow>> sosRecipientsOf(
  AppDatabase database,
  String userId,
) =>
    (database.select(database.trustedContacts)
          ..where(
            (contact) =>
                contact.ownerUserId.equals(userId) &
                contact.status.equalsValue(ContactStatus.active) &
                contact.sosSharing.equals(true),
          )
          ..orderBy([
            (contact) => OrderingTerm.asc(contact.invitedAt),
            (contact) => OrderingTerm.asc(contact.id),
          ]))
        .get();
