import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/logging/app_logger.dart';
import 'package:safetysystem/core/network/api_paths.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/sync/queued_operation_store.dart';
import 'package:safetysystem/core/sync/sync_queue.dart';
import 'package:safetysystem/features/contacts/data/contacts_api.dart';
import 'package:safetysystem/features/contacts/domain/contact_failure.dart';
import 'package:safetysystem/features/contacts/domain/contacts_sources.dart';
import 'package:safetysystem/features/contacts/domain/trusted_contact.dart';

/// [ContactsSync] through the queue. Both requests name the contact by the ID
/// the phone made, so sending one again does no harm (BR-13), and a removal
/// of something already gone counts as done (D-016).
final class QueuedContactsSync implements ContactsSync {
  const QueuedContactsSync({required this._queue, required this._logger});

  final SyncQueue _queue;
  final AppLogger _logger;

  @override
  Future<void> put(TrustedContact contact) =>
      _enqueue(contact.id, contactRequest(contact));

  @override
  Future<void> remove(String contactId) =>
      _enqueue(contactId, ApiRequest.delete(ApiPath.contact(contactId)));

  @override
  Future<bool> isWaiting(String contactId) =>
      _queue.isQueued(contactOperationId(contactId));

  /// The user is told when the change can't be saved (FR-44).
  Future<void> _enqueue(String contactId, ApiRequest request) async {
    try {
      await _queue.enqueue(
        id: contactOperationId(contactId),
        type: OperationType.contactChange,
        priority: OperationPriority.normal,
        request: request,
      );
    } on QueueSaveFailure catch (error, stackTrace) {
      _logger.error('A contact change could not be queued', error, stackTrace);
      Error.throwWithStackTrace(ContactFailure.unexpected, stackTrace);
    }
  }
}

/// The queue holds one operation per record, so a newer change to a contact
/// replaces one still waiting, and a removal replaces an unsent add (FR-44).
String contactOperationId(String contactId) => 'contact:$contactId';
