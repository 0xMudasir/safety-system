import 'dart:async';

import 'package:safetysystem/features/alerts/domain/received_emergency.dart';

/// Stands in for API-21: the emergencies [going] on, or the [failure] each
/// request gets; counts the requests. While [hold] is set, answers wait for
/// it.
final class FakeReceivedEmergencies implements ReceivedEmergencies {
  List<ReceivedEmergency> going = [];
  Exception? failure;
  Completer<void>? hold;
  int requests = 0;

  @override
  Future<List<ReceivedEmergency>> list() async {
    requests++;
    await hold?.future;
    final failure = this.failure;
    if (failure != null) {
      throw failure;
    }
    return going;
  }
}
