import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/platform/location_source.dart';
import 'package:safetysystem/core/platform/sms_sender.dart';
import 'package:safetysystem/features/alerts/domain/alert_sms.dart';
import 'package:safetysystem/features/alerts/domain/alert_sources.dart';
import 'package:safetysystem/features/emergency/domain/incident.dart';

import '../../../support/database_rows.dart';
import '../../../support/fake_location_source.dart';
import '../../../support/fake_sms_sender.dart';
import '../../../support/recording_local_alerts.dart';
import '../../../support/recording_logger.dart';

typedef _AskedText = ({
  AppLanguage language,
  String userName,
  LocationFix? location,
});

/// Answers "Alert 1", "Alert 2"... and keeps what each text was asked for.
final class _RecordingTexts implements AlertTexts {
  final asked = <_AskedText>[];

  @override
  String emergency({
    required AppLanguage language,
    required String userName,
    required LocationFix? location,
  }) {
    asked.add((language: language, userName: userName, location: location));
    return 'Alert ${asked.length}';
  }
}

const _ali = AlertRecipient(
  trustedContactId: 'contact-1',
  phoneNumber: '+923001111111',
);

void main() {
  final incident = Incident(
    id: 'incident-1',
    trigger: IncidentTrigger.manual,
    startedAt: testTime,
  );
  final keptFix = LocationFix(
    latitude: 33.6844,
    longitude: 73.0479,
    accuracyMeters: 12,
    recordedAt: testTime,
  );
  final lastKnownFix = LocationFix(
    latitude: 33.7,
    longitude: 73.1,
    accuracyMeters: 40,
    recordedAt: testTime.subtract(const Duration(minutes: 20)),
  );

  late RecordingLocalAlerts local;
  late FakeLocationSource location;
  late FakeSmsSender sms;
  late _RecordingTexts texts;
  late RecordingLogger logger;
  late AlertSms alertSms;

  setUp(() {
    local = RecordingLocalAlerts();
    location = FakeLocationSource();
    sms = FakeSmsSender();
    texts = _RecordingTexts();
    logger = RecordingLogger();
    alertSms = AlertSms(
      local: local,
      location: location,
      sms: sms,
      texts: texts,
      logger: logger,
    );
  });

  group('AlertSms (FR-23, CI-5)', () {
    test('FR-23 CI-5 the SMS goes to the contact, in the user\'s name, with '
        'the newest location kept for the emergency', () async {
      local.location = keptFix;
      location.lastKnownFix = lastKnownFix;

      final outcome = await alertSms.send(incident, _ali);

      expect(outcome, SmsOutcome.sent);
      expect(sms.sent, [(phoneNumber: '+923001111111', text: 'Alert 1')]);
      expect(texts.asked, [
        (
          language: AppLanguage.english,
          userName: 'Sara Owner',
          location: keptFix,
        ),
      ]);
      expect(location.lastKnownReads, 0);
      expect(logger.entries, isEmpty);
    });

    test('FR-23 PER-4 before a location is kept, the last location the phone '
        'found goes, without waiting for a new one', () async {
      location.lastKnownFix = lastKnownFix;

      await alertSms.send(incident, _ali);

      expect(texts.asked.single.location, lastKnownFix);
      expect(location.timeLimits, isEmpty);
    });

    test('FR-23 with no location at all, the SMS says it isn\'t '
        'available', () async {
      await alertSms.send(incident, _ali);

      expect(texts.asked.single.location, isNull);
      expect(sms.sent, hasLength(1));
    });

    test('BR-14 SEC-8 a kept location the phone can\'t read never holds the '
        'SMS back, and the log holds no location', () async {
      local.failLocation = true;
      location.lastKnownFix = lastKnownFix;

      final outcome = await alertSms.send(incident, _ali);

      expect(outcome, SmsOutcome.sent);
      expect(texts.asked.single.location, lastKnownFix);
      expect(logger.entries, [
        (LogLevel.error, 'The location for the alert SMS could not be read'),
      ]);
    });

    test('UI-6 the SMS is in the language of the user\'s profile', () async {
      local.sender = const AlertSender(
        userName: 'Ayesha Khan',
        language: AppLanguage.urdu,
      );

      await alertSms.send(incident, _ali);

      expect(texts.asked.single.language, AppLanguage.urdu);
      expect(texts.asked.single.userName, 'Ayesha Khan');
    });

    test('FR-27 the phone\'s answer is passed on', () async {
      for (final answer in SmsOutcome.values) {
        sms.outcome = answer;

        expect(await alertSms.send(incident, _ali), answer);
      }
    });

    test('FR-23 without the user\'s profile on the phone no SMS can be '
        'written, so it counts as not sent', () async {
      local.sender = null;

      expect(await alertSms.send(incident, _ali), SmsOutcome.failed);
      expect(sms.sent, isEmpty);
      expect(logger.entries, [
        (LogLevel.warn, 'No profile on the phone to write the alert SMS'),
      ]);
    });

    test('FR-23 an SMS can go only when the phone says so, and a phone that '
        'can\'t tell throws, so the alerts try anyway', () async {
      expect(await alertSms.isAvailable(), isTrue);

      sms.available = false;
      expect(await alertSms.isAvailable(), isFalse);

      sms.availabilityFailure = Exception('No telephony state.');
      await expectLater(alertSms.isAvailable(), throwsException);
    });
  });
}
