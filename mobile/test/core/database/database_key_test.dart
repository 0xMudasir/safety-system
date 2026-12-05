import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/database/database_key.dart';

/// A source that always returns the same number, to check the key's encoding.
final class _FixedRandom implements Random {
  _FixedRandom(this.value);

  final int value;

  @override
  int nextInt(int max) => value;

  @override
  bool nextBool() => throw UnimplementedError();

  @override
  double nextDouble() => throw UnimplementedError();
}

void main() {
  group('Database key (SED-6)', () {
    test('SED-6 a new key is 32 bytes written as 64 lowercase hex digits', () {
      final key = generateDatabaseKey();

      expect(key, hasLength(64));
      expect(isDatabaseKey(key), isTrue);
    });

    test('SED-6 writes every byte as two hex digits, with a leading zero', () {
      expect(generateDatabaseKey(_FixedRandom(10)), '0a' * 32);
      expect(generateDatabaseKey(_FixedRandom(255)), 'ff' * 32);
    });

    test('SED-6 two new keys are never the same', () {
      expect(generateDatabaseKey(), isNot(generateDatabaseKey()));
    });

    test(
      'SED-6 accepts nothing but a key, since the key goes into a PRAGMA',
      () {
        final key = generateDatabaseKey();

        expect(isDatabaseKey(''), isFalse);
        expect(isDatabaseKey(key.substring(1)), isFalse);
        expect(isDatabaseKey('${key}0'), isFalse);
        expect(isDatabaseKey('AB' * 32), isFalse);
        expect(isDatabaseKey('${key.substring(1)}g'), isFalse);
        expect(isDatabaseKey("${key.substring(2)}'\""), isFalse);
        expect(isDatabaseKey('$key\n'), isFalse);
      },
    );
  });
}
