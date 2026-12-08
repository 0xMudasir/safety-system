import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/core/platform/app_foreground.dart';

/// Counts what [foreground] reports.
final class _Reports {
  _Reports(AppForeground foreground) {
    _subscriptions = [
      foreground.resumed.listen((_) => resumed++),
      foreground.shown.listen((_) => shown++),
    ];
  }

  late final List<StreamSubscription<void>> _subscriptions;
  var resumed = 0;
  var shown = 0;

  Future<void> cancel() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
  }
}

void main() {
  group('LifecycleAppForeground (FR-3, FR-55)', () {
    late LifecycleAppForeground foreground;
    late _Reports reports;

    Future<void> moveThrough(
      WidgetTester tester,
      List<AppLifecycleState> states,
    ) async {
      for (final state in states) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump();
    }

    Future<void> startForeground(WidgetTester tester) async {
      await moveThrough(tester, [AppLifecycleState.resumed]);
      foreground = LifecycleAppForeground();
      reports = _Reports(foreground);
      addTearDown(() async {
        await reports.cancel();
        foreground.dispose();
      });
    }

    testWidgets('FR-55 FR-3 after a dialog that only covered the app, it is '
        'resumed but not shown', (tester) async {
      await startForeground(tester);

      await moveThrough(tester, [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]);

      expect(reports.resumed, 1);
      expect(reports.shown, 0);
    });

    testWidgets('FR-55 FR-3 back from another app or the lock screen, it is '
        'resumed and shown, each time', (tester) async {
      await startForeground(tester);
      const away = [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ];

      await moveThrough(tester, away);
      await moveThrough(tester, away);

      expect(reports.resumed, 2);
      expect(reports.shown, 2);
    });

    testWidgets('FR-3 opened again after its screen was closed, it is shown', (
      tester,
    ) async {
      await startForeground(tester);

      await moveThrough(tester, [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.detached,
        AppLifecycleState.resumed,
      ]);

      expect(reports.shown, 1);
    });

    testWidgets('FR-3 a dialog after a return does not count as another '
        'return', (tester) async {
      await startForeground(tester);

      await moveThrough(tester, [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]);

      expect(reports.resumed, 2);
      expect(reports.shown, 1);
    });
  });
}
