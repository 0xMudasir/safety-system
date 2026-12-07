import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';

/// The SOS button of SCR-09 Home: red, in a light red ring (SRS 4.5). Held
/// for 2 seconds, it calls [onActivate]; the ring fills red meanwhile, so the
/// user sees the hold working. Letting go sooner, or dragging, does nothing
/// (FR-1, USE-1). Its labels shrink to stay inside the circle at large text
/// sizes (UI-7).
class SosButton extends StatefulWidget {
  const SosButton({required this.onActivate, super.key});

  final VoidCallback onActivate;

  @override
  State<SosButton> createState() => _SosButtonState();
}

class _SosButtonState extends State<SosButton>
    with SingleTickerProviderStateMixin {
  late final _hold = AnimationController(
    vsync: this,
    duration: AppConstants.sosHoldDuration,
  )..addStatusListener(_onHoldChanged);

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  void _onHoldChanged(AnimationStatus status) {
    if (status.isCompleted) {
      _hold.reset();
      widget.onActivate();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // A screen reader's press and hold is deliberate, so it starts the
    // emergency at once.
    return MergeSemantics(
      child: Semantics(
        button: true,
        onLongPress: widget.onActivate,
        onLongPressHint: l10n.sosLongPressHint,
        child: GestureDetector(
          excludeFromSemantics: true,
          onTapDown: (_) => _hold.forward(),
          onTapUp: (_) => _hold.reset(),
          onTapCancel: _hold.reset,
          child: CustomPaint(
            painter: _HoldRing(_hold),
            child: SizedBox.square(
              dimension: AppSizes.sosRing,
              child: Center(
                child: Container(
                  width: AppSizes.sosButton,
                  height: AppSizes.sosButton,
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.emergency,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l10n.sosButton, style: AppTextStyles.sosLabel),
                        Text(l10n.sosHold, style: AppTextStyles.sosHint),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The light red ring around the button, filling red from the top as the
/// button is held.
class _HoldRing extends CustomPainter {
  _HoldRing(this._progress) : super(repaint: _progress);

  final Animation<double> _progress;

  static const _width = (AppSizes.sosRing - AppSizes.sosButton) / 2;
  static const _top = -math.pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final circle = Offset.zero & size;
    canvas.drawOval(circle, Paint()..color = AppColors.emergencyTint);
    if (_progress.value > 0) {
      canvas.drawArc(
        circle.deflate(_width / 2),
        _top,
        2 * math.pi * _progress.value,
        false,
        Paint()
          ..color = AppColors.emergency
          ..style = PaintingStyle.stroke
          ..strokeWidth = _width,
      );
    }
  }

  @override
  bool shouldRepaint(_HoldRing oldDelegate) =>
      oldDelegate._progress != _progress;
}
