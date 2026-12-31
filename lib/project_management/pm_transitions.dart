import 'package:flutter/material.dart';

/// The rect of [context]'s render box in global coordinates.
Rect globalRect(BuildContext context) {
  final box = context.findRenderObject() as RenderBox?;
  if (box == null || !box.hasSize) return Rect.zero;
  return box.localToGlobal(Offset.zero) & box.size;
}

/// Opens a daily plan with a colour wash.
///
/// The page itself choreographs the motion from the route's animation (see
/// [WashStage]); the route only supplies timing, so opening and closing are
/// exact mirrors.
Route<T> pmWashRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    opaque: true,
    transitionDuration: const Duration(milliseconds: 860),
    reverseTransitionDuration: const Duration(milliseconds: 600),
    pageBuilder: (context, animation, secondary) => page,
    transitionsBuilder: (context, animation, secondary, child) => child,
  );
}

/// Phases of the wash, all derived from one linear route value.
class WashPhases {
  WashPhases(this.t);

  final double t;

  static double _seg(double t, double a, double b, Curve c) =>
      c.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

  /// The card's rect grows to the screen.
  double get grow => _seg(t, 0, 0.6, const Cubic(0.4, 0, 0.1, 1));

  /// White turns into the project's pastel.
  double get tint => _seg(t, 0.04, 0.4, Curves.easeInOut);

  /// The card's own content fades away as it starts to move.
  double get preview => 1 - _seg(t, 0, 0.22, Curves.easeOut);

  /// Close and more buttons, and the drag handle.
  double get chrome => _seg(t, 0.44, 0.86, Curves.easeOut);

  /// The white sheet rises from the bottom.
  double get sheet => _seg(t, 0.3, 1, const Cubic(0.16, 1, 0.3, 1));
}

/// Paints the growing pastel card behind a daily plan.
class WashStage extends StatelessWidget {
  const WashStage({
    super.key,
    required this.phases,
    required this.origin,
    required this.color,
    this.preview,
  });

  final WashPhases phases;
  final Rect origin;
  final Color color;
  final Widget? preview;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final full = Offset.zero & size;
    final from = origin.isEmpty
        ? Rect.fromCenter(center: full.center, width: 0, height: 0)
        : origin;
    final g = phases.grow;
    final rect = Rect.lerp(from, full, g)!;
    final radius = 18 * (1 - g);
    return Stack(
      children: [
        // Dim the dashboard while the card takes over.
        Positioned.fill(
          child: IgnorePointer(
            child: ColoredBox(
              color: Colors.black.withValues(alpha: 0.14 * g * (1 - g) * 4),
            ),
          ),
        ),
        Positioned.fromRect(
          rect: rect,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Color.lerp(Colors.white, color, phases.tint),
                border: g < 0.98
                    ? Border.all(
                        color: const Color(0xFFEFEAE7).withValues(alpha: 1 - g),
                      )
                    : null,
                borderRadius: BorderRadius.circular(radius),
              ),
              child: preview == null || phases.preview <= 0
                  ? const SizedBox.expand()
                  : OverflowBox(
                      alignment: Alignment.topLeft,
                      minWidth: from.width,
                      maxWidth: from.width,
                      minHeight: from.height,
                      maxHeight: from.height,
                      child: Opacity(
                        opacity: phases.preview,
                        child: Material(
                          type: MaterialType.transparency,
                          child: preview,
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
