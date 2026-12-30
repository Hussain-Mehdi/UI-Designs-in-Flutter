import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'drone_model.dart';
import 'drone_widgets.dart';

/// Where a render of [imageSize] lands when fitted (contain) into [box].
Rect droneImageRect(Size imageSize, Size box) {
  final aspect = imageSize.width / imageSize.height;
  var w = box.width;
  var h = w / aspect;
  if (h > box.height) {
    h = box.height;
    w = h * aspect;
  }
  return Rect.fromCenter(center: box.center(Offset.zero), width: w, height: h);
}

/// A product render with spinning propeller discs drawn over each rotor.
///
/// [spin] (0–1) fades the discs in, so a drone can "spin up" for lift-off.
/// Without a size it fills the space it is given.
class DroneRender extends StatefulWidget {
  const DroneRender({
    super.key,
    required this.drone,
    this.spin = 1,
    this.width,
    this.height,
  });

  final DroneModel drone;
  final double spin;
  final double? width;
  final double? height;

  @override
  State<DroneRender> createState() => _DroneRenderState();
}

class _DroneRenderState extends State<DroneRender>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rotor = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = DroneMotion.reduced(context);
    _sync();
  }

  @override
  void didUpdateWidget(covariant DroneRender oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final run = widget.spin > 0 && !_reduced;
    if (run && !_rotor.isAnimating) {
      _rotor.repeat();
    } else if (!run && _rotor.isAnimating) {
      _rotor.stop();
    }
  }

  @override
  void dispose() {
    _rotor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final drone = widget.drone;
    final content = LayoutBuilder(
      builder: (context, constraints) {
        final box = constraints.biggest;
        final rect = droneImageRect(drone.imageSize, box);
        return Stack(
          children: [
            Positioned.fromRect(
              rect: rect,
              child: droneImage(
                drone.image,
                decodeWidth: droneDecodeWidth,
                fit: BoxFit.fill,
              ),
            ),
            if (widget.spin > 0)
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _RotorPainter(
                        drone: drone,
                        rect: rect,
                        spin: widget.spin,
                        phase: _rotor,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
    if (widget.width == null && widget.height == null) {
      return SizedBox.expand(child: content);
    }
    return SizedBox(width: widget.width, height: widget.height, child: content);
  }
}

class _RotorPainter extends CustomPainter {
  _RotorPainter({
    required this.drone,
    required this.rect,
    required this.spin,
    required this.phase,
  }) : super(repaint: phase);

  final DroneModel drone;
  final Rect rect;
  final double spin;
  final Animation<double> phase;

  @override
  void paint(Canvas canvas, Size size) {
    final s = spin.clamp(0.0, 1.0);
    if (s == 0) return;
    for (var i = 0; i < drone.rotors.length; i++) {
      final r = drone.rotors[i];
      final center = rect.topLeft + Offset(r.x * rect.width, r.y * rect.height);
      final radius = r.radius * rect.width;
      // Neighbouring rotors counter-rotate, like the real thing.
      final dir = i.isEven ? 1.0 : -1.0;
      final angle = dir * phase.value * 2 * math.pi * 4 + i * 0.9;

      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(r.tiltDegrees * math.pi / 180);
      canvas.scale(1, drone.rotorFlatness);

      final disc = Rect.fromCircle(center: Offset.zero, radius: radius);
      // Motion-blur disc: clear at the hub, denser towards the tips.
      canvas.drawCircle(
        Offset.zero,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: 0),
              DronePalette.ink.withValues(alpha: 0.05 * s),
              DronePalette.ink.withValues(alpha: 0.11 * s),
              DronePalette.ink.withValues(alpha: 0),
            ],
            stops: const [0.15, 0.6, 0.92, 1],
          ).createShader(disc),
      );
      // Two sweeping blade streaks.
      canvas.drawCircle(
        Offset.zero,
        radius * 0.97,
        Paint()
          ..shader = SweepGradient(
            transform: GradientRotation(angle),
            colors: [
              DronePalette.ink.withValues(alpha: 0),
              DronePalette.ink.withValues(alpha: 0.22 * s),
              DronePalette.ink.withValues(alpha: 0),
              DronePalette.ink.withValues(alpha: 0),
              DronePalette.ink.withValues(alpha: 0.22 * s),
              DronePalette.ink.withValues(alpha: 0),
            ],
            stops: const [0, 0.1, 0.32, 0.5, 0.6, 0.82],
          ).createShader(disc),
      );
      // Bright rim where the tips catch the light.
      canvas.drawCircle(
        Offset.zero,
        radius * 0.96,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = Colors.white.withValues(alpha: 0.35 * s),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _RotorPainter old) =>
      old.drone != drone || old.rect != rect || old.spin != spin;
}

/// Curved path for every drone hero, so flights travel in an arc.
RectTween droneRectTween(Rect? begin, Rect? end) =>
    MaterialRectArcTween(begin: begin, end: end);

/// Lift-off: during a hero flight the drone spins up, rises and banks into
/// the turn; on the way back it settles down and the rotors wind down.
HeroFlightShuttleBuilder droneLiftOffShuttle(DroneModel drone) {
  return (context, animation, direction, fromContext, toContext) {
    final push = direction == HeroFlightDirection.push;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = animation.value;
        final arc = math.sin(math.pi * t);
        // Spin follows the flight: up on push, down as it lands on pop.
        final spin = Curves.easeOut.transform(t);
        return Transform.translate(
          offset: Offset(0, -34 * arc),
          child: Transform.rotate(
            angle: (push ? -0.11 : 0.08) * arc,
            child: DroneRender(drone: drone, spin: math.max(spin, 0.15)),
          ),
        );
      },
    );
  };
}

/// Flies a small copy of [drone] from [from] into [to] (the cart), then
/// pulses a ring there. [onArrive] fires the moment it lands.
void flyDroneToCart({
  required BuildContext context,
  required DroneModel drone,
  required Rect from,
  required Rect to,
  required VoidCallback onArrive,
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _CartFlight(
      drone: drone,
      from: from,
      to: to,
      onArrive: onArrive,
      onDone: () => entry.remove(),
    ),
  );
  overlay.insert(entry);
}

class _CartFlight extends StatefulWidget {
  const _CartFlight({
    required this.drone,
    required this.from,
    required this.to,
    required this.onArrive,
    required this.onDone,
  });

  final DroneModel drone;
  final Rect from;
  final Rect to;
  final VoidCallback onArrive;
  final VoidCallback onDone;

  @override
  State<_CartFlight> createState() => _CartFlightState();
}

class _CartFlightState extends State<_CartFlight>
    with SingleTickerProviderStateMixin {
  static const double _landAt = 0.74;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1250),
  );
  bool _arrived = false;

  @override
  void initState() {
    super.initState();
    _c.addListener(() {
      if (!_arrived && _c.value >= _landAt) {
        _arrived = true;
        widget.onArrive();
      }
    });
    _c.forward().whenComplete(widget.onDone);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Offset _bezier(Offset a, Offset ctrl, Offset b, double t) {
    final u = 1 - t;
    return a * (u * u) + ctrl * (2 * u * t) + b * (t * t);
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.from.center;
    final b = widget.to.center;
    // Lift up and over before dropping into the cart.
    // Kept on screen even when the cart sits right at the top.
    final ctrl = Offset(
      a.dx + (b.dx - a.dx) * 0.2,
      math.max(
        MediaQuery.paddingOf(context).top + 8,
        math.min(a.dy, b.dy) - 140,
      ),
    );
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final raw = (_c.value / _landAt).clamp(0.0, 1.0);
          final t = Curves.easeInOutCubic.transform(raw);
          final pos = _bezier(a, ctrl, b, t);
          // Peels off the hero at 70% size and shrinks fast, so it never
          // reads as a second full-size drone.
          final startW = widget.from.width * 0.7;
          final w = startW + (26 - startW) * Curves.easeOutCubic.transform(raw);
          final h = w / (widget.from.width / widget.from.height);
          final fade = raw < 0.85 ? 1.0 : 1 - (raw - 0.85) / 0.15;

          final ring = ((_c.value - _landAt) / (1 - _landAt)).clamp(0.0, 1.0);
          return Stack(
            children: [
              // Trail of fading dots behind the drone.
              for (var k = 1; k <= 6; k++)
                if (raw - k * 0.035 > 0 && raw < 1)
                  _dot(
                    _bezier(
                      a,
                      ctrl,
                      b,
                      Curves.easeInOutCubic.transform(raw - k * 0.035),
                    ),
                    (1 - k / 7) * 0.5 * fade,
                    6 - k * 0.6,
                  ),
              if (raw < 1)
                Positioned(
                  left: pos.dx - w / 2,
                  top: pos.dy - h / 2,
                  width: w,
                  height: h,
                  child: Opacity(
                    opacity: fade.clamp(0.0, 1.0),
                    child: Transform.rotate(
                      angle: -0.35 * math.sin(math.pi * raw),
                      child: DroneRender(drone: widget.drone),
                    ),
                  ),
                ),
              if (ring > 0)
                Positioned(
                  left: b.dx - 40,
                  top: b.dy - 40,
                  width: 80,
                  height: 80,
                  child: CustomPaint(painter: _RingPainter(ring)),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _dot(Offset p, double alpha, double size) {
    return Positioned(
      left: p.dx - size / 2,
      top: p.dy - size / 2,
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: DronePalette.accent.withValues(alpha: alpha.clamp(0.0, 1.0)),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final e = Curves.easeOutCubic.transform(t);
    canvas.drawCircle(
      size.center(Offset.zero),
      14 + 24 * e,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * (1 - e) + 0.5
        ..color = DronePalette.accent.withValues(alpha: 1 - e),
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.t != t;
}
