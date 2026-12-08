import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/platform/connectivity_monitor.dart';

import '../../support/fake_connectivity_monitor.dart';
import '../../support/recording_logger.dart';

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

    test('FR-25 FR-42 a change the phone cannot read is logged and passed '
        'over, and the changes after it still come', () async {
      final monitor = FakeConnectivityMonitor(connected: false);
      addTearDown(monitor.close);
      final logger = RecordingLogger();
      final seen = <bool>[];
      final changes = monitor.readableChanges(logger).listen(seen.add);
      addTearDown(changes.cancel);

      monitor
        ..fail()
        ..connect();
      await pumpEventQueue();

      expect(seen, [true]);
      expect(logger.entries, [
        (LogLevel.error, 'The phone could not tell if its connection changed'),
      ]);
    });
  });
}
