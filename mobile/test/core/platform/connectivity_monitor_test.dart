import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/platform/connectivity_monitor.dart';

void main() {
  group('Connectivity (FR-42)', () {
    test('FR-42 any network counts as a connection', () {
      for (final network in [
        ConnectivityResult.wifi,
        ConnectivityResult.mobile,
        ConnectivityResult.ethernet,
        ConnectivityResult.vpn,
      ]) {
        expect(hasConnection([network]), isTrue, reason: network.name);
      }
      expect(
        hasConnection([ConnectivityResult.vpn, ConnectivityResult.mobile]),
        isTrue,
      );
    });

    test('FR-42 no network is no connection', () {
      expect(hasConnection([ConnectivityResult.none]), isFalse);
      expect(hasConnection([]), isFalse);
    });
  });
}
