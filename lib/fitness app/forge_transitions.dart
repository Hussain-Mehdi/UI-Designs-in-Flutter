import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'forge_style.dart';

/// Rect of the widget behind [context] in global coordinates.
Rect forgeRectOf(BuildContext context) {
  final box = context.findRenderObject()! as RenderBox;
  return box.localToGlobal(Offset.zero) & box.size;
}

/// Frame expand: the next page starts shrunk into the tapped card's frame,
/// rounded like the card, and opens out to fill the screen while the page
/// behind sinks into shadow. Reversing folds it back into the card.
Route<T> forgeFrameRoute<T>(Widget page, {required Rect from}) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 720),
    reverseTransitionDuration: const Duration(milliseconds: 560),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (context, animation, _, child) {
      if (ForgeMotion.reduced(context)) {
        return FadeTransition(opacity: animation, child: child);
      }
      return FrameExpand(animation: animation, from: from, child: child);
    },
  );
}

class FrameExpand extends StatelessWidget {
  const FrameExpand({
    super.key,
    required this.animation,
    required this.from,
    required this.child,
  });

  final Animation<double> animation;
  final Rect from;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final page = RepaintBoundary(child: child);
    final curve = CurvedAnimation(
      parent: animation,
      curve: ForgeMotion.emphasized,
      reverseCurve: Curves.easeInCubic,
    );
    return AnimatedBuilder(
      animation: curve,
      child: page,
      builder: (context, page) {
        final t = curve.value;
        if (animation.isCompleted) return page!;
        // The page is laid out full-size, then scaled so its width matches
        // the frame; the clip shows only the frame's height of it, which is
        // the page's photo header — so the card's photo seems to grow.
        final scale = _lerp(from.width / size.width, 1, t);
        final left = _lerp(from.left, 0, t);
        final top = _lerp(from.top, 0, t);
        final height = _lerp(from.height, size.height, t);
        final radius = _lerp(26, 0, t);
        return Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: 0.7 * t),
                ),
              ),
            ),
            Positioned(
              left: left,
              top: top,
              width: size.width * scale,
              height: height,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: OverflowBox(
                  alignment: Alignment.topLeft,
                  minWidth: size.width * scale,
                  maxWidth: size.width * scale,
                  minHeight: size.height * scale,
                  maxHeight: size.height * scale,
                  child: FittedBox(
                    alignment: Alignment.topLeft,
                    child: SizedBox.fromSize(size: size, child: page),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}

/// Volt flood: a lime disc bursts out of [origin] to cover the screen, then
/// the next page opens through it from the centre like an iris.
Route<T> forgeFloodRoute<T>(Widget page, {required Offset origin}) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 950),
    reverseTransitionDuration: const Duration(milliseconds: 450),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (context, animation, _, child) {
      if (ForgeMotion.reduced(context)) {
        return FadeTransition(opacity: animation, child: child);
      }
      return VoltFlood(animation: animation, origin: origin, child: child);
    },
  );
}

class VoltFlood extends StatelessWidget {
  const VoltFlood({
    super.key,
    required this.animation,
    required this.origin,
    required this.child,
  });

  final Animation<double> animation;
  final Offset origin;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final page = RepaintBoundary(child: child);
    return AnimatedBuilder(
      animation: animation,
      child: page,
      builder: (context, page) {
        final t = animation.value;
        if (t >= 1) return page!;
        // Leaving simply fades; the flood is an entrance-only moment.
        if (animation.status == AnimationStatus.reverse) {
          return Opacity(opacity: t, child: page);
        }
        final size = MediaQuery.sizeOf(context);
        final flood = const Interval(
          0,
          0.55,
          curve: Curves.easeInCubic,
        ).transform(t);
        final iris = const Interval(
          0.45,
          1,
          curve: ForgeMotion.emphasized,
        ).transform(t);
        final centre = size.center(Offset.zero);
        return Stack(
          fit: StackFit.expand,
          children: [
            ClipPath(
              clipper: _CircleClip(origin, _reach(origin, size) * flood),
              child: const ColoredBox(color: ForgePalette.volt),
            ),
            if (iris > 0)
              ClipPath(
                clipper: _CircleClip(centre, _reach(centre, size) * iris),
                child: page,
              ),
          ],
        );
      },
    );
  }

  /// Distance from [p] to the farthest corner.
  static double _reach(Offset p, Size s) {
    final dx = math.max(p.dx, s.width - p.dx);
    final dy = math.max(p.dy, s.height - p.dy);
    return math.sqrt(dx * dx + dy * dy);
  }
}

class _CircleClip extends CustomClipper<Path> {
  const _CircleClip(this.centre, this.radius);

  final Offset centre;
  final double radius;

  @override
  Path getClip(Size size) =>
      Path()..addOval(Rect.fromCircle(center: centre, radius: radius));

  @override
  bool shouldReclip(_CircleClip old) =>
      old.radius != radius || old.centre != centre;
}
