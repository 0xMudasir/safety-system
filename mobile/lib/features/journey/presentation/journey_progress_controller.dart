import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safetysystem/features/journey/domain/journey_progress.dart';

/// Where the user is on the journey going on, after each reading: on route
/// or not, the distance left and the arrival time (FR-14, FR-17), for SCR-11
/// (J5); null when no journey goes on.
class JourneyProgressController extends Notifier<JourneyProgress?> {
  @override
  JourneyProgress? build() => null;

  void show(JourneyProgress? progress) => state = progress;
}

final journeyProgressProvider =
    NotifierProvider<JourneyProgressController, JourneyProgress?>(
      JourneyProgressController.new,
    );
