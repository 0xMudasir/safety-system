import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/ids/id_generator.dart';

final _uuidVersion4 = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

void main() {
  group('Record IDs made on the phone (BR-13)', () {
    test('BR-13 each new ID is a random UUID', () {
      expect(const UuidIdGenerator().newId(), matches(_uuidVersion4));
    });

    test('BR-13 new IDs are never the same', () {
      const generator = UuidIdGenerator();
      final ids = {
        for (var index = 0; index < 1000; index++) generator.newId(),
      };

      expect(ids, hasLength(1000));
    });
  });
}
