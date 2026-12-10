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

  void phoneAnswers(
    Future<Object?> Function() answer, {
    String method = 'getCurrentPosition',
  }) => messenger.setMockMethodCallHandler(channel, (call) {
    expect(call.method, method);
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

    test('FR-36 a location the phone gives without a time is timed in UTC, '
        'when it arrives', () async {
      phoneAnswers(
        () async => {
          'latitude': 33.6844,
          'longitude': 73.0479,
          'accuracy': 12.5,
        },
      );
      final before = DateTime.now();

      final recordedAt = (await source.current(timeLimit: timeLimit))!
          .recordedAt;

      expect(recordedAt.isUtc, isTrue);
      expect(recordedAt.isBefore(before), isFalse);
      expect(recordedAt.isAfter(DateTime.now()), isFalse);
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

    test('FR-23 the last location the phone found, at once, timed in '
        'UTC', () async {
      final takenAt = DateTime.utc(2026, 12, 7, 21, 5);
      phoneAnswers(
        method: 'getLastKnownPosition',
        () async => {
          'latitude': 33.7,
          'longitude': 73.1,
          'accuracy': 30.0,
          'timestamp': takenAt.millisecondsSinceEpoch,
        },
      );

      expect(
        await source.lastKnown(),
        LocationFix(
          latitude: 33.7,
          longitude: 73.1,
          accuracyMeters: 30,
          recordedAt: takenAt,
        ),
      );
    });

    test('FR-23 no last location when the phone has none, or location is '
        'not allowed; the kind of failure is logged', () async {
      phoneAnswers(method: 'getLastKnownPosition', () async => null);
      expect(await source.lastKnown(), isNull);
      expect(logger.entries, isEmpty);

      phoneAnswers(
        method: 'getLastKnownPosition',
        () async => throw PlatformException(code: 'PERMISSION_DENIED'),
      );
      expect(await source.lastKnown(), isNull);
      expect(logger.entries.single.$2, contains('PermissionDeniedException'));
    });
  });

  group('LocationFix.isValid (FR-15)', () {
    LocationFix fixAt({
      double latitude = 33.6844,
      double longitude = 73.0479,
      double accuracyMeters = 12,
    }) => LocationFix(
      latitude: latitude,
      longitude: longitude,
      accuracyMeters: accuracyMeters,
      recordedAt: DateTime.utc(2026, 12, 10, 9),
    );

    test('FR-15 a place on Earth with a known accuracy is valid', () {
      expect(fixAt().isValid, isTrue);
      expect(fixAt(latitude: 90, longitude: 180).isValid, isTrue);
      expect(fixAt(latitude: -90, longitude: -180).isValid, isTrue);
      expect(fixAt(accuracyMeters: 0.1).isValid, isTrue);
    });

    for (final (name, fix) in [
      ('a latitude past the pole', fixAt(latitude: 90.001)),
      ('a latitude past the south pole', fixAt(latitude: -90.001)),
      ('a longitude past 180', fixAt(longitude: 180.001)),
      ('a longitude past -180', fixAt(longitude: -180.001)),
      ('no latitude', fixAt(latitude: double.nan)),
      ('no longitude', fixAt(longitude: double.nan)),
      ('an unknown accuracy', fixAt(accuracyMeters: 0)),
      ('a negative accuracy', fixAt(accuracyMeters: -1)),
      ('no accuracy', fixAt(accuracyMeters: double.nan)),
      ('an endless accuracy', fixAt(accuracyMeters: double.infinity)),
    ]) {
      test('FR-15 a reading with $name is not valid', () {
        expect(fix.isValid, isFalse);
      });
    }
  });
}
