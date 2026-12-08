import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/features/alerts/alerts_providers.dart';
import 'package:safetysystem/features/alerts/domain/received_emergency.dart';
import 'package:safetysystem/features/push/domain/received_push.dart';

/// What SCR-20 shows of one emergency. While the screen is open it is asked
/// for again every 15 s, as often as the location is shared (A5.7), and at
/// once when a push about it arrives (FR-24). It stops once the emergency is
/// over.
class ReceivedEmergencyController extends Notifier<ReceivedEmergencyView> {
  ReceivedEmergencyController(this._incidentId);

  final String _incidentId;
  Timer? _next;
  Future<void>? _refreshing;

  @override
  ReceivedEmergencyView build() {
    final pushes = ref.watch(pushMessagingProvider).foregroundPushes.listen((
      data,
    ) {
      if (ReceivedPush.of(data)?.incidentId == _incidentId) {
        unawaited(refresh());
      }
    });
    ref.onDispose(() {
      _next?.cancel();
      unawaited(pushes.cancel());
    });
    unawaited(Future(refresh));
    return const ReceivedEmergencyLoading();
  }

  /// Asks the backend again, unless it is being asked already.
  Future<void> refresh() =>
      _refreshing ??= _refresh().whenComplete(() => _refreshing = null);

  Future<void> _refresh() async {
    _next?.cancel();
    final view = await ref
        .read(receivedEmergencyReaderProvider)
        .refresh(_incidentId, shown: state);
    if (!ref.mounted) {
      return;
    }
    state = view;
    if (view is! ReceivedEmergencyOver) {
      _next = ref.read(timerStarterProvider)(
        AppConstants.receivedEmergencyRefresh,
        () => unawaited(refresh()),
      );
    }
  }
}

final receivedEmergencyProvider = NotifierProvider.autoDispose
    .family<ReceivedEmergencyController, ReceivedEmergencyView, String>(
      ReceivedEmergencyController.new,
    );
