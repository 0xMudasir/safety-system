import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/di/sync_providers.dart';
import 'package:safetysystem/core/l10n/generated/app_localizations.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/routing/app_route.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_header.dart';
import 'package:safetysystem/core/widgets/app_navigation_bar.dart';
import 'package:safetysystem/core/widgets/connection_chip.dart';
import 'package:safetysystem/core/widgets/screen_body.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_controller.dart';
import 'package:safetysystem/features/home/domain/greeting.dart';
import 'package:safetysystem/features/home/home_providers.dart';
import 'package:safetysystem/features/home/presentation/journey_card.dart';
import 'package:safetysystem/features/home/presentation/sos_button.dart';
import 'package:safetysystem/features/journey/presentation/active_journey_controller.dart';

/// SCR-09 Home: the main emergency interface (FR-1, FR-49, UC-02).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final journeyActive = ref.watch(activeJourneyProvider) != null;
    return Scaffold(
      appBar: AppHeader(title: AppTab.home.label(l10n)),
      body: ScreenBody(
        content: [
          _Welcome(
            greeting: ref.watch(greetingProvider).value,
            connection: ref.watch(connectionProvider),
            onDiscreetTap: () =>
                unawaited(ref.read(emergencyProvider.notifier).discreetTap()),
          ),
          const SizedBox(height: AppSpacing.sosRing),
          Center(
            child: SosButton(
              onActivate: () =>
                  unawaited(ref.read(emergencyProvider.notifier).activateSos()),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.sosHint,
            style: AppTextStyles.body,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          JourneyCard(
            active: journeyActive,
            destinationName: journeyActive
                ? ref.watch(journeyOverviewProvider).value?.destinationName
                : null,
            onOpen: () => context.go(AppRoute.journey.path),
          ),
        ],
        actions: const [],
      ),
    );
  }
}

/// The greeting with the user's name, and whether the phone is online. The
/// greeting is also the discreet SOS (FR-3): a quick triple tap on it starts
/// the emergency. Nothing shows that it can be tapped, and a screen reader
/// doesn't offer it.
class _Welcome extends StatelessWidget {
  const _Welcome({
    required this.greeting,
    required this.connection,
    required this.onDiscreetTap,
  });

  /// Null until it is read.
  final Greeting? greeting;
  final AsyncValue<bool> connection;
  final VoidCallback onDiscreetTap;

  @override
  Widget build(BuildContext context) {
    final greeting = this.greeting;
    final name = greeting?.name;
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: onDiscreetTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (greeting != null)
                  Text(
                    _dayGreeting(greeting.dayPart, context.l10n),
                    style: AppTextStyles.body,
                  ),
                if (name != null) Text(name, style: AppTextStyles.heading),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        switch (connection) {
          AsyncData(:final value) => ConnectionChip(online: value),
          AsyncError() => const ConnectionChip(online: null),
          _ => const SizedBox.shrink(),
        },
      ],
    );
  }
}

String _dayGreeting(DayPart dayPart, AppLocalizations l10n) =>
    switch (dayPart) {
      DayPart.morning => l10n.greetingMorning,
      DayPart.afternoon => l10n.greetingAfternoon,
      DayPart.evening => l10n.greetingEvening,
    };
