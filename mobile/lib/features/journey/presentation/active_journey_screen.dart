import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/di/sync_providers.dart';
import 'package:safetysystem/core/formatting/clock_time.dart';
import 'package:safetysystem/core/formatting/route_lengths.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/platform/map_view.dart';
import 'package:safetysystem/core/platform/phone_access.dart';
import 'package:safetysystem/core/routing/app_route.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_card.dart';
import 'package:safetysystem/core/widgets/app_dialog.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/app_map.dart';
import 'package:safetysystem/core/widgets/banners.dart';
import 'package:safetysystem/core/widgets/screen_body.dart';
import 'package:safetysystem/core/widgets/status_chip.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_controller.dart';
import 'package:safetysystem/features/home/presentation/sos_button.dart';
import 'package:safetysystem/features/journey/domain/journey_overview.dart';
import 'package:safetysystem/features/journey/domain/journey_progress.dart';
import 'package:safetysystem/features/journey/presentation/active_journey_controller.dart';
import 'package:safetysystem/features/journey/presentation/end_journey_dialog.dart';
import 'package:safetysystem/features/journey/presentation/journey_progress_controller.dart';
import 'package:safetysystem/features/journey/presentation/route_figure.dart';
import 'package:safetysystem/features/onboarding/presentation/access_controller.dart';

/// SCR-11 Active journey (FR-14 to FR-18, UC-05, UC-06): the map with the
/// route and the user's position, where to, whether the user is on the
/// route, the arrival time and the distance left, as each reading updates
/// them. A strip says when the phone is offline, as monitoring goes on
/// without internet, and a note when location is turned off (FR-15, UC-06
/// E4). End journey asks to confirm, then ends it and goes Home (FR-14); the
/// small SOS button works as on Home (FR-1). The Journey tab shows it while
/// a journey goes on.
class ActiveJourneyScreen extends ConsumerStatefulWidget {
  const ActiveJourneyScreen({super.key});

  @override
  ConsumerState<ActiveJourneyScreen> createState() =>
      _ActiveJourneyScreenState();
}

class _ActiveJourneyScreenState extends ConsumerState<ActiveJourneyScreen> {
  /// The last End journey couldn't be kept, so the journey goes on.
  bool _endFailed = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final overview = ref.watch(journeyOverviewProvider).value;
    final progress = ref.watch(journeyProgressProvider);
    final offline = switch (ref.watch(connectionProvider)) {
      AsyncData(:final value) => !value,
      _ => false,
    };
    final locationOff =
        ref.watch(accessProvider)?.isOff(RequiredAccess.location) ?? false;
    return Scaffold(
      appBar: AppHeader(title: l10n.journeyActiveTitle),
      body: Column(
        children: [
          if (offline) OfflineBanner(message: l10n.journeyOffline),
          Expanded(
            child: ScreenBody(
              content: [
                if (locationOff) ...[
                  NoteBanner(
                    icon: TablerIcons.map_pin_off,
                    message: l10n.journeyLocationOff,
                    announce: true,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(
                    kind: AppButtonKind.outline,
                    size: AppButtonSize.small,
                    label: l10n.openPhoneSettings,
                    onPressed: () => unawaited(
                      ref
                          .read(accessProvider.notifier)
                          .openSettings(RequiredAccess.location),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                // Built with the screen, before the journey is read: on
                // Android, a Mapbox map created a moment later can take the
                // channel of Start journey's map while Mapbox still releases
                // it, and then never starts (D-048).
                AppMap(
                  scene: _sceneOf(overview, progress),
                  label: l10n.activeJourneyMapLabel,
                  height: AppSizes.journeyMapHeight,
                ),
                const SizedBox(height: AppSpacing.md),
                if (overview != null) ...[
                  _JourneyCard(overview: overview, progress: progress),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (_endFailed) ...[
                  NoteBanner(
                    icon: TablerIcons.alert_triangle,
                    message: l10n.journeyEndFailed,
                    announce: true,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        kind: AppButtonKind.outline,
                        icon: TablerIcons.flag,
                        label: l10n.endJourney,
                        onPressed: () => unawaited(_confirmEnd()),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    SosButton(
                      size: SosButtonSize.small,
                      onActivate: () => unawaited(
                        ref.read(emergencyProvider.notifier).activateSos(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.journeySosHint,
                  style: AppTextStyles.rowSubtitle,
                  textAlign: TextAlign.end,
                ),
              ],
              actions: const [],
            ),
          ),
        ],
      ),
    );
  }

  /// The journey ends only when the user confirms (FR-14); then the user
  /// goes Home (SRS 4.5). The router is kept first, as the Journey tab
  /// replaces this screen once the journey ends.
  Future<void> _confirmEnd() async {
    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (context) => const EndJourneyDialog(),
    );
    if (!(confirmed ?? false) || !mounted) {
      return;
    }
    final router = GoRouter.of(context);
    final ended = await ref.read(activeJourneyProvider.notifier).endJourney();
    if (ended) {
      router.go(AppRoute.home.path);
    } else if (mounted) {
      setState(() => _endFailed = true);
    }
  }
}

/// The route, the user at the last place kept and the destination; until
/// the journey is read, only what is known.
MapScene _sceneOf(JourneyOverview? overview, JourneyProgress? progress) =>
    MapScene([
      if (progress?.place case final place?)
        MapMarker(
          MapMarkerKind.you,
          latitude: place.latitude,
          longitude: place.longitude,
        ),
      if (overview != null)
        MapMarker(
          MapMarkerKind.destination,
          latitude: overview.destination.latitude,
          longitude: overview.destination.longitude,
        ),
    ], route: overview?.path ?? const []);

/// Where to, whether the user is on the route, the arrival time and the
/// distance left (FR-16, FR-17). Before the first reading, the arrival time
/// is the one planned at the start. Screen readers read it as one item.
class _JourneyCard extends StatelessWidget {
  const _JourneyCard({required this.overview, required this.progress});

  final JourneyOverview overview;
  final JourneyProgress? progress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onRoute = progress?.onRoute;
    final distanceLeft = progress?.distanceLeftMeters;
    final arrival = progress?.expectedArrival ?? overview.expectedArrivalAt;
    return MergeSemantics(
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: RouteFigure(
                    label: l10n.journeyToLabel,
                    value: overview.destinationName,
                  ),
                ),
                if (onRoute != null) ...[
                  const SizedBox(width: AppSpacing.md),
                  if (onRoute)
                    StatusChip(
                      icon: TablerIcons.check,
                      label: l10n.onRoute,
                      tone: StatusTone.positive,
                    )
                  else
                    StatusChip(
                      icon: TablerIcons.route_off,
                      label: l10n.offRoute,
                    ),
                ],
              ],
            ),
            const Divider(height: AppSpacing.xl),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: RouteFigure(
                    label: l10n.arrivalTimeLabel,
                    value: clockTimeOf(context, arrival),
                  ),
                ),
                if (distanceLeft != null) ...[
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: RouteFigure(
                      label: l10n.distanceLeftLabel,
                      value: distanceOf(l10n, distanceLeft),
                      atEnd: true,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
