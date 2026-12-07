import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/platform/location_source.dart';

import '../../support/recording_logger.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = MethodChannel('flutter.baseflow.com/geolocator');
  const timeLimit = Duration(milliseconds: 50);

  late RecordingLogger logger;
  late GeolocatorLocationSource source;

  void phoneAnswers(Future<Object?> Function() answer) =>
      messenger.setMockMethodCallHandler(channel, (call) {
        expect(call.method, 'getCurrentPosition');
        return answer();
      });

  setUp(() {
    logger = RecordingLogger();
    source = GeolocatorLocationSource(logger: logger);
  });
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  group('GeolocatorLocationSource (FR-36, DECISIONS A3.6)', () {
    test('FR-36 gives the location the phone found, timed in UTC', () async {
      final takenAt = DateTime.utc(2026, 12, 7, 22, 31, 5);
      phoneAnswers(
        () async => {
          'latitude': 33.6844,
          'longitude': 73.0479,
          'accuracy': 12.5,
          'timestamp': takenAt.millisecondsSinceEpoch,
        },
      );

      expect(
        await source.current(timeLimit: timeLimit),
        LocationFix(
          latitude: 33.6844,
          longitude: 73.0479,
          accuracyMeters: 12.5,
          recordedAt: takenAt,
        ),
      );
    });

    test('FR-36 no location when location services are off, or the '
        'permission is missing; the kind of failure is logged', () async {
      for (final code in ['LOCATION_SERVICES_DISABLED', 'PERMISSION_DENIED']) {
        phoneAnswers(() async => throw PlatformException(code: code));

        expect(await source.current(timeLimit: timeLimit), isNull);
      }
      expect(logger.entries.map((entry) => entry.$1), [
        LogLevel.warn,
        LogLevel.warn,
      ]);
      expect(
        logger.entries[0].$2,
        contains('LocationServiceDisabledException'),
      );
      expect(logger.entries[1].$2, contains('PermissionDeniedException'));
    });

    test(
      'FR-36 no location when the phone takes longer than the time limit',
      () async {
        phoneAnswers(() => Completer<Object?>().future);

        expect(await source.current(timeLimit: timeLimit), isNull);
        expect(logger.entries.single.$2, contains('TimeoutException'));
      },
    );
  });
}
