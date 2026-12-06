import 'package:safetysystem/core/sync/queued_operation_store.dart';
import 'package:safetysystem/features/account/domain/account.dart';
import 'package:safetysystem/features/onboarding/domain/onboarding_sources.dart';

/// Keeps each consent sent, by user, instead of queueing it.
final class RecordingConsentBackend implements ConsentBackend {
  final sent = <(String, AccountConsent)>[];

  /// The next send throws this, as a full phone would.
  QueueSaveFailure? failNextSend;

  @override
  Future<void> send(String userId, AccountConsent consent) async {
    final failure = failNextSend;
    if (failure != null) {
      failNextSend = null;
      throw failure;
    }
    sent.add((userId, consent));
  }
}
