import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/l10n/language_controller.dart';
import 'package:safetysystem/core/platform/ongoing_notice.dart';
import 'package:safetysystem/features/emergency/presentation/background_location_notice.dart';

void main() {
  group('The background location notice (FR-3, UI-6, D-043)', () {
    test('FR-3 it says nothing of an emergency', () {
      const notice = OngoingNotice(
        title: 'PINGO is running',
        text: 'Tap to open the app.',
        channelName: 'Background activity',
        channelDescription: 'Shows while PINGO works in the background.',
      );
      expect(
        backgroundLocationNoticeOf(
          lookupAppLocalizations(AppLanguage.english.locale),
        ),
        notice,
      );
      for (final text in notice.arguments.values) {
        expect(text.toLowerCase(), isNot(contains('emergency')));
        expect(text.toLowerCase(), isNot(contains('location')));
      }
    });

    test('UI-6 it follows the language the user chose', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(languageProvider.notifier).choose(AppLanguage.urdu);

      expect(
        container.read(backgroundLocationNoticeProvider),
        backgroundLocationNoticeOf(
          lookupAppLocalizations(AppLanguage.urdu.locale),
        ),
      );
      expect(
        container.read(backgroundLocationNoticeProvider).title,
        isNot(
          backgroundLocationNoticeOf(
            lookupAppLocalizations(AppLanguage.english.locale),
          ).title,
        ),
      );
    });
  });
}
