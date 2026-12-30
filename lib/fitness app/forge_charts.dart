import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'forge_style.dart';

/// Three concentric activity rings (move, train, steps). Values above 1 keep
/// winding past the start. When [values] change the rings sweep from the old
/// to the new values; a ring that crosses 100% throws a burst of sparks.
class ForgeRings extends StatefulWidget {
  const ForgeRings({
    super.key,
    required this.values,
    this.size = 150,
    this.stroke = 16,
    this.from,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 1500),
    this.center,
  });

  final List<double> values;

  /// Values to sweep from on first build; defaults to empty rings.
  final List<double>? from;
  final double size;
  final double stroke;
  final Duration delay;
  final Duration duration;
  final Widget? center;

  static const List<Color> colors = [
    ForgePalette.volt,
    ForgePalette.ember,
    ForgePalette.aqua,
  ];

  @override
  State<ForgeRings> createState() => _ForgeRingsState();
}

class _ForgeRingsState extends State<ForgeRings>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late List<double> _from = widget.from ?? List.filled(3, 0);
  late List<double> _to = widget.values;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (ForgeMotion.reduced(context)) {
      _c.value = 1;
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void didUpdateWidget(ForgeRings old) {
    super.didUpdateWidget(old);
    if (_listEquals(old.values, widget.values)) return;
    _from = _current;
    _to = widget.values;
    if (ForgeMotion.reduced(context)) {
      _c.value = 1;
    } else {
      _c.forward(from: 0);
    }
  }

  List<double> get _current {
    final t = Curves.easeOutCubic.transform(_c.value);
    return [for (var i = 0; i < 3; i++) _from[i] + (_to[i] - _from[i]) * t];
  }

  static bool _listEquals(List<double> a, List<double> b) {
    for (var i = 0; i < 3; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) {
          final now = _current;
          // Sparks start where each ring crossed 100% during this sweep.
          final bursts = <double>[];
          final t = Curves.easeOutCubic.transform(_c.value);
          for (var i = 0; i < 3; i++) {
            final a = _from[i];
            final b = _to[i];
            if (a < 1 && b >= 1) {
              final cross = (1 - a) / (b - a);
              bursts.add(t < cross ? -1 : ((t - cross) / 0.35).clamp(0.0, 1.0));
            } else {
              bursts.add(-1);
            }
          }
          return CustomPaint(
            painter: _RingsPainter(
              values: now,
              stroke: widget.stroke,
              bursts: bursts,
            ),
            child: child,
          );
        },
        child: Center(child: widget.center),
      ),
    );
  }
}

class _RingsPainter extends CustomPainter {
  const _RingsPainter({
    required this.values,
    required this.stroke,
    required this.bursts,
  });

  final List<double> values;
  final double stroke;
  final List<double> bursts;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    for (var i = 0; i < 3; i++) {
      final color = ForgeRings.colors[i];
      final r = size.width / 2 - stroke / 2 - i * (stroke + 3);
      if (r <= 0) continue;
      final rect = Rect.fromCircle(center: c, radius: r);
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..color = color.withValues(alpha: 0.16),
      );
      final v = values[i];
      if (v > 0.002) {
        final sweep = 2 * math.pi * v;
        // Dark-to-light along the arc itself. Past a full lap the gradient's
        // seam is rotated to sit under the ring's head.
        // The round start cap pokes out before the arc; begin the gradient
        // behind it so the cap takes the dark end, not the light one.
        final cap = stroke / 2 / r;
        final lapped = sweep > 2 * math.pi;
        final span = lapped ? 2 * math.pi : sweep + cap;
        final start = lapped ? -math.pi / 2 + sweep : -math.pi / 2 - cap;
        final arc = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..shader = SweepGradient(
            startAngle: 0,
            endAngle: span,
            transform: GradientRotation(start),
            colors: [
              Color.lerp(color, Colors.black, 0.25)!,
              color,
              Color.lerp(color, Colors.white, 0.25)!,
            ],
          ).createShader(rect);
        canvas.drawArc(
          rect,
          -math.pi / 2,
          math.min(sweep, 2 * math.pi - 0.001),
          false,
          arc,
        );
        if (v > 1) {
          // Over 100%: redraw the lead segment with a shadow so the overlap
          // reads as a second lap.
          final tip = -math.pi / 2 + sweep;
          final head = c + Offset(math.cos(tip), math.sin(tip)) * r;
          canvas.drawCircle(
            head,
            stroke / 2,
            Paint()
              ..color = Colors.black.withValues(alpha: 0.45)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
          );
          canvas.drawArc(rect, tip - 0.35, 0.35, false, arc);
        }
      }
      final b = bursts[i];
      if (b >= 0 && b < 1) _sparks(canvas, c, r, color, b);
    }
  }

  /// A ring of sparks flying out from the top of a closing ring.
  void _sparks(Canvas canvas, Offset c, double r, Color color, double t) {
    final origin = c + Offset(0, -r);
    final fade = 1 - t;
    for (var k = 0; k < 10; k++) {
      final angle = -math.pi / 2 + (k - 4.5) * 0.32;
      final dist = 6 + 34 * Curves.easeOutCubic.transform(t);
      final p = origin + Offset(math.cos(angle), math.sin(angle)) * dist;
      canvas.drawCircle(
        p,
        (k.isEven ? 2.6 : 1.8) * fade,
        Paint()..color = color.withValues(alpha: fade),
      );
    }
    canvas.drawCircle(
      origin,
      stroke * (0.6 + t),
      Paint()
        ..color = color.withValues(alpha: 0.5 * fade)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
  }

  @override
  bool shouldRepaint(_RingsPainter old) => true;
}

/// Seven daily bars that grow in one after another; today's bar is volt.
class ForgeWeekBars extends StatelessWidget {
  const ForgeWeekBars({super.key, required this.minutes, this.height = 120});

  final List<int> minutes;
  final double height;

  static const List<String> _days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final peak = minutes.fold<int>(1, math.max).toDouble();
    final today = minutes.length - 1;
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: i < minutes.length
                          ? _Bar(
                              key: ValueKey('forge-bar-$i'),
                              fraction: minutes[i] / peak,
                              today: i == today,
                              delay: Duration(milliseconds: 260 + 70 * i),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _days[i],
                    style: TextStyle(
                      color: i == today
                          ? ForgePalette.volt
                          : ForgePalette.faint,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    super.key,
    required this.fraction,
    required this.today,
    required this.delay,
  });

  final double fraction;
  final bool today;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final reduced = ForgeMotion.reduced(context);
    const grow = Duration(milliseconds: 700);
    final total = delay + grow;
    final lead = delay.inMicroseconds / total.inMicroseconds;
    return LayoutBuilder(
      builder: (context, box) => TweenAnimationBuilder<double>(
        // Re-runs from the current height whenever the value changes.
        tween: Tween(begin: 0, end: fraction),
        duration: reduced ? Duration.zero : total,
        curve: Interval(lead, 1, curve: Curves.easeOutBack),
        builder: (context, v, _) {
          final h = math.max(6.0, box.maxHeight * v);
          return Container(
            width: 14,
            height: h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7),
              color: today ? null : ForgePalette.raised,
              gradient: today
                  ? const LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Color(0xFF9BD10F), ForgePalette.volt],
                    )
                  : null,
              boxShadow: today
                  ? const [BoxShadow(color: Color(0x55D4FF3A), blurRadius: 12)]
                  : null,
            ),
          );
        },
      ),
    );
  }
}

/// Scrolling ECG trace with a glowing head. [beat] is the 0..1 phase of the
/// current heartbeat, driven by the caller so it follows the live BPM.
class ForgeHeartLine extends StatelessWidget {
  const ForgeHeartLine({
    super.key,
    required this.phase,
    this.color = ForgePalette.ember,
  });

  /// Total beats elapsed (fractional); the trace scrolls by one beat per 1.
  final double phase;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _HeartPainter(phase, color),
      size: Size.infinite,
    );
  }
}

class _HeartPainter extends CustomPainter {
  const _HeartPainter(this.phase, this.color);

  final double phase;
  final Color color;

  /// One beat as (x, y) points: flat, P bump, QRS spike, T bump, flat.
  static const List<Offset> _beat = [
    Offset(0, 0),
    Offset(0.18, 0),
    Offset(0.24, -0.12),
    Offset(0.3, 0),
    Offset(0.38, 0),
    Offset(0.42, 0.18),
    Offset(0.47, -1),
    Offset(0.53, 0.42),
    Offset(0.58, 0),
    Offset(0.7, 0),
    Offset(0.78, -0.22),
    Offset(0.86, 0),
    Offset(1, 0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    const beatsVisible = 3.2;
    final beatW = size.width / beatsVisible;
    final mid = size.height * 0.62;
    final amp = size.height * 0.5;
    final shift = (phase % 1) * beatW;
    final path = Path();
    var first = true;
    for (var b = -1; b <= beatsVisible + 1; b++) {
      for (final p in _beat) {
        final x = (b + p.dx) * beatW - shift;
        final y = mid + p.dy * amp;
        if (first) {
          path.moveTo(x, y);
          first = false;
        } else {
          path.lineTo(x, y);
        }
      }
    }
    final rect = Offset.zero & size;
    canvas.save();
    canvas.clipRect(rect);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round
        ..shader = LinearGradient(
          colors: [color.withValues(alpha: 0), color, color],
          stops: const [0, 0.55, 1],
        ).createShader(rect),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HeartPainter old) => old.phase != phase;
}
