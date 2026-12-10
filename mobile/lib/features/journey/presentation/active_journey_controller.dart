import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/features/account/presentation/account_controller.dart';
import 'package:safetysystem/features/journey/domain/journey_service.dart';
import 'package:safetysystem/features/journey/journey_providers.dart';

/// The ID of the signed-in user's journey going on, or null (FR-20). It
/// follows the journeys kept on the phone, so it changes when one starts on
/// SCR-10 or ends, and a journey still going on when the app starts goes on.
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
