import 'package:safetysystem/core/ids/id_generator.dart';

/// IDs a test can predict: the prefix, then 1, 2 and so on, such as
/// `emergency-1`.
final class CountingIds implements IdGenerator {
  CountingIds(this._prefix);

  final String _prefix;
  var _count = 0;

  @override
  String newId() => '$_prefix-${++_count}';
}
