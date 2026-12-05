import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/features/account/data/firebase_auth_service.dart';
import 'package:safetysystem/features/account/domain/auth_service.dart';

/// Firebase Authentication (FR-53). It also gives every request to the backend
/// its ID token; tests override it with a fake.
final authServiceProvider = Provider<AuthService>(
  (ref) => FirebaseAuthService(logger: ref.watch(appLoggerProvider)),
);
