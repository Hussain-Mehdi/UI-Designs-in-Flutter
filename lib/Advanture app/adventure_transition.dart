import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import 'adventure_style.dart';

/// "Ridgeline reveal": three mountain ranges sweep up the screen one behind
/// the other (sunset, pine, then the page itself), with the tallest peak
/// rising from wherever the user tapped. Reversing lets the ranges sink back
/// down in the opposite order.
Route<T> trailRidgeRoute<T>(Widget page, {double originX = 0.5}) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 1050),
    reverseTransitionDuration: const Duration(milliseconds: 720),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (context, animation, secondary, child) {
      if (TrailMotion.reduced(context)) {
        return FadeTransition(opacity: animation, child: child);
      }
      return RidgeReveal(
        animation: animation,
        originX: originX.clamp(0.15, 0.85),
        child: child,
      );
    },
  );
}

/// Horizontal centre of [context]'s render box as a fraction of the screen,
/// so the main peak grows out of the card that was tapped.
double trailOriginOf(BuildContext context) {
  final box = context.findRenderObject();
  final width = MediaQuery.sizeOf(context).width;
  if (box is! RenderBox || !box.hasSize || width == 0) return 0.5;
  final centre = box.localToGlobal(box.size.center(Offset.zero));
  return centre.dx / width;
}

class RidgeReveal extends StatelessWidget {
  const RidgeReveal({
    super.key,
    required this.animation,
    required this.originX,
    required this.child,
  });

  final Animation<double> animation;
  final double originX;
  final Widget child;

  static const Curve _rise = Cubic(0.65, 0, 0.25, 1);

  double _layer(double t, double begin, double end) =>
      _rise.transform(((t - begin) / (end - begin)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    // The child is built once and only re-clipped each frame.
    final page = RepaintBoundary(child: child);
    return AnimatedBuilder(
      animation: animation,
      child: page,
      builder: (context, page) {
        final t = animation.value;
        if (t >= 1) return page!;

        final back = _layer(t, 0.0, 0.62);
        final middle = _layer(t, 0.12, 0.8);
        final front = _layer(t, 0.26, 1.0);

        return Stack(
          fit: StackFit.expand,
          children: [
            // Dim the screen underneath so the ranges read as depth.
            IgnorePointer(
              child: ColoredBox(
                color: TrailPalette.pineDeep.withValues(
                  alpha: 0.45 * Curves.easeOut.transform(t.clamp(0.0, 0.5) * 2),
                ),
              ),
            ),
            _Range(
              progress: back,
              originX: originX,
              layer: 0,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFFB37A), Color(0xFFF2603A)],
                  ),
                ),
              ),
            ),
            _Range(
              progress: middle,
              originX: originX,
              layer: 1,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF2A7266), TrailPalette.pineDeep],
                  ),
                ),
              ),
            ),
            _Range(
              progress: front,
              originX: originX,
              layer: 2,
              snowLine: true,
              // The page settles from a slight zoom as it is uncovered.
              child: Transform.scale(
                scale: lerpDouble(1.12, 1, front)!,
                alignment: Alignment.bottomCenter,
                child: page,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Range extends StatelessWidget {
  const _Range({
    required this.progress,
    required this.originX,
    required this.layer,
    required this.child,
    this.snowLine = false,
  });

  final double progress;
  final double originX;
  final int layer;
  final bool snowLine;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (progress <= 0) return const SizedBox.shrink();
    final ridge = Ridgeline(
      progress: progress,
      originX: originX,
      layer: layer,
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipPath(clipper: _RidgeClipper(ridge), child: child),
        if (snowLine && progress < 1)
          IgnorePointer(
            child: CustomPaint(painter: _SnowLinePainter(ridge)),
          ),
      ],
    );
  }
}

/// A mountain-range silhouette made of overlapping triangular peaks. The
/// area *below* the ridge is revealed; [progress] lifts the whole range from
/// fully below the screen (0) to fully above it (1).
class Ridgeline {
  const Ridgeline({
    required this.progress,
    required this.originX,
    required this.layer,
  });

  final double progress;
  final double originX;
  final int layer;

  // (centre offset from origin, height, half-width) as screen fractions.
  static const List<List<(double, double, double)>> _peaks = [
    [(0, 1, 0.46), (-0.4, 0.7, 0.3), (0.36, 0.62, 0.26), (-0.82, 0.5, 0.3), (0.78, 0.56, 0.3)],
    [(0.04, 0.9, 0.42), (-0.33, 0.58, 0.26), (0.42, 0.72, 0.3), (-0.72, 0.6, 0.3), (0.86, 0.48, 0.28)],
    [(0, 0.82, 0.4), (-0.3, 0.52, 0.22), (0.28, 0.6, 0.24), (-0.64, 0.66, 0.3), (0.66, 0.5, 0.3)],
  ];

  double _depth(double x) {
    var best = 0.0;
    for (final (c, h, w) in _peaks[layer]) {
      final d = h * (1 - (x - (originX + c)).abs() / w);
      if (d > best) best = d;
    }
    return best;
  }

  List<Offset> _ridge(Size size) {
    final amp = size.height * 0.26 * (1 - progress * 0.55);
    final base = lerpDouble(size.height + amp, 0, progress)!;

    // Sample evenly, plus every apex so peaks stay sharp.
    final xs = <double>{for (var i = 0; i <= 60; i++) i / 60};
    for (final (c, _, _) in _peaks[layer]) {
      final apex = originX + c;
      if (apex > 0 && apex < 1) xs.add(apex);
    }
    return [
      for (final x in xs.toList()..sort())
        Offset(x * size.width, base - amp * _depth(x)),
    ];
  }

  /// Everything below the ridge.
  Path area(Size size) {
    final p = Path()..moveTo(0, size.height);
    for (final o in _ridge(size)) {
      p.lineTo(o.dx, o.dy);
    }
    return p
      ..lineTo(size.width, size.height)
      ..close();
  }

  /// Just the ridge, for the snow-line stroke.
  Path edge(Size size) => Path()..addPolygon(_ridge(size), false);
}

class _RidgeClipper extends CustomClipper<Path> {
  const _RidgeClipper(this.ridge);

  final Ridgeline ridge;

  @override
  Path getClip(Size size) => ridge.area(size);

  @override
  bool shouldReclip(_RidgeClipper old) =>
      old.ridge.progress != ridge.progress || old.ridge.originX != ridge.originX;
}

class _SnowLinePainter extends CustomPainter {
  const _SnowLinePainter(this.ridge);

  final Ridgeline ridge;

  @override
  void paint(Canvas canvas, Size size) {
    final edge = ridge.edge(size);
    final fade = (1 - ridge.progress).clamp(0.0, 0.3) / 0.3;
    canvas.drawPath(
      edge,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = TrailPalette.sunset.withValues(alpha: 0.35 * fade)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawPath(
      edge,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white.withValues(alpha: 0.9 * fade),
    );
  }

  @override
  bool shouldRepaint(_SnowLinePainter old) =>
      old.ridge.progress != ridge.progress;
}
