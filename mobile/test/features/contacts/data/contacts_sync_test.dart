import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/sync/queue_processor.dart';
import 'package:safetysystem/core/sync/queued_operation_store.dart';
import 'package:safetysystem/core/sync/sync_queue.dart';
import 'package:safetysystem/features/contacts/data/contacts_sync.dart';
import 'package:safetysystem/features/contacts/domain/contact_failure.dart';
import 'package:safetysystem/features/contacts/domain/trusted_contact.dart';

import '../../../support/database_rows.dart';
import '../../../support/fake_backend.dart';
import '../../../support/fake_clock.dart';
import '../../../support/fake_connectivity_monitor.dart';
import '../../../support/recording_logger.dart';

const _contact = TrustedContact(
  id: 'c-1',
  name: 'Bilal Ahmed',
  phoneNumber: '+923334567890',
  status: ContactStatus.invitePending,
  sosSharing: false,
  voiceAuthorized: true,
);

void main() {
  late AppDatabase database;
  late RecordingLogger logger;
  late SyncQueue queue;
  late QueuedContactsSync sync;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    logger = RecordingLogger();
    final store = QueuedOperationStore(database);
    final clock = FakeClock(testTime);
    queue = SyncQueue(
      store: store,
      processor: QueueProcessor(
        store: store,
        apiClient: FakeBackend(),
        clock: clock,
        logger: logger,
      ),
      // Offline, so the operations stay in the queue for the test to read.
      connectivity: FakeConnectivityMonitor(connected: false),
      clock: clock,
      logger: logger,
    );
    sync = QueuedContactsSync(queue: queue, logger: logger);
  });
  tearDown(() async {
    await queue.dispose();
    await database.close();
  });

  Future<List<QueuedOperationRow>> rows() =>
      database.select(database.queuedOperations).get();

  group('QueuedContactsSync (FR-44, UC-13 4a)', () {
    test(
      'UC-13 4a an edit is queued as API-07 with the contact\'s settings',
      () async {
        await sync.put(_contact);

        final row = (await rows()).single;
        expect(row.id, 'contact:c-1');
        expect(row.type, OperationType.contactChange);
        expect(row.priority, OperationPriority.normal);
        final request = ApiRequest.fromJson(jsonDecode(row.payload));
        expect(request.method, HttpMethod.put);
        expect(request.path, '/contacts/c-1');
        expect(request.body, {
          'contactName': 'Bilal Ahmed',
          'phoneNumber': '+923334567890',
          'sosSharing': false,
          'voiceAuthorized': true,
        });
      },
    );

    test(
      'FR-44 a removal replaces a change still waiting, as API-08',
      () async {
        await sync.put(_contact);
        await sync.remove('c-1');

        final row = (await rows()).single;
        final request = ApiRequest.fromJson(jsonDecode(row.payload));
        expect(request.method, HttpMethod.delete);
        expect(request.path, '/contacts/c-1');
      },
    );

    test('FR-44 tells whether a contact\'s change is still waiting', () async {
      expect(await sync.isWaiting('c-1'), isFalse);

      await sync.remove('c-1');

      expect(await sync.isWaiting('c-1'), isTrue);
      expect(await sync.isWaiting('c-2'), isFalse);
    });

    test(
      'FR-44 a change that cannot be queued is logged and reported',
      () async {
        await database.customStatement(
          'CREATE TRIGGER storage_full BEFORE INSERT ON queued_operations '
          "BEGIN SELECT RAISE(ABORT, 'database or disk is full'); END",
        );

        await expectLater(
          sync.put(_contact),
          throwsA(ContactFailure.unexpected),
        );
        expect(logger.entries.single.$1, LogLevel.error);
      },
    );
  });
}
