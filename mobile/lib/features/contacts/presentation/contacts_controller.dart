import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/platform/phone_contacts.dart';
import 'package:safetysystem/features/contacts/contacts_providers.dart';
import 'package:safetysystem/features/contacts/domain/contacts_service.dart';
import 'package:safetysystem/features/contacts/domain/trusted_contact.dart';

/// The signed-in user's trusted contacts as the phone keeps them, for SCR-16
/// to SCR-18 (FR-52). After each change the list is read again, also when the
/// change failed partway, so the screens always show what is saved.
class ContactsController extends AsyncNotifier<List<TrustedContact>> {
  @override
  Future<List<TrustedContact>> build() =>
      ref.watch(contactsServiceProvider).contacts();

  ContactsService get _service => ref.read(contactsServiceProvider);

  /// Takes the statuses from the backend when SCR-16 opens (BR-18).
  Future<void> refresh() => _thenReload(_service.refresh);

  /// Throws a `ContactFailure` (UC-13 E1).
  Future<InviteOutcome> add(PhoneContact picked) =>
      _thenReload(() => _service.add(picked));

  /// Throws a `ContactFailure` (UC-13 E2).
  Future<InviteOutcome> resend(String contactId) =>
      _thenReload(() => _service.resend(contactId));

  Future<void> setSosSharing(String contactId, {required bool on}) =>
      _thenReload(() => _service.setSosSharing(contactId, on: on));

  Future<void> setVoiceAuthorized(String contactId, {required bool on}) =>
      _thenReload(() => _service.setVoiceAuthorized(contactId, on: on));

  Future<void> remove(String contactId) =>
      _thenReload(() => _service.remove(contactId));

  Future<T> _thenReload<T>(Future<T> Function() change) async {
    try {
      return await change();
    } finally {
      final contacts = await _service.contacts();
      if (ref.mounted) {
        state = AsyncData(contacts);
      }
    }
  }
}

final contactsProvider =
    AsyncNotifierProvider.autoDispose<ContactsController, List<TrustedContact>>(
      ContactsController.new,
    );
