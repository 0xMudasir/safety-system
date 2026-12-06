import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/di/sync_providers.dart';
import 'package:safetysystem/features/account/auth_providers.dart';
import 'package:safetysystem/features/onboarding/data/consent_sync.dart';
import 'package:safetysystem/features/onboarding/data/onboarding_store.dart';
import 'package:safetysystem/features/onboarding/domain/onboarding_service.dart';

final onboardingServiceProvider = Provider<OnboardingService>(
  (ref) => OnboardingService(
    phone: ref.watch(phoneAccessProvider),
    auth: ref.watch(authServiceProvider),
    local: OnboardingStore(ref.watch(appDatabaseProvider)),
    consent: ConsentSync(ref.watch(syncQueueProvider)),
    clock: ref.watch(clockProvider),
  ),
);
