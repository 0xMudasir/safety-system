import 'package:safetysystem/features/contacts/domain/contact_failure.dart';
import 'package:safetysystem/features/contacts/domain/contacts_sources.dart';
import 'package:safetysystem/features/contacts/domain/trusted_contact.dart';

/// Keeps the contact changes queued for the backend, in order.
final class RecordingContactsSync implements ContactsSync {
  /// API-07 changes queued.
  final puts = <TrustedContact>[];

  /// API-08 removals queued.
  final removals = <String>[];

  /// The contacts whose change is still waiting in the queue.
  final waiting = <String>{};

  /// The next change throws this, as when the queue can't be saved.
  ContactFailure? failNext;

  @override
  Future<void> put(TrustedContact contact) async {
    _check();
    puts.add(contact);
    waiting.add(contact.id);
  }

  @override
  Future<void> remove(String contactId) async {
    _check();
    removals.add(contactId);
    waiting.add(contactId);
  }

  @override
  Future<bool> isWaiting(String contactId) async => waiting.contains(contactId);

  void _check() {
    final failure = failNext;
    if (failure != null) {
      failNext = null;
      throw failure;
    }
  }
}
