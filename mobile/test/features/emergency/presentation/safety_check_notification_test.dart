import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/platform/local_notifications.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/domain/safety_check.dart';
import 'package:safetysystem/features/emergency/presentation/safety_check_notification.dart';

import '../../../support/database_rows.dart';
import '../../../support/recording_notifications.dart';

SafetyCheckPending _pending(RiskEventReason reason) => SafetyCheckPending(
  check: SafetyCheck(id: 'check-1', reason: reason, occurredAt: testTime),
  deadline: testTime.add(const Duration(seconds: 60)),
);

void main() {
  late RecordingNotifications notifications;

  setUp(() => notifications = RecordingNotifications());

  SafetyCheckNotification noticeIn(AppLanguage language) =>
      SafetyCheckNotification(
        notifications,
        lookupAppLocalizations(language.locale),
      );

  group('SafetyCheckNotification (FR-5, UI-6)', () {
    test('FR-5 the notification asks if the user is safe, with the reason, on '
        'the safety check channel', () async {
      await noticeIn(AppLanguage.english)
          .show(_pending(RiskEventReason.riskThreshold));

      final notification = notifications.shown.single;
      expect(notification.id, notificationIdFor('check-1'));
      expect(notification.channel, NotificationChannel.safetyChecks);
      expect(notification.channelName, 'Safety checks');
      expect(notification.title, 'Are you safe?');
      expect(
        notification.body,
        'Something seems different from your usual routine. Open PINGO to '
        'answer, or help is sent automatically.',
      );
    });

    test('FR-19 each reason has its own words', () async {
      final notice = noticeIn(AppLanguage.english);

      await notice.show(_pending(RiskEventReason.routeDeviation));
      await notice.show(_pending(RiskEventReason.journeyDelay));

      expect(
        notifications.shown.map((shown) => shown.body),
        everyElement(contains('Open PINGO')),
      );
      expect(notifications.shown[0].body, startsWith("You've left"));
      expect(notifications.shown[1].body, startsWith('Your journey'));
    });

    test('UI-6 in Urdu, the notification is in Urdu', () async {
      await noticeIn(AppLanguage.urdu)
          .show(_pending(RiskEventReason.riskThreshold));

      final notification = notifications.shown.single;
      expect(notification.title, 'کیا آپ محفوظ ہیں؟');
      expect(notification.channelName, 'حفاظتی جانچ');
    });

    test('FR-5 an answered check takes its own notification away', () async {
      final notice = noticeIn(AppLanguage.english);
      final pending = _pending(RiskEventReason.riskThreshold);
      await notice.show(pending);

      await notice.clear(pending.check);

      expect(notifications.cancelled, [notifications.shown.single.id]);
    });
  });
}
