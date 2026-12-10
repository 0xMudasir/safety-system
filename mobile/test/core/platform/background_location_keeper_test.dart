import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/platform/background_location_keeper.dart';
import 'package:safetysystem/core/platform/ongoing_notice.dart';

import '../../support/fake_background_location.dart';
import '../../support/recording_logger.dart';

const _english = OngoingNotice(
  title: 'PINGO is running',
  text: 'Tap to open the app.',
  channelName: 'App running',
  channelDescription: 'Shown while PINGO works in the background.',
);

const _urdu = OngoingNotice(
  title: 'PINGO چل رہا ہے',
  text: 'ایپ کھولنے کے لیے ٹیپ کریں۔',
  channelName: 'ایپ چل رہی ہے',
  channelDescription: 'جب PINGO پس منظر میں کام کرے تو دکھایا جاتا ہے۔',
);

void main() {
  late FakeBackgroundLocation background;
  late RecordingLogger logger;
  late OngoingNotice notice;
  late BackgroundLocationKeeper keeper;

  setUp(() {
    background = FakeBackgroundLocation();
    logger = RecordingLogger();
    notice = _english;
    keeper = BackgroundLocationKeeper(
      background: background,
      notice: () => notice,
      logger: logger,
    );
  });

  Future<void> need(BackgroundLocationNeed need, {required bool needed}) {
    keeper.need(need, needed: needed);
    return pumpEventQueue();
  }

  group('BackgroundLocationKeeper (ADR-13, D-043, D-046)', () {
    test('ADR-13 FR-15 it starts with the first need, with the notification '
        'in the language of that moment', () async {
      notice = _urdu;

      await need(BackgroundLocationNeed.journey, needed: true);

      expect(background.running, isTrue);
      expect(background.notices, [_urdu]);
      expect(logger.entries, [
        (LogLevel.info, 'Location in the background started'),
      ]);
    });

    test('D-046 it stays on while the journey or the emergency still needs '
        'it, and stops once neither does', () async {
      await need(BackgroundLocationNeed.journey, needed: true);
      await need(BackgroundLocationNeed.emergency, needed: true);
      expect(background.notices, hasLength(1));

      await need(BackgroundLocationNeed.emergency, needed: false);
      expect(background.running, isTrue);
      expect(background.stops, 0);

      await need(BackgroundLocationNeed.journey, needed: false);
      expect(background.running, isFalse);
      expect(background.stops, 1);
    });

    test(
      'D-046 the emergency ending first or last makes no difference',
      () async {
        await need(BackgroundLocationNeed.emergency, needed: true);
        await need(BackgroundLocationNeed.journey, needed: true);

        await need(BackgroundLocationNeed.journey, needed: false);
        expect(background.running, isTrue);

        await need(BackgroundLocationNeed.emergency, needed: false);
        expect(background.running, isFalse);
      },
    );

    test(
      'D-046 needs told in the same moment are settled together: a '
      'journey going on at start-up is not stopped and started again',
      () async {
        keeper
          ..need(BackgroundLocationNeed.emergency, needed: false)
          ..need(BackgroundLocationNeed.journey, needed: true);
        await pumpEventQueue();

        expect(background.running, isTrue);
        expect(background.notices, hasLength(1));
        expect(background.stops, 0);
      },
    );

    test('D-043 at start-up with nothing needing it, it is stopped, as it '
        'may have been left on', () async {
      background.running = true;

      await need(BackgroundLocationNeed.emergency, needed: false);
      await need(BackgroundLocationNeed.journey, needed: false);

      expect(background.running, isFalse);
      expect(background.stops, 1);
    });

    test('a need told again changes nothing', () async {
      await need(BackgroundLocationNeed.journey, needed: true);
      await need(BackgroundLocationNeed.journey, needed: true);
      await need(BackgroundLocationNeed.journey, needed: false);
      await need(BackgroundLocationNeed.journey, needed: false);

      expect(background.notices, hasLength(1));
      expect(background.stops, 1);
    });

    test('a start the phone refuses is logged, and the next need tries '
        'again', () async {
      background.failNext = true;

      await need(BackgroundLocationNeed.journey, needed: true);
      expect(background.running, isFalse);
      expect(logger.entries.single.$1, LogLevel.error);
      expect(
        logger.entries.single.$2,
        'Location in the background could not start',
      );

      await need(BackgroundLocationNeed.emergency, needed: true);
      expect(background.running, isTrue);
      expect(background.notices, hasLength(1));
    });

    test('a stop the phone refuses is logged', () async {
      await need(BackgroundLocationNeed.journey, needed: true);
      background.failNext = true;

      await need(BackgroundLocationNeed.journey, needed: false);

      expect(logger.entries.last, (
        LogLevel.error,
        'Location in the background could not stop',
      ));
    });

    test(
      'A3.13 on iOS nothing is asked of the phone (paused, D-034)',
      () async {
        background.isAvailable = false;

        await need(BackgroundLocationNeed.journey, needed: true);
        await need(BackgroundLocationNeed.journey, needed: false);

        expect(background.notices, isEmpty);
        expect(background.stops, 0);
        expect(logger.entries, isEmpty);
      },
    );
  });
}
