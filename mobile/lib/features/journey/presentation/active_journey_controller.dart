import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';
import 'package:safetysystem/features/journey/domain/journey_overview.dart';
import 'package:safetysystem/features/journey/domain/journey_service.dart';
import 'package:safetysystem/features/journey/journey_providers.dart';

/// The ID of the signed-in user's journey going on, or null (FR-20). It
/// follows the journeys kept on the phone, so it changes when one starts on
/// SCR-10 or ends on SCR-11, and a journey still going on when the app
/// starts goes on.
/// Signing out leaves the journey on the phone, and the next sign-in follows
/// it again.
class ActiveJourneyController extends Notifier<String?> {
  StreamSubscription<String?>? _changes;

  @override
  String? build() {
    ref
      // Signing in or out changes whose journey it is.
      ..listen(accountProvider, (_, _) => unawaited(restore()))
      ..onDispose(_stopFollowing);
    return null;
  }

  JourneyService get _service => ref.read(journeyServiceProvider);

  /// Reads the journey kept on the phone and follows the changes to it; none
  /// goes on while no one is signed in. The app's start-up awaits it, so the
  /// journey's tracking starts again with the app (FR-20, UC-06 E3).
  Future<void> restore() async {
    _changes ??= _service.activeJourneyIds().listen(_show);
    _show(await _service.activeJourneyId());
  }

  /// "End journey" on SCR-11 (FR-14). Returns false when the end couldn't
  /// be kept, so the user is told and can try again. Once it is kept, the
  /// change to the journeys sets this to null, so tracking stops. The end is
  /// kept once, however often it is asked.
  Future<bool> endJourney() async {
    final journeyId = state;
    return journeyId == null || await _service.end(journeyId);
  }

  void _show(String? journeyId) {
    if (ref.mounted) {
      state = journeyId;
    }
  }

  void _stopFollowing() {
    unawaited(_changes?.cancel());
    _changes = null;
  }
}

final activeJourneyProvider =
    NotifierProvider<ActiveJourneyController, String?>(
      ActiveJourneyController.new,
    );

/// The journey going on, as SCR-11 and Home show it; null when there is none
/// or it can't be read. It is read again when another journey starts.
final journeyOverviewProvider = FutureProvider.autoDispose<JourneyOverview?>((
  ref,
) {
  final journeyId = ref.watch(activeJourneyProvider);
  return journeyId == null
      ? null
      : ref.read(journeyServiceProvider).overviewOf(journeyId);
});
