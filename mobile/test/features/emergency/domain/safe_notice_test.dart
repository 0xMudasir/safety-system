import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/app_database.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/platform/sms_sender.dart';
import 'package:safetysystem/features/emergency/data/safe_audience_store.dart';
import 'package:safetysystem/features/emergency/domain/safe_notice.dart';
import 'package:safetysystem/features/emergency/presentation/localized_safe_texts.dart';

import '../../../support/database_rows.dart';
import '../../../support/fake_connectivity_monitor.dart';
import '../../../support/fake_sms_sender.dart';
import '../../../support/recording_logger.dart';

void main() {
  late AppDatabase database;
  late FakeConnectivityMonitor connectivity;
  late FakeSmsSender sms;
  late RecordingLogger logger;
  late SafeNotice notice;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    connectivity = FakeConnectivityMonitor(connected: false);
    sms = FakeSmsSender();
    logger = RecordingLogger();
    notice = SafeNotice(
      connectivity: connectivity,
      audience: SafeAudienceStore(database),
      sms: sms,
      texts: const LocalizedSafeTexts(),
      logger: logger,
    );
    await database
        .into(database.users)
        .insert(aUser(language: AppLanguage.urdu));
  });
  tearDown(() async {
    await connectivity.close();
    await database.close();
  });

  Future<void> addContact(TrustedContactsCompanion contact) =>
      database.into(database.trustedContacts).insert(contact);

  /// Two contacts who get the alerts, added in this order.
  Future<void> addTwoSosContacts() async {
    await addContact(
      aContact(
        id: 'contact-2',
        name: 'Hina',
        phoneNumber: '+923002222222',
        invitedAt: testTime.add(const Duration(minutes: 1)),
      ),
    );
    await addContact(
      aContact(id: 'contact-1', name: 'Ali', phoneNumber: '+923001111111'),
    );
  }

  final urduSafeSms = lookupAppLocalizations(AppLanguage.urdu.locale)
      .userSafeSms('Ayesha Khan');

  group('SafeNotice (FR-1, BR-5, BR-6, BR-18, CLAUDE.md §4.4)', () {
    test('FR-1 BR-5 offline, each active contact selected for SOS sharing gets '
        "an SMS in the user's language", () async {
      await addTwoSosContacts();

      await notice.send(testUserId);

      expect(sms.sent, [
        (phoneNumber: '+923001111111', text: urduSafeSms),
        (phoneNumber: '+923002222222', text: urduSafeSms),
      ]);
    });

    test('BR-6 BR-18 contacts who are not active, or have SOS alerts off, '
        "and other users' contacts get nothing", () async {
      await addContact(
        aContact(
          id: 'contact-1',
          phoneNumber: '+923001111111',
          status: ContactStatus.invitePending,
        ),
      );
      await addContact(
        aContact(
          id: 'contact-2',
          phoneNumber: '+923002222222',
          sosSharing: false,
        ),
      );
      await addContact(
        aContact(
          id: 'contact-3',
          ownerUserId: 'user-2',
          phoneNumber: '+923003333333',
        ),
      );

      await notice.send(testUserId);

      expect(sms.sent, isEmpty);
    });

    test('FR-1 online, nothing is sent from the phone: the backend tells the '
        'contacts by push (API-12)', () async {
      await addTwoSosContacts();
      connectivity.connect();

      await notice.send(testUserId);

      expect(sms.sent, isEmpty);
    });

    test('FR-49 when the phone cannot tell if it is online, the contacts are '
        'told by SMS, and the failure is logged', () async {
      await addTwoSosContacts();
      connectivity
        ..connect()
        ..failReads();

      await notice.send(testUserId);

      expect(sms.sent, hasLength(2));
      expect(logger.entries.single.$1, LogLevel.error);
    });

    test('UC-08 E3 an SMS that is not sent does not stop the others, and is '
        'logged', () async {
      await addTwoSosContacts();
      sms.outcome = SmsOutcome.failed;

      await notice.send(testUserId);

      expect(sms.sent, hasLength(2));
      expect(logger.entries, [
        (LogLevel.warn, '2 of 2 "user is safe" SMS were not sent'),
      ]);
    });

    test('UC-08 E3 an SMS the user cancels, as in the message composer, '
        'counts as not sent', () async {
      await addTwoSosContacts();
      sms.outcome = SmsOutcome.cancelled;

      await notice.send(testUserId);

      expect(logger.entries, [
        (LogLevel.warn, '2 of 2 "user is safe" SMS were not sent'),
      ]);
    });

    test('FR-1 with no profile on the phone, nothing is sent, and it is '
        'logged', () async {
      await addTwoSosContacts();

      await notice.send('user-without-profile');

      expect(sms.sent, isEmpty);
      expect(logger.entries.single.$1, LogLevel.warn);
    });

    test(
      'SEC-8 no phone number or message text is written to the log',
      () async {
        await addTwoSosContacts();
        sms.outcome = SmsOutcome.failed;

        await notice.send(testUserId);

        for (final (_, message) in logger.entries) {
          expect(message, isNot(contains('+92300')));
          expect(message, isNot(contains('Ayesha')));
        }
      },
    );
  });
}
