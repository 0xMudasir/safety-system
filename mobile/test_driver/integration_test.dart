import 'package:integration_test/integration_test_driver.dart';

/// Runs the tests in `integration_test/` on a phone and writes what they
/// measured to `build/integration_response_data.json` (J6).
Future<void> main() => integrationDriver();
