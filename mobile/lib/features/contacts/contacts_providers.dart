import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/di/sync_providers.dart';
import 'package:safetysystem/core/platform/phone_contacts.dart';
import 'package:safetysystem/features/account/auth_providers.dart';
import 'package:safetysystem/features/contacts/data/contacts_api.dart';
import 'package:safetysystem/features/contacts/data/contacts_store.dart';
import 'package:safetysystem/features/contacts/data/contacts_sync.dart';
import 'package:safetysystem/features/contacts/domain/contacts_service.dart';
import 'package:safetysystem/features/contacts/presentation/localized_invite_texts.dart';

final _contactsApiProvider = Provider<ContactsApi>(
  (ref) => ContactsApi(
    client: ref.watch(apiClientProvider),
    logger: ref.watch(appLoggerProvider),
  ),
);

final contactsServiceProvider = Provider<ContactsService>(
  (ref) => ContactsService(
    auth: ref.watch(authServiceProvider),
    local: ContactsStore(ref.watch(appDatabaseProvider)),
    backend: ref.watch(_contactsApiProvider),
    sync: QueuedContactsSync(
      queue: ref.watch(syncQueueProvider),
      logger: ref.watch(appLoggerProvider),
    ),
    sms: ref.watch(smsSenderProvider),
    texts: const LocalizedInviteTexts(),
    ids: ref.watch(idGeneratorProvider),
    clock: ref.watch(clockProvider),
  ),
);

final invitationServiceProvider = Provider<InvitationService>(
  (ref) => InvitationService(ref.watch(_contactsApiProvider)),
);

/// The people in the phone's contacts, read each time SCR-17 opens.
final phoneContactListProvider = FutureProvider.autoDispose<List<PhoneContact>>(
  (ref) => ref.watch(phoneContactsProvider).all(),
);
