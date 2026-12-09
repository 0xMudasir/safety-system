import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/platform/ongoing_notice.dart';
import 'package:safetysystem/core/platform/power_button.dart';
import 'package:safetysystem/features/emergency/domain/power_button_sos_service.dart';

import '../../../support/fake_power_button.dart';
import '../../../support/recording_logger.dart';

const _notice = OngoingNotice(
  title: 'Power-button SOS is on',
  text: 'Press the power button 3 times within 3 seconds to start SOS.',
  channelName: 'Power-button SOS',
  channelDescription: 'Shows while PINGO listens for the power button.',
);

void main() {
  late FakePowerButton button;
  late RecordingLogger logger;
  late PowerButtonSosService service;

  setUp(() {
    button = FakePowerButton();
    logger = RecordingLogger();
    service = PowerButtonSosService(button: button, logger: logger);
  });

  /// Hears the presses; counts each emergency started.
  ({List<void> started, StreamSubscription<Duration> presses}) listen({
    bool mayStart = true,
  }) {
    final started = <void>[];
    final presses = service.listen(
      mayStart: () => mayStart,
      startEmergency: () async => started.add(null),
    );
    addTearDown(presses.cancel);
    return (started: started, presses: presses);
  }

  Future<void> press(List<int> milliseconds) async {
    for (final at in milliseconds) {
      button.press(Duration(milliseconds: at));
    }
    await pumpEventQueue();
  }

  group('PowerButtonSosService (FR-2, UC-03, D-037)', () {
    test('FR-2 at start-up, an off switch is read and nothing else', () async {
      expect(await service.start(_notice), isFalse);
      expect(button.calls, [PowerButtonMethod.isOn]);
    });

    test(
      'FR-2 at start-up, an on switch listens again with the notice',
      () async {
        button.on = true;

        expect(await service.start(_notice), isTrue);
        expect(button.notices, [_notice]);
      },
    );

    test(
      'CLAUDE.md §7 a phone without the power button is never asked',
      () async {
        service = PowerButtonSosService(
          button: FakePowerButton(isAvailable: false),
          logger: logger,
        );

        expect(service.isAvailable, isFalse);
        expect(await service.start(_notice), isNull);
        expect(await service.turnOffAtSignOut(), isFalse);
      },
    );

    test(
      'UC-03 E1 a switch that cannot be read is unknown, and logged',
      () async {
        button.failNext = const PowerButtonFailure('no channel');

        expect(await service.start(_notice), isNull);
        expect(logger.entries.single.$1, LogLevel.error);
      },
    );

    test('FR-2 a failure to listen again is logged, and it stays on', () async {
      button.on = true;
      await service.start(_notice);
      button.failNext = const PowerButtonFailure('not_started');

      await service.keepListening(_notice);

      expect(button.on, isTrue);
      expect(logger.entries.single.$1, LogLevel.error);
    });

    test('FR-2 the switch is turned on and off, each logged', () async {
      await service.turnOn(_notice);
      expect(button.on, isTrue);
      await service.turnOff();
      expect(button.on, isFalse);

      expect(logger.entries, [
        (LogLevel.info, 'Power-button SOS turned on'),
        (LogLevel.info, 'Power-button SOS turned off'),
      ]);
    });

    test('FR-2 a refused change throws for SCR-27', () {
      button.failNext = const PowerButtonFailure('not_started');

      expect(service.turnOn(_notice), throwsA(isA<PowerButtonFailure>()));
    });

    test('SEC-1 sign-out turns it off; a failure is logged', () async {
      button.on = true;
      expect(await service.turnOffAtSignOut(), isTrue);
      expect(button.on, isFalse);

      button
        ..on = true
        ..failNext = const PowerButtonFailure('no channel');
      expect(await service.turnOffAtSignOut(), isFalse);
      expect(button.on, isTrue);
      expect(logger.entries.last.$1, LogLevel.error);
    });

    test('UC-03 the pattern starts the emergency, once per pattern', () async {
      final hearing = listen();

      await press([1000, 1500, 2000, 2500, 3000, 3500]);

      expect(hearing.started, hasLength(2));
    });

    test('A5.9 presses spread over the whole 3 seconds start it', () async {
      final hearing = listen();

      await press([1000, 2500, 4000]);

      expect(hearing.started, hasLength(1));
    });

    test('UC-03 E2 presses that do not match start nothing', () async {
      final hearing = listen();

      await press([1000, 2500, 4001, 8000]);

      expect(hearing.started, isEmpty);
    });

    test('UC-03 before sign-in or onboarding, the pattern is ignored and '
        'logged', () async {
      final hearing = listen(mayStart: false);

      await press([1000, 1500, 2000]);

      expect(hearing.started, isEmpty);
      expect(logger.entries.single.$1, LogLevel.warn);
    });

    test('HI-2 a failing press channel is logged', () async {
      listen();

      button.breakPresses();
      await pumpEventQueue();

      expect(logger.entries.single.$1, LogLevel.error);
    });
  });
}
