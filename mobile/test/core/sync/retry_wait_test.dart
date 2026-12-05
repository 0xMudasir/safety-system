import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/sync/retry_wait.dart';

void main() {
  group('Retry waits (A5.8, FR-45)', () {
    test(
      'FR-45 waits 5 s after the first failure, then twice as long each time',
      () {
        expect(
          [
            for (var failures = 1; failures <= 6; failures++)
              retryWait(failures),
          ],
          const [
            Duration(seconds: 5),
            Duration(seconds: 10),
            Duration(seconds: 20),
            Duration(seconds: 40),
            Duration(seconds: 80),
            Duration(seconds: 160),
          ],
        );
      },
    );

    test('FR-45 never waits more than 5 minutes, however many failures', () {
      expect(retryWait(7), const Duration(minutes: 5));
      expect(retryWait(1000), const Duration(minutes: 5));
    });
  });
}
