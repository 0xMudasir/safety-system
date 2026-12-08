import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/l10n/language_controller.dart';
import 'package:safetysystem/core/platform/power_button.dart';
import 'package:safetysystem/features/emergency/presentation/power_button_notice.dart';

void main() {
  group('The power-button SOS notice (FR-2, UI-6, A5.9)', () {
    test('A5.9 it says the pattern that starts SOS', () {
      expect(
        powerButtonNoticeOf(lookupAppLocalizations(AppLanguage.english.locale)),
        const PowerButtonNotice(
          title: 'Power-button SOS is on',
          text: 'Press the power button 3 times within 3 seconds to start SOS.',
          channelName: 'Power-button SOS',
          channelDescription: 'Shows while PINGO listens for the power button.',
        ),
      );
    });

    test('UI-6 it follows the language the user chose', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(languageProvider.notifier).choose(AppLanguage.urdu);

      final urdu = lookupAppLocalizations(AppLanguage.urdu.locale);
      expect(
        container.read(powerButtonNoticeProvider).title,
        urdu.powerButtonNoticeTitle,
      );
      expect(
        container.read(powerButtonNoticeProvider).text,
        urdu.powerButtonNoticeText(3, 3),
      );
    });
  });
}
