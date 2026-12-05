import 'package:drift/drift.dart';
import 'package:safetysystem/core/domain/enums.dart';

/// SRS 4.4 TrustedContact: one of the user's trusted contacts (FR-52).
@DataClassName('TrustedContactRow')
class TrustedContacts extends Table {
  TextColumn get id => text()();
  TextColumn get ownerUserId => text()();

  /// Set when the contact accepts the invite.
  TextColumn get contactUserId => text().nullable()();
  TextColumn get contactName => text()();

  /// E.164.
  TextColumn get phoneNumber => text()();
  TextColumn get status => textEnum<ContactStatus>()();
  BoolColumn get sosSharing => boolean()();
  BoolColumn get voiceAuthorized => boolean()();

  /// Single use; set by the backend while the invite is pending.
  TextColumn get inviteCode => text().nullable()();
  DateTimeColumn get invitedAt => dateTime()();
  DateTimeColumn get acceptedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  /// A contact can't be added twice (FR-52).
  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {ownerUserId, phoneNumber},
  ];
}
