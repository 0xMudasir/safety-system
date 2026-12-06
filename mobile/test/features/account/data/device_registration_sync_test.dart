import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/sync/queue_processor.dart';
import 'package:safetysystem/core/sync/queued_operation_store.dart';
import 'package:safetysystem/core/sync/sync_queue.dart';
import 'package:safetysystem/features/account/data/device_registration_sync.dart';

import '../../../support/database_rows.dart';
import '../../../support/fake_account_backend.dart';
import '../../../support/fake_backend.dart';
import '../../../support/fake_clock.dart';
import '../../../support/fake_connectivity_monitor.dart';
import '../../../support/fake_timers.dart';
import '../../../support/recording_logger.dart';

void main() {
  late AppDatabase database;
  late FakeBackend backend;
  late FakeConnectivityMonitor connectivity;
  late SyncQueue queue;
  late DeviceRegistrationSync registration;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    backend = FakeBackend();
    connectivity = FakeConnectivityMonitor(connected: false);
    final clock = FakeClock(testTime);
    final logger = RecordingLogger();
    final store = QueuedOperationStore(database);
    queue = SyncQueue(
      store: store,
      processor: QueueProcessor(
        store: store,
        apiClient: backend,
        clock: clock,
        logger: logger,
      ),
      connectivity: connectivity,
      clock: clock,
      logger: logger,
      startTimer: FakeTimers().start,
    );
    await queue.start();
    registration = DeviceRegistrationSync(
      database: database,
      queue: queue,
      device: testDevice,
    );
  });
  tearDown(() async {
    await queue.dispose();
    await connectivity.close();
    await database.close();
  });

  group('DeviceRegistrationSync (API-03, SI-2, FR-44)', () {
    test('API-03 SI-2 the push ID is queued as PUT /me with the profile kept '
        'on the phone and this phone\'s details', () async {
      await database
          .into(database.users)
          .insert(aUser(language: AppLanguage.urdu));

      final sent = await registration.send(testUserId, 'installation-id-1');

      expect(sent, isTrue);
      final row = await database.select(database.queuedOperations).getSingle();
      expect(row.id, profileOperationId(testUserId));
      expect(row.type, OperationType.settingsChange);
      expect(row.priority, OperationPriority.normal);

      connectivity.connect();
      await queue.idle;
      final request = backend.received.single;
      expect(request.method, HttpMethod.put);
      expect(request.path, '/me');
      expect(request.body, {
        'name': 'Ayesha Khan',
        'phoneNumber': testPhoneNumber,
        'language': 'ur',
        'fcmToken': 'installation-id-1',
        'platform': 'android',
        'appVersion': '0.1.0+1',
      });
    });

    test('FR-44 a newer push ID replaces one still waiting, and each user '
        'has their own', () async {
      await database.into(database.users).insert(aUser());
      await database.into(database.users).insert(aUser(id: 'user-2'));

      await registration.send(testUserId, 'installation-id-1');
      await registration.send(testUserId, 'installation-id-2');
      await registration.send('user-2', 'installation-id-2');

      final rows = await database.select(database.queuedOperations).get();
      expect(rows.map((row) => row.id), [
        profileOperationId(testUserId),
        profileOperationId('user-2'),
      ]);
      connectivity.connect();
      await queue.idle;
      expect(backend.received.map((request) => request.body!['fcmToken']), [
        'installation-id-2',
        'installation-id-2',
      ]);
    });

    test('API-03 without a profile on the phone, nothing is queued', () async {
      final sent = await registration.send(testUserId, 'installation-id-1');

      expect(sent, isFalse);
      expect(await database.select(database.queuedOperations).get(), isEmpty);
    });
  });
}
