import 'dart:math';

import 'package:safetysystem/core/constants.dart';

final _databaseKeyPattern = RegExp(
  '^[0-9a-f]{${AppConstants.databaseKeyBytes * 2}}\$',
);
const _byteValues = 256;
const _hexRadix = 16;
const _hexDigitsPerByte = 2;

/// A new random database key: 32 bytes from a cryptographically secure source,
/// written as 64 lowercase hex digits (SQLCipher's raw key form, SED-6).
String generateDatabaseKey([Random? random]) {
  final source = random ?? Random.secure();
  return List.generate(
    AppConstants.databaseKeyBytes,
    (_) => source
        .nextInt(_byteValues)
        .toRadixString(_hexRadix)
        .padLeft(_hexDigitsPerByte, '0'),
  ).join();
}

/// Whether [value] has the form of a database key. The key goes into a PRAGMA
/// statement, so nothing else may.
bool isDatabaseKey(String value) => _databaseKeyPattern.hasMatch(value);
