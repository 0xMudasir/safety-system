import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/features/alerts/data/alert_store.dart';
import 'package:safetysystem/features/alerts/domain/alert_sources.dart';
import 'package:safetysystem/features/alerts/domain/emergency_alert.dart';
import 'package:safetysystem/features/emergency/data/incident_store.dart';

import '../../../support/database_rows.dart';

void main() {
  late AppDatabase database;
  late AlertStore store;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    store = AlertStore(database);
    await database.into(database.users).insert(aUser());
    await database.into(database.incidents).insert(anIncident());
  });
  tearDown(() => database.close());

  Future<void> addContact(TrustedContactsCompanion contact) =>
      database.into(database.trustedContacts).insert(contact);

  /// [contactId]'s alert about incident-1, as the phone keeps it.
  EmergencyAlert alert({
    required String id,
    String contactId = 'contact-1',
    AlertChannel channel = AlertChannel.push,
    AlertStatus status = AlertStatus.successful,
    String? failureReason,
  }) => EmergencyAlert(
    id: id,
    incidentId: 'incident-1',
    trustedContactId: contactId,
    channel: channel,
    status: status,
    attemptCount: 1,
    createdAt: testTime,
    lastAttemptAt: testTime,
    failureReason: failureReason,
  );

  Future<List<EmergencyAlertRow>> rows() =>
      database.select(database.emergencyAlerts).get();

  group('AlertStore sender (CI-5)', () {
    test("CI-5 the name and language of the incident's user", () async {
      await database
          .into(database.users)
          .insert(
            aUser(
              id: 'user-2',
              language: AppLanguage.urdu,
            ).copyWith(name: const Value('Sara Malik')),
          );
      await database
          .into(database.incidents)
          .insert(
            anIncident(id: 'incident-2')
                .copyWith(userId: const Value('user-2')),
          );

      final sender = await store.senderOf('incident-2');

      expect(sender?.userName, 'Sara Malik');
      expect(sender?.language, AppLanguage.urdu);
      expect((await store.senderOf('incident-1'))?.userName, 'Ayesha Khan');
    });

    test('CI-5 no one for an incident that is not on the phone', () async {
      expect(await store.senderOf('incident-9'), isNull);
    });
  });

  group('AlertStore recipients (BR-6, BR-18)', () {
    test("BR-6 BR-18 the incident's user's active contacts selected for SOS "
        'sharing, in the order they were added', () async {
      await database.into(database.users).insert(aUser(id: 'user-2'));
      await addContact(
        aContact(
          id: 'contact-2',
          phoneNumber: '+923002222222',
          invitedAt: testTime.add(const Duration(minutes: 1)),
        ),
      );
      await addContact(aContact(phoneNumber: '+923001111111'));
      await addContact(
        aContact(
          id: 'contact-3',
          phoneNumber: '+923003333333',
          sosSharing: false,
        ),
      );
      await addContact(
        aContact(
          id: 'contact-4',
          phoneNumber: '+923004444444',
          status: ContactStatus.invitePending,
        ),
      );
      await addContact(aContact(id: 'contact-5', ownerUserId: 'user-2'));

      expect(await store.recipientsOf('incident-1'), const [
        AlertRecipient(
          trustedContactId: 'contact-1',
          phoneNumber: '+923001111111',
        ),
        AlertRecipient(
          trustedContactId: 'contact-2',
          phoneNumber: '+923002222222',
        ),
      ]);
    });

    test('FR-22 no one for an incident that is not on the phone', () async {
      await addContact(aContact());

      expect(await store.recipientsOf('incident-9'), isEmpty);
    });
  });

  group('AlertStore latest location (FR-24)', () {
    Future<void> addLocation(
      String id, {
      required Duration after,
      String incidentId = 'incident-1',
      double? latitude = 33.6844,
    }) => database
        .into(database.evidence)
        .insert(
          EvidenceCompanion.insert(
            id: id,
            incidentId: incidentId,
            type: EvidenceType.location,
            latitude: Value(latitude),
            longitude: Value(latitude == null ? null : 73.0479),
            accuracyMeters: Value(latitude == null ? null : 12),
            locationAvailable: Value(latitude != null),
            recordedAt: testTime.add(after),
          ),
        );

    test('FR-24 the newest location the phone took for the incident', () async {
      await addLocation('location-1', after: Duration.zero);
      await addLocation(
        'location-2',
        after: const Duration(minutes: 1),
        latitude: 33.7,
      );

      expect(
        await store.latestLocationOf('incident-1'),
        LocationFix(
          latitude: 33.7,
          longitude: 73.0479,
          accuracyMeters: 12,
          recordedAt: testTime.add(const Duration(minutes: 1)),
        ),
      );
    });

    test('FR-24 a newer location that was unavailable is passed over for the '
        'latest one the phone had', () async {
      await addLocation('location-1', after: Duration.zero);
      await addLocation(
        'location-2',
        after: const Duration(minutes: 1),
        latitude: null,
      );

      expect(
        (await store.latestLocationOf('incident-1'))?.recordedAt,
        testTime,
      );
    });

    test(
      'FR-24 a typed detail is not a location, even with coordinates',
      () async {
        await addLocation('location-1', after: Duration.zero);
        await database
            .into(database.evidence)
            .insert(
              EvidenceCompanion.insert(
                id: 'detail-1',
                incidentId: 'incident-1',
                type: EvidenceType.textDetail,
                latitude: const Value(33.7),
                longitude: const Value(73.1),
                accuracyMeters: const Value(5),
                detailText: const Value('Typed detail'),
                recordedAt: testTime.add(const Duration(minutes: 1)),
              ),
            );

        expect(
          (await store.latestLocationOf('incident-1'))?.recordedAt,
          testTime,
        );
      },
    );

    test('FR-24 a location saved in local time reads back in UTC', () async {
      await database
          .into(database.evidence)
          .insert(
            EvidenceCompanion.insert(
              id: 'location-1',
              incidentId: 'incident-1',
              type: EvidenceType.location,
              latitude: const Value(33.6844),
              longitude: const Value(73.0479),
              accuracyMeters: const Value(12),
              locationAvailable: const Value(true),
              recordedAt: testTime.toLocal(),
            ),
          );

      final recordedAt = (await store.latestLocationOf('incident-1'))
          ?.recordedAt;
      expect(recordedAt?.isUtc, isTrue);
      expect(recordedAt, testTime);
    });

    test('FR-24 none before the phone has a location, and none from another '
        'incident', () async {
      await database
          .into(database.incidents)
          .insert(anIncident(id: 'incident-2'));
      await addLocation(
        'location-1',
        after: Duration.zero,
        incidentId: 'incident-2',
      );

      expect(await store.latestLocationOf('incident-1'), isNull);
    });
  });

  group('AlertStore alerts (FR-27, D-017)', () {
    setUp(() async {
      await addContact(aContact());
      await addContact(aContact(id: 'contact-2', phoneNumber: '+923002222222'));
    });

    test('FR-27 keeps an alert with all its fields', () async {
      await store.save(
        alert(
          id: 'sms-1',
          channel: AlertChannel.sms,
          status: AlertStatus.failed,
          failureReason: SmsFailureReason.notSent,
        ),
      );

      final row = (await rows()).single;
      expect(row.id, 'sms-1');
      expect(row.incidentId, 'incident-1');
      expect(row.trustedContactId, 'contact-1');
      expect(row.channel, AlertChannel.sms);
      expect(row.status, AlertStatus.failed);
      expect(row.attemptCount, 1);
      expect(row.lastAttemptAt, testTime);
      expect(row.failureReason, SmsFailureReason.notSent);
      expect(row.createdAt, testTime);
    });

    test('D-017 a later alert for the same contact replaces the earlier one, '
        'ID included, and the others stay', () async {
      await store.save(alert(id: 'server-1', status: AlertStatus.failed));
      await store.save(alert(id: 'server-2', contactId: 'contact-2'));

      await store.save(alert(id: 'sms-1', channel: AlertChannel.sms));

      final kept = {for (final row in await rows()) row.id: row};
      expect(kept.keys, unorderedEquals(['sms-1', 'server-2']));
      expect(kept['sms-1']?.channel, AlertChannel.sms);
      expect(kept['sms-1']?.status, AlertStatus.successful);
      expect(kept['server-2']?.trustedContactId, 'contact-2');
    });

    test('FR-27 saving the same alert again updates it', () async {
      await store.save(
        alert(
          id: 'sms-1',
          channel: AlertChannel.sms,
          status: AlertStatus.pending,
        ),
      );

      await store.save(alert(id: 'sms-1', channel: AlertChannel.sms));

      expect((await rows()).single.status, AlertStatus.successful);
    });

    test('FR-27 the Emergency active screen shows the SMS in place of the '
        'failed push', () async {
      await store.save(alert(id: 'server-1', status: AlertStatus.failed));
      await store.save(alert(id: 'sms-1', channel: AlertChannel.sms));

      final overview = await IncidentStore(database)
          .watchOverview(testUserId, 'incident-1')
          .first;

      final shown = overview.alerts.first;
      expect(shown.channel, AlertChannel.sms);
      expect(shown.status, AlertStatus.successful);
    });

    test("FR-25 FR-27 reads back each contact's alert about the incident as "
        'kept, and none about another', () async {
      final failed = alert(
        id: 'sms-1',
        channel: AlertChannel.sms,
        status: AlertStatus.retrying,
        failureReason: SmsFailureReason.notSent,
      );
      final pushed = alert(id: 'server-2', contactId: 'contact-2');
      await store.save(failed);
      await store.save(pushed);
      await database
          .into(database.incidents)
          .insert(anIncident(id: 'incident-2'));
      await database
          .into(database.emergencyAlerts)
          .insert(anAlert(id: 'other-1', incidentId: 'incident-2'));

      expect(
        await store.alertsOf('incident-1'),
        unorderedEquals([failed, pushed]),
      );
      expect(await store.alertsOf('incident-9'), isEmpty);
    });

    test('FR-27 an alert saved in local time reads back in UTC', () async {
      final local = DateTime(2026, 12, 9, 14, 30);
      await store.save(
        EmergencyAlert(
          id: 'sms-1',
          incidentId: 'incident-1',
          trustedContactId: 'contact-1',
          channel: AlertChannel.sms,
          status: AlertStatus.successful,
          attemptCount: 1,
          createdAt: local,
          lastAttemptAt: local,
        ),
      );

      final kept = (await store.alertsOf('incident-1')).single;
      expect(kept.createdAt.isUtc, isTrue);
      expect(kept.lastAttemptAt?.isUtc, isTrue);
      expect(kept.createdAt, local.toUtc());
    });
  });
}
