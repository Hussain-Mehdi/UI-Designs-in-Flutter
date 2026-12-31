import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import 'management_style.dart';

/// Opens [page] by flipping the tapped card over: the card lifts from
/// [origin] toward the middle of the screen while turning edge-on, and the
/// page turns in from the other side as it grows to fill the screen. Back
/// flips it home again.
Route<T> mgmtFlipRoute<T>(Widget page, Rect origin, Widget preview) =>
    PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 760),
      reverseTransitionDuration: const Duration(milliseconds: 620),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (context, animation, _, child) {
        if (MgmtMotion.reduced(context)) {
          return FadeTransition(opacity: animation, child: child);
        }
        return FlipOpen(
          animation: animation,
          origin: origin,
          preview: preview,
          child: child,
        );
      },
    );

class FlipOpen extends StatelessWidget {
  const FlipOpen({
    super.key,
    required this.animation,
    required this.origin,
    required this.preview,
    required this.child,
  });

  final Animation<double> animation;
  final Rect origin;
  final Widget preview;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final screen = Offset.zero & size;
    // Where the card is edge-on: centered, a little larger than it was.
    final midW = math.min(origin.width * 1.5, size.width * 0.78);
    final mid = Rect.fromCenter(
      center: screen.center,
      width: midW,
      height: midW * origin.height / origin.width,
    );
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = Curves.easeInOutCubic.transform(animation.value);
        final dim = ColoredBox(
          color: MgmtPalette.callBg.withValues(
            alpha: 0.35 * math.sin(t * math.pi),
          ),
        );
        // The card has lifted out of the grid; leave its empty slot behind.
        final slot = Positioned.fromRect(
          rect: origin,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: MgmtPalette.page,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: MgmtPalette.tileDeep, width: 1.5),
              ),
            ),
          ),
        );
        if (t < 0.5) {
          // Front: the card turns away.
          final u = t * 2;
          final rect = Rect.lerp(origin, mid, Curves.easeOut.transform(u))!;
          return Stack(
            children: [
              slot,
              Positioned.fill(child: IgnorePointer(child: dim)),
              Positioned.fromRect(
                rect: rect,
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.0012)
                    ..rotateY(u * math.pi / 2),
                  child: IgnorePointer(
                    child: Material(
                      type: MaterialType.transparency,
                      child: FittedBox(
                        fit: BoxFit.fill,
                        child: SizedBox.fromSize(
                          size: origin.size,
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
        // Back: the page turns in and grows to the full screen.
        final v = (t - 0.5) * 2;
        final scale = lerpDouble(mid.width / size.width, 1, v)!;
        final center = Offset.lerp(mid.center, screen.center, v)!;
        final radius = 24 * (1 - v);
        return Stack(
          children: [
            slot,
            Positioned.fill(child: IgnorePointer(child: dim)),
            Positioned.fill(
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..translateByDouble(
                    center.dx - screen.center.dx,
                    center.dy - screen.center.dy,
                    0,
                    1,
                  )
                  ..rotateY(-(1 - v) * math.pi / 2)
                  ..scaleByDouble(scale, scale, 1, 1),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(radius / scale),
                  child: child,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Opens [page] in a circle that grows out of [center], such as a Join
/// button, and closes back into it.
Route<T> mgmtCircleRoute<T>(Widget page, Offset center) => PageRouteBuilder<T>(
  transitionDuration: const Duration(milliseconds: 640),
  reverseTransitionDuration: const Duration(milliseconds: 480),
  pageBuilder: (_, _, _) => page,
  transitionsBuilder: (context, animation, _, child) {
    if (MgmtMotion.reduced(context)) {
      return FadeTransition(opacity: animation, child: child);
    }
    final curved = CurvedAnimation(
      parent: animation,
      curve: const Cubic(0.4, 0, 0, 1),
      reverseCurve: Curves.easeInCubic,
    );
    return AnimatedBuilder(
      animation: curved,
      child: child,
      builder: (context, child) {
        final full = Offset.zero & MediaQuery.sizeOf(context);
        final reach = [
          full.topLeft,
          full.topRight,
          full.bottomLeft,
          full.bottomRight,
        ].map((p) => (p - center).distance).reduce(math.max);
        return ClipPath(
          clipper: _Circle(center, reach * curved.value),
          child: child,
        );
      },
    );
  },
);

class _Circle extends CustomClipper<Path> {
  const _Circle(this.center, this.radius);

  final Offset center;
  final double radius;

  @override
  Path getClip(Size size) =>
      Path()..addOval(Rect.fromCircle(center: center, radius: radius));

  @override
  bool shouldReclip(_Circle old) =>
      old.radius != radius || old.center != center;
}

/// The global rect of the widget that owns [context].
Rect globalRect(BuildContext context) {
  final box = context.findRenderObject() as RenderBox;
  return box.localToGlobal(Offset.zero) & box.size;
}
