import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:safetysystem/core/constants.dart';
import 'package:safetysystem/core/l10n/l10n.dart';
import 'package:safetysystem/core/theme/app_colors.dart';
import 'package:safetysystem/core/theme/app_dimensions.dart';
import 'package:safetysystem/core/theme/app_text_styles.dart';

/// The two SOS buttons, as in the Figma.
enum SosButtonSize {
  /// SCR-09 Home: "SOS" and "Hold 2 sec" in a light red ring.
  large(
    button: AppSizes.sosButton,
    ring: AppSizes.sosRing,
    padding: AppSpacing.xl,
    tintedRing: true,
  ),

  /// SCR-11 Active journey: "SOS" alone, beside End journey; its ring shows
  /// only while it is held.
  small(
    button: AppSizes.smallSosButton,
    ring: AppSizes.smallSosRing,
    padding: AppSpacing.sm,
    tintedRing: false,
  );

  const SosButtonSize({
    required this.button,
    required this.ring,
    required this.padding,
    required this.tintedRing,
  });

  final double button;
  final double ring;

  /// Between the circle's edge and its labels.
  final double padding;
  final bool tintedRing;
}

/// The SOS button: red, in a ring (SRS 4.5). Held for 2 seconds, it calls
/// [onActivate]; the ring fills red meanwhile, so the user sees the hold
/// working. Letting go sooner, or dragging, does nothing (FR-1, USE-1). Its
/// labels shrink to stay inside the circle at large text sizes (UI-7).
class SosButton extends StatefulWidget {
  const SosButton({
    required this.onActivate,
    this.size = SosButtonSize.large,
    super.key,
  });

  final VoidCallback onActivate;
  final SosButtonSize size;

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
    final size = widget.size;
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
            painter: _HoldRing(_hold, size),
            child: SizedBox.square(
              dimension: size.ring,
              child: Center(
                child: Container(
                  width: size.button,
                  height: size.button,
                  padding: EdgeInsets.all(size.padding),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.emergency,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: switch (size) {
                      SosButtonSize.large => Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(l10n.sosButton, style: AppTextStyles.sosLabel),
                          Text(l10n.sosHold, style: AppTextStyles.sosHint),
                        ],
                      ),
                      SosButtonSize.small => Text(
                        l10n.sosButton,
                        style: AppTextStyles.smallSosLabel,
                      ),
                    },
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

/// The ring around the button, filling red from the top as the button is
/// held; light red underneath on the large button.
class _HoldRing extends CustomPainter {
  _HoldRing(this._progress, this._size) : super(repaint: _progress);

  final Animation<double> _progress;
  final SosButtonSize _size;

  static const _top = -math.pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final circle = Offset.zero & size;
    final width = (_size.ring - _size.button) / 2;
    if (_size.tintedRing) {
      canvas.drawOval(circle, Paint()..color = AppColors.emergencyTint);
    }
    if (_progress.value > 0) {
      canvas.drawArc(
        circle.deflate(width / 2),
        _top,
        2 * math.pi * _progress.value,
        false,
        Paint()
          ..color = AppColors.emergency
          ..style = PaintingStyle.stroke
          ..strokeWidth = width,
      );
    }
  }

  @override
  bool shouldRepaint(_HoldRing oldDelegate) =>
      oldDelegate._progress != _progress || oldDelegate._size != _size;
}
