import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/l10n/app_language.dart';
import 'package:safetysystem/core/network/api_client.dart';
import 'package:safetysystem/core/network/api_failure.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/features/account/data/account_api.dart';
import 'package:safetysystem/features/account/domain/account.dart';
import 'package:safetysystem/features/account/domain/account_failure.dart';

import '../../../support/fake_account_backend.dart';
import '../../../support/fake_backend.dart';
import '../../../support/recording_logger.dart';

const _profile = {
  'id': 'uid-1',
  'name': 'Ayesha Khan',
  'email': 'ayesha.khan@example.com',
  'phoneNumber': '+923001234567',
  'language': 'ur',
  'platform': 'android',
  'appVersion': '0.1.0+1',
  'registeredAt': '2026-12-05T09:30:00.000Z',
};

const _preferences = {
  'safetyCheckTimeoutSeconds': 60,
  'routeDeviationMeters': 100,
  'delayThresholdMinutes': 10,
  'lowBatteryPercent': 15,
};

const _consent = {
  'onboardingConfirmedAt': '2026-12-05T09:31:00.000Z',
  'profileBackupEnabled': true,
};

/// Answers every request with [answer], or throws [failure].
final class _Backend implements ApiClient {
  Object? answer;
  ApiFailure? failure;
  final received = <ApiRequest>[];

  @override
  Future<Object?> send(ApiRequest request) async {
    received.add(request);
    final failure = this.failure;
    if (failure != null) {
      throw failure;
    }
    return answer;
  }
}

void main() {
  late _Backend backend;
  late RecordingLogger logger;
  late AccountApi api;

  setUp(() {
    backend = _Backend();
    logger = RecordingLogger();
    api = AccountApi(client: backend, logger: logger);
  });

  group('AccountApi (API-02, API-03)', () {
    test('API-02 reads the profile, preferences and consent', () async {
      backend.answer = {
        'profile': _profile,
        'preferences': _preferences,
        'consent': _consent,
      };

      final account = await api.fetchAccount();

      expect(backend.received.single.method, HttpMethod.get);
      expect(backend.received.single.path, '/me');
      final profile = account.profile!;
      expect(profile.id, 'uid-1');
      expect(profile.name, 'Ayesha Khan');
      expect(profile.email, 'ayesha.khan@example.com');
      expect(profile.phoneNumber, '+923001234567');
      expect(profile.language, AppLanguage.urdu);
      expect(profile.platform, DevicePlatform.android);
      expect(profile.appVersion, '0.1.0+1');
      expect(profile.registeredAt, DateTime.utc(2026, 12, 5, 9, 30));
      expect(account.preferences.safetyCheckTimeoutSeconds, 60);
      expect(account.preferences.routeDeviationMeters, 100);
      expect(account.preferences.delayThresholdMinutes, 10);
      expect(account.preferences.lowBatteryPercent, 15);
      expect(
        account.consent!.onboardingConfirmedAt,
        DateTime.utc(2026, 12, 5, 9, 31),
      );
      expect(account.consent!.profileBackupEnabled, isTrue);
    });

    test('API-02 a new account has no profile or consent yet', () async {
      backend.answer = {
        'profile': null,
        'preferences': _preferences,
        'consent': null,
      };

      final account = await api.fetchAccount();

      expect(account.profile, isNull);
      expect(account.consent, isNull);
    });

    test('API-03 sends the profile with the phone\'s platform and app '
        'version', () async {
      await api.saveProfile(
        const ProfileDetails(
          name: 'Ayesha Khan',
          phoneNumber: '+923001234567',
          language: AppLanguage.urdu,
        ),
        testDevice,
      );

      final request = backend.received.single;
      expect(request.method, HttpMethod.put);
      expect(request.path, '/me');
      expect(request.body, {
        'name': 'Ayesha Khan',
        'phoneNumber': '+923001234567',
        'language': 'ur',
        'fcmToken': null,
        'platform': 'android',
        'appVersion': '0.1.0+1',
      });
    });

    test('FR-53 E3 no connection to the backend asks the user to connect and '
        'try again', () async {
      backend.failure = const ApiUnreachable('offline');

      await expectLater(
        api.fetchAccount(),
        throwsA(AccountFailure.noConnection),
      );
      expect(logger.entries, isEmpty);
    });

    test(
      'API-28 an account an admin suspended is told so (403, D-012)',
      () async {
        backend.failure = apiError(403, ApiErrorCode.forbidden);

        await expectLater(
          api.saveProfile(
            const ProfileDetails(
              name: 'Ayesha Khan',
              phoneNumber: '+923001234567',
              language: AppLanguage.english,
            ),
            testDevice,
          ),
          throwsA(AccountFailure.accountSuspended),
        );
      },
    );

    test('API-03 any other refusal is unexpected, and logged', () async {
      backend.failure = apiError(400, ApiErrorCode.validationFailed);

      await expectLater(api.fetchAccount(), throwsA(AccountFailure.unexpected));
      expect(logger.entries.single.$1, LogLevel.error);
    });

    test('API-02 an answer the app does not understand is unexpected, and '
        'logged', () async {
      for (final answer in [
        null,
        {'profile': null, 'preferences': null, 'consent': null},
        {
          'profile': {..._profile, 'language': 'fr'},
          'preferences': _preferences,
          'consent': null,
        },
        {
          'profile': {..._profile, 'platform': 'web'},
          'preferences': _preferences,
          'consent': null,
        },
        {
          'profile': {..._profile, 'registeredAt': 'yesterday'},
          'preferences': _preferences,
          'consent': null,
        },
      ]) {
        backend.answer = answer;

        await expectLater(
          api.fetchAccount(),
          throwsA(AccountFailure.unexpected),
          reason: '$answer',
        );
      }
      expect(logger.entries, hasLength(5));
    });
  });
}
