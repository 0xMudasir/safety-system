import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/formatting/route_lengths.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/routing/app_route.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/core/widgets/app_card.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/app_map.dart';
import 'package:safetysystem/core/widgets/app_text_field.dart';
import 'package:safetysystem/core/widgets/banners.dart';
import 'package:safetysystem/core/widgets/screen_body.dart';
import 'package:safetysystem/features/journey/domain/destination.dart';
import 'package:safetysystem/features/journey/domain/planned_route.dart';
import 'package:safetysystem/features/journey/presentation/start_journey_controller.dart';

/// SCR-10 Start journey (FR-13): the destination search, the places it finds,
/// the map with the user, the chosen destination and the driving route, the
/// route's distance and travel time, and Start monitoring.
class StartJourneyScreen extends ConsumerStatefulWidget {
  const StartJourneyScreen({super.key});

  @override
  ConsumerState<StartJourneyScreen> createState() => _StartJourneyScreenState();
}

class _StartJourneyScreenState extends ConsumerState<StartJourneyScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final journey = ref.watch(startJourneyProvider);
    final controller = ref.read(startJourneyProvider.notifier);
    return Scaffold(
      appBar: AppHeader(title: l10n.startJourney),
      body: ScreenBody(
        content: [
          AppTextField(
            label: l10n.destinationSearchLabel,
            icon: TablerIcons.search,
            labelInside: true,
            controller: _search,
            textInputAction: TextInputAction.search,
            onChanged: controller.type,
            onSubmitted: controller.submit,
            onClear: () {
              _search.clear();
              controller.clear();
            },
          ),
          const SizedBox(height: AppSpacing.md),
          // One place for whatever the search shows, so the map below keeps
          // its place in the list and isn't made again.
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _searchResult(context, journey),
          ),
          AppMap(
            scene: journey.scene,
            label: l10n.journeyMapLabel,
            height: AppSizes.journeyMapHeight,
          ),
          ..._routeResult(context, journey),
        ],
        actions: [
          AppButton(
            label: l10n.startMonitoring,
            icon: TablerIcons.player_play,
            onPressed: journey.canStart ? _startMonitoring : null,
          ),
        ],
      ),
    );
  }

  List<Widget> _routeResult(BuildContext context, StartJourneyState journey) {
    final l10n = context.l10n;
    final route = journey.route;
    final note = switch (journey.routeStatus) {
      RouteStatus.none || RouteStatus.found => null,
      RouteStatus.finding => l10n.routeFinding,
      RouteStatus.noLocation => l10n.routeNoLocation,
      RouteStatus.unreachable => l10n.routeOffline,
      RouteStatus.unavailable => l10n.routeUnavailable,
      RouteStatus.notFound => l10n.routeNotFound,
    };
    return [
      if (route != null) ...[
        const SizedBox(height: AppSpacing.md),
        _RouteCard(route: route),
        const SizedBox(height: AppSpacing.md),
        NoteBanner(icon: TablerIcons.info_circle, message: l10n.routeSavedNote),
      ],
      if (note != null) ...[
        const SizedBox(height: AppSpacing.md),
        NoteBanner(
          icon: TablerIcons.info_circle,
          message: note,
          announce: true,
        ),
      ],
    ];
  }

  List<Widget> _searchResult(BuildContext context, StartJourneyState journey) {
    final l10n = context.l10n;
    final note = switch (journey.status) {
      DestinationSearchStatus.idle || DestinationSearchStatus.found => null,
      DestinationSearchStatus.searching => l10n.destinationSearching,
      DestinationSearchStatus.nothingFound => l10n.destinationNotFound,
      DestinationSearchStatus.unreachable => l10n.destinationSearchOffline,
      DestinationSearchStatus.unavailable => l10n.destinationSearchUnavailable,
    };
    return [
      if (note != null)
        NoteBanner(
          icon: TablerIcons.info_circle,
          message: note,
          announce: true,
        ),
      if (journey.status == DestinationSearchStatus.found)
        AppListCard(
          rows: [
            for (final place in journey.places)
              AppListRow(
                title: place.name,
                subtitle: place.address.isEmpty ? null : place.address,
                leading: const Icon(
                  TablerIcons.map_pin,
                  size: AppSizes.rowIcon,
                  color: AppColors.ink,
                ),
                onTap: () => _choose(place),
              ),
          ],
        ),
      if (note != null || journey.status == DestinationSearchStatus.found)
        const SizedBox(height: AppSpacing.md),
    ];
  }

  void _choose(Destination place) {
    _search.text = place.name;
    FocusScope.of(context).unfocus();
    ref.read(startJourneyProvider.notifier).choose(place);
  }

  Future<void> _startMonitoring() async {
    final started = await ref
        .read(startJourneyProvider.notifier)
        .startMonitoring();
    if (started && mounted) {
      // TODO(J5): open SCR-11 Active journey instead.
      context.go(AppRoute.home.path);
    }
  }
}

/// The route's distance and how long the drive takes (FR-13, FR-17). Screen
/// readers read it as one item.
class _RouteCard extends StatelessWidget {
  const _RouteCard({required this.route});

  final PlannedRoute route;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MergeSemantics(
      child: AppCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _RouteFigure(
                label: l10n.drivingRouteLabel,
                value: distanceOf(l10n, route.distanceMeters),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _RouteFigure(
                label: l10n.arrivalLabel,
                value: travelTimeOf(l10n, route.travelTime),
                atEnd: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A label with its value under it, at the card's start or, as in the
/// Figma, at its end.
class _RouteFigure extends StatelessWidget {
  const _RouteFigure({
    required this.label,
    required this.value,
    this.atEnd = false,
  });

  final String label;
  final String value;
  final bool atEnd;

  @override
  Widget build(BuildContext context) {
    final textAlign = atEnd ? TextAlign.end : TextAlign.start;
    return Column(
      crossAxisAlignment: atEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.rowSubtitle, textAlign: textAlign),
        Text(value, style: AppTextStyles.cardValue, textAlign: textAlign),
      ],
    );
  }
}
