import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/features/home/domain/greeting.dart';
import 'package:safetysystem/features/home/domain/home_service.dart';

import '../../../support/fake_auth_service.dart';
import '../../../support/fake_clock.dart';

/// Profiles kept on the phone, by user ID.
final class _Profiles implements LocalProfile {
  final names = <String, String>{};

  @override
  Future<String?> nameOf(String userId) async => names[userId];
}

void main() {
  late FakeAuthService auth;
  late _Profiles profiles;
  late HomeService service;

  setUp(() {
    auth = FakeAuthService();
    profiles = _Profiles();
    service = HomeService(
      auth: auth,
      profile: profiles,
      clock: FakeClock(DateTime(2026, 12, 7, 9, 30)),
    );
  });

  group('HomeService (SCR-09)', () {
    test('SCR-09 greets the signed-in user by the name kept on the phone, '
        'for the part of the day', () async {
      final user = auth.addAccount(email: 'a@example.com', password: 'pass');
      auth.restoreSignIn('a@example.com');
      profiles.names[user.id] = 'Ayesha Khan';

      expect(
        await service.greeting(),
        const Greeting(dayPart: DayPart.morning, name: 'Ayesha Khan'),
      );
    });

    test(
      'SCR-09 greets without a name when the phone has no profile',
      () async {
        auth.addAccount(email: 'a@example.com', password: 'pass');
        auth.restoreSignIn('a@example.com');

        expect(
          await service.greeting(),
          const Greeting(dayPart: DayPart.morning, name: null),
        );
      },
    );

    test('SEC-1 Home is never read while signed out', () {
      expect(service.greeting, throwsStateError);
    });
  });
}
