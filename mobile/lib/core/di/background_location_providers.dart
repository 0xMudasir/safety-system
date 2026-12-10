import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/core/di/core_providers.dart';
import 'package:safetysystem/core/l10n/background_location_notice.dart';
import 'package:safetysystem/core/platform/background_location_keeper.dart';

/// Keeps the location going in the background while an emergency or a
/// journey needs it, with the neutral notification (ADR-13, D-043, D-046).
final backgroundLocationKeeperProvider = Provider<BackgroundLocationKeeper>(
  (ref) => BackgroundLocationKeeper(
    background: ref.watch(backgroundLocationProvider),
    notice: () => ref.read(backgroundLocationNoticeProvider),
    logger: ref.watch(appLoggerProvider),
  ),
);
