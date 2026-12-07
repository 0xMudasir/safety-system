import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/features/account/auth_providers.dart';
import 'package:safetysystem/features/home/data/profile_store.dart';
import 'package:safetysystem/features/home/domain/greeting.dart';
import 'package:safetysystem/features/home/domain/home_service.dart';

final homeServiceProvider = Provider<HomeService>(
  (ref) => HomeService(
    auth: ref.watch(authServiceProvider),
    profile: ProfileStore(ref.watch(appDatabaseProvider)),
    clock: ref.watch(clockProvider),
  ),
);

/// The greeting on SCR-09 Home, read each time Home opens.
final greetingProvider = FutureProvider.autoDispose<Greeting>(
  (ref) => ref.watch(homeServiceProvider).greeting(),
);
