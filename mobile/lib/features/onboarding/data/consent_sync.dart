import 'package:safetysystem/core/domain/enums.dart';
import 'package:safetysystem/core/network/api_paths.dart';
import 'package:safetysystem/core/network/api_request.dart';
import 'package:safetysystem/core/sync/sync_queue.dart';
import 'package:safetysystem/features/account/domain/account.dart';
import 'package:safetysystem/features/onboarding/domain/onboarding_sources.dart';

/// [ConsentBackend] through the queue: `PUT /me/consent` (API-05), which
/// creates or replaces the consent, so sending it again does no harm (BR-13).
final class ConsentSync implements ConsentBackend {
  const ConsentSync(this._queue);

  final SyncQueue _queue;

  @override
  Future<void> send(String userId, AccountConsent consent) => _queue.enqueue(
    id: consentOperationId(userId),
    type: OperationType.settingsChange,
    priority: OperationPriority.normal,
    request: ApiRequest.put(ApiPath.meConsent, {
      _Field.onboardingConfirmedAt: consent.onboardingConfirmedAt
          .toUtc()
          .toIso8601String(),
      _Field.profileBackupEnabled: consent.profileBackupEnabled,
    }),
  );
}

/// The queue holds one operation per record; the consent is the user's own
/// record, so a newer one replaces one still waiting (FR-44).
String consentOperationId(String userId) => 'consent:$userId';

/// The JSON fields of API-05.
abstract final class _Field {
  static const onboardingConfirmedAt = 'onboardingConfirmedAt';
  static const profileBackupEnabled = 'profileBackupEnabled';
}
