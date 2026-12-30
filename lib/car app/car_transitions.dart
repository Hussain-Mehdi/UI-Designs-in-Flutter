import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'car_style.dart';

/// Route for photo cars. The page fades up quickly; the car itself is driven
/// in by [DriveIn], which reads this route's animation.
Route<T> carDriveRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 1100),
    reverseTransitionDuration: const Duration(milliseconds: 650),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (context, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(
        parent: animation,
        curve: const Interval(0, 0.32, curve: Curves.easeOut),
        reverseCurve: const Interval(0.5, 1, curve: Curves.easeIn),
      ),
      child: child,
    ),
  );
}

/// Drives its child (a side-on car photo facing left) in from the right edge
/// with speed streaks, then lets the nose dip as it brakes to a stop.
class DriveIn extends StatelessWidget {
  const DriveIn({super.key, required this.child, this.streakColor});

  final Widget child;
  final Color? streakColor;

  static const Interval _window = Interval(0.12, 1);

  @override
  Widget build(BuildContext context) {
    final animation = ModalRoute.of(context)?.animation;
    if (animation == null || CarMotion.reduced(context)) return child;
    return LayoutBuilder(
      builder: (context, box) {
        final width = MediaQuery.sizeOf(context).width;
        return AnimatedBuilder(
          animation: animation,
          child: child,
          builder: (context, child) {
            final t = _window.transform(animation.value);
            if (t >= 1) return child!;
            final travel = 1 - Curves.easeOutQuart.transform(t);
            // Speed is the derivative of travel: fast at first, zero at rest.
            final speed = math.pow(1 - t, 3).toDouble();
            // Brake dive: nose drops near the end, then springs back level.
            final dive = t < 0.62
                ? 0.0
                : math.sin(math.pi * ((t - 0.62) / 0.38)) * -0.028;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _StreakPainter(
                      speed: speed,
                      offset: travel * width,
                      color: streakColor ?? CarPalette.ion,
                    ),
                  ),
                ),
                Transform.translate(
                  offset: Offset(travel * (width + box.maxWidth * 0.3), 0),
                  child: Transform.rotate(
                    angle: dive,
                    alignment: const Alignment(0.6, 0.9),
                    child: child,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _StreakPainter extends CustomPainter {
  const _StreakPainter({
    required this.speed,
    required this.offset,
    required this.color,
  });

  final double speed;
  final double offset;
  final Color color;

  // (height fraction, length fraction, thickness) for each streak.
  static const List<(double, double, double)> _streaks = [
    (0.28, 0.55, 2),
    (0.42, 0.85, 1.4),
    (0.55, 0.65, 2.4),
    (0.68, 0.95, 1.2),
    (0.8, 0.5, 1.8),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (speed < 0.02) return;
    for (final (y, len, thick) in _streaks) {
      final start = offset + size.width * 0.55;
      final length = size.width * len * speed * 1.6;
      final rect = Rect.fromLTWH(start, size.height * y, length, thick);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(thick)),
        Paint()
          ..shader = LinearGradient(
            colors: [
              color.withValues(alpha: 0.9 * speed),
              color.withValues(alpha: 0),
            ],
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(_StreakPainter old) =>
      old.speed != speed || old.offset != offset;
}

/// Route for the spotlight card: the screen falls dark, then three showroom
/// spotlights switch on one after another (the first one flickers) and the
/// stage is lit.
Route<T> carSpotlightRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 1500),
    reverseTransitionDuration: const Duration(milliseconds: 700),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (context, animation, _, child) {
      if (CarMotion.reduced(context)) {
        return FadeTransition(opacity: animation, child: child);
      }
      return SpotlightReveal(animation: animation, child: child);
    },
  );
}

class SpotlightReveal extends StatelessWidget {
  const SpotlightReveal({
    super.key,
    required this.animation,
    required this.child,
  });

  final Animation<double> animation;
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
        // The page sits under the darkness; the lights cut through to it.
        final pageOpacity = const Interval(0, 0.1).transform(t);
        return Stack(
          fit: StackFit.expand,
          children: [
            Opacity(opacity: pageOpacity, child: page),
            IgnorePointer(child: CustomPaint(painter: _SpotlightPainter(t))),
          ],
        );
      },
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  const _SpotlightPainter(this.t);

  final double t;

  // Each light: horizontal position, switch-on window.
  static const List<(double, double, double)> _lights = [
    (0.5, 0.08, 0.3),
    (0.16, 0.3, 0.5),
    (0.84, 0.42, 0.62),
  ];

  double _on(double begin, double end) {
    final v = ((t - begin) / (end - begin)).clamp(0.0, 1.0);
    return Curves.easeOut.transform(v);
  }

  /// A fluorescent-style stutter as the first light catches.
  double _flicker(double v) {
    if (v <= 0 || v >= 1) return v;
    final stutter = (math.sin(v * 38) > 0.2) ? 1.0 : 0.25;
    return v < 0.6 ? v * stutter : v;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Darkness that fades away once every light is on.
    final dark = 1 - _on(0.62, 1);
    if (dark <= 0) return;

    final layer = Offset.zero & size;
    canvas.saveLayer(layer, Paint());
    canvas.drawRect(
      layer,
      Paint()..color = CarPalette.night.withValues(alpha: dark),
    );

    for (var i = 0; i < _lights.length; i++) {
      final (x, begin, end) = _lights[i];
      var v = _on(begin, end);
      if (i == 0) v = _flicker(v);
      if (v <= 0) continue;
      final top = Offset(size.width * x, -20);
      final floor = Offset(size.width * x, size.height * 0.62);
      // A soft cone: punch a gradient hole into the darkness...
      final cone = Path()
        ..moveTo(top.dx - 18, top.dy)
        ..lineTo(top.dx + 18, top.dy)
        ..lineTo(floor.dx + size.width * 0.36, floor.dy)
        ..lineTo(floor.dx - size.width * 0.36, floor.dy)
        ..close();
      canvas.drawPath(
        cone,
        Paint()
          ..blendMode = BlendMode.dstOut
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: 0.95 * v),
              Colors.black.withValues(alpha: 0.6 * v),
            ],
          ).createShader(cone.getBounds())
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24),
      );
      // ...a pool of light on the floor...
      final pool = Rect.fromCenter(
        center: floor,
        width: size.width * 0.9,
        height: size.width * 0.22,
      );
      canvas.drawOval(
        pool,
        Paint()
          ..blendMode = BlendMode.dstOut
          ..color = Colors.black.withValues(alpha: 0.85 * v)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
      );
      // ...and a bright lamp head at the ceiling.
      canvas.drawCircle(
        top.translate(0, 26),
        10,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.9 * v * dark)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SpotlightPainter old) => old.t != t;
}
