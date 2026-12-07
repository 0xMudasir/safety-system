import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/formatting/countdown.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';
import 'package:safetysystem/core/widgets/app_button.dart';
import 'package:safetysystem/features/emergency/domain/emergency_state.dart';
import 'package:safetysystem/features/emergency/emergency_providers.dart';
import 'package:safetysystem/features/emergency/presentation/emergency_controller.dart';
import 'package:safetysystem/features/emergency/presentation/safety_check_reason.dart';

/// SCR-12 Safety check: asks the user if they are safe, with the time left to
/// answer (FR-5, FR-6, UC-07). The router shows it while a check waits, so
/// it can't be left: the user answers, or the time runs out and help is sent.
class SafetyCheckScreen extends ConsumerWidget {
  const SafetyCheckScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: ColoredBox(
      color: AppColors.scrim,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: switch (ref.watch(emergencyProvider)) {
              final SafetyCheckPending pending => _SafetyCheckCard(
                pending: pending,
              ),
              NoEmergency() || EmergencyActive() => const SizedBox.shrink(),
            },
          ),
        ),
      ),
    ),
  );
}

/// The card from the Figma: the countdown, the question and its reason, the
/// two answers, and what happens without one.
class _SafetyCheckCard extends ConsumerWidget {
  const _SafetyCheckCard({required this.pending});

  final SafetyCheckPending pending;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(emergencyProvider.notifier);
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.dialog,
          AppSpacing.xxl,
          AppSpacing.dialog,
          AppSpacing.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: _Countdown(pending: pending)),
            const SizedBox(height: AppSpacing.md),
            Semantics(
              container: true,
              header: true,
              namesRoute: true,
              child: Text(
                l10n.safetyCheckTitle,
                style: AppTextStyles.heading,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              safetyCheckReasonOf(pending.check.reason, l10n),
              style: AppTextStyles.intro,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              kind: AppButtonKind.safe,
              icon: TablerIcons.circle_check,
              label: l10n.imSafe,
              onPressed: () => unawaited(controller.confirmSafe()),
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              kind: AppButtonKind.emergency,
              icon: TablerIcons.alert_triangle,
              label: l10n.safetyCheckNeedHelp,
              onPressed: () => unawaited(controller.requestHelp()),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.safetyCheckAutoHelp,
              style: AppTextStyles.note,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// The time left to answer, as a ring that empties and as minutes and
/// seconds, updated every second (FR-6).
class _Countdown extends ConsumerStatefulWidget {
  const _Countdown({required this.pending});

  final SafetyCheckPending pending;

  @override
  ConsumerState<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends ConsumerState<_Countdown> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(
      AppConstants.safetyCheckTick,
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pending = widget.pending;
    final left = ref.read(safetyCheckServiceProvider).timeLeft(pending);
    final total = pending.deadline.difference(pending.check.occurredAt);
    final seconds = (left.inMilliseconds / Duration.millisecondsPerSecond)
        .ceil();
    return Semantics(
      container: true,
      child: SizedBox.square(
        dimension: AppSizes.countdownRing,
        child: CustomPaint(
          painter: _CountdownRing(
            total.inMilliseconds == 0
                ? 0
                : left.inMilliseconds / total.inMilliseconds,
          ),
          child: Center(
            child: Text(
              countdownOf(seconds),
              style: AppTextStyles.heading,
              semanticsLabel: context.l10n.safetyCheckTimeLeft(seconds),
            ),
          ),
        ),
      ),
    );
  }
}

/// A grey ring with a black arc from the top for the share of time [left].
class _CountdownRing extends CustomPainter {
  const _CountdownRing(this.left);

  final double left;

  static const _top = -math.pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = (Offset.zero & size).deflate(AppSizes.countdownStroke / 2);
    canvas.drawOval(ring, _line(AppColors.border));
    if (left > 0) {
      canvas.drawArc(
        ring,
        _top,
        2 * math.pi * left,
        false,
        _line(AppColors.ink)..strokeCap = StrokeCap.round,
      );
    }
  }

  Paint _line(Color color) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = AppSizes.countdownStroke;

  @override
  bool shouldRepaint(_CountdownRing oldDelegate) => oldDelegate.left != left;
}
