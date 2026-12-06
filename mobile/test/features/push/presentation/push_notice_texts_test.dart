import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/features/push/domain/received_push.dart';
import 'package:safetysystem/features/push/presentation/push_notice_texts.dart';

LocalizedPushNoticeTexts _textsIn(AppLanguage language) =>
    LocalizedPushNoticeTexts(lookupAppLocalizations(language.locale));

const _alert = ReceivedPush(
  event: PushEvent.emergencyAlert,
  incidentId: 'incident-1',
  ownerName: 'Ayesha Khan',
);

const _safe = ReceivedPush(
  event: PushEvent.userSafe,
  incidentId: 'incident-1',
  ownerName: 'Ayesha Khan',
);

void main() {
  group('LocalizedPushNoticeTexts (UI-6, FR-22)', () {
    test('FR-22 an emergency alert names the person who needs help', () {
      final texts = _textsIn(AppLanguage.english);

      expect(texts.title(_alert), 'Ayesha Khan needs help');
      expect(
        texts.body(_alert),
        'They started an emergency and are sharing their location with you.',
      );
    });

    test('FR-1 the notice that the person is safe names them', () {
      final texts = _textsIn(AppLanguage.english);

      expect(texts.title(_safe), 'Ayesha Khan is safe');
      expect(texts.body(_safe), 'They ended their emergency.');
    });

    test('UI-6 the channel is named for the user to see in settings', () {
      final texts = _textsIn(AppLanguage.english);

      expect(texts.channelName, 'Emergency alerts');
      expect(texts.channelDescription, isNotEmpty);
    });

    test('UI-6 every text is in Urdu for an Urdu phone', () {
      final english = _textsIn(AppLanguage.english);
      final urdu = _textsIn(AppLanguage.urdu);

      expect(urdu.title(_alert), contains('Ayesha Khan'));
      expect(urdu.title(_alert), isNot(english.title(_alert)));
      expect(urdu.body(_alert), isNot(english.body(_alert)));
      expect(urdu.title(_safe), contains('Ayesha Khan'));
      expect(urdu.title(_safe), isNot(english.title(_safe)));
      expect(urdu.body(_safe), isNot(english.body(_safe)));
      expect(urdu.channelName, isNot(english.channelName));
      expect(urdu.channelDescription, isNot(english.channelDescription));
    });
  });
}
