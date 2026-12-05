import 'package:uuid/uuid.dart';

/// Makes the IDs of the records the phone creates. The phone chooses each ID,
/// so a request sent twice names the same record and the backend stores it
/// once (BR-13, DECISIONS A3.11).
abstract interface class IdGenerator {
  String newId();
}

/// Random (version 4) UUIDs.
final class UuidIdGenerator implements IdGenerator {
  const UuidIdGenerator([this._uuid = const Uuid()]);

  final Uuid _uuid;

  @override
  String newId() => _uuid.v4();
}
