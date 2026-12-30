import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import 'adventure_style.dart';
import 'advanture_home.dart';
import 'model.dart';

/// Brand intro: the ridge line draws itself, the sun rises behind it and the
/// wordmark settles in letter by letter before handing off to home.
class AdvantureSplash extends StatefulWidget {
  const AdvantureSplash({super.key});

  @override
  State<AdvantureSplash> createState() => _AdvantureSplashState();
}

class _AdvantureSplashState extends State<AdvantureSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  bool _left = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.isAnimating || _c.isCompleted) return;
    if (TrailMotion.reduced(context)) {
      _c.value = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) => _go());
    } else {
      _c.forward().whenComplete(_go);
    }
  }

  void _go() {
    if (!mounted || _left) return;
    _left = true;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 700),
        pageBuilder: (_, _, _) => const AdventureHome(),
        transitionsBuilder: (context, a, _, child) {
          final t = CurvedAnimation(parent: a, curve: TrailMotion.emphasized);
          return FadeTransition(
            opacity: t,
            child: ScaleTransition(
              scale: Tween(begin: 1.06, end: 1.0).animate(t),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _phase(double begin, double end, [Curve curve = Curves.linear]) {
    final v = ((_c.value - begin) / (end - begin)).clamp(0.0, 1.0);
    return curve.transform(v);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: TrailPalette.pineDeep,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _go,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final draw = _phase(0, 0.42, Curves.easeInOutCubic);
            final sun = _phase(0.28, 0.6, TrailMotion.emphasized);
            final word = _phase(0.45, 0.82);
            final tag = _phase(0.7, 0.92, Curves.easeOut);
            return Stack(
              fit: StackFit.expand,
              children: [
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF1B4B44), TrailPalette.pineDeep],
                    ),
                  ),
                ),
                // Warm glow that blooms as the sun rises.
                Align(
                  alignment: const Alignment(0, -0.12),
                  child: Opacity(
                    opacity: sun * 0.55,
                    child: Container(
                      width: 320,
                      height: 320,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [Color(0x66FF8A50), Color(0x00FF8A50)],
                        ),
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 112,
                        height: 92,
                        child: CustomPaint(
                          key: const ValueKey('trail-splash-logo'),
                          painter: TrailLogoPainter(draw: draw, sun: sun),
                        ),
                      ),
                      const SizedBox(height: 22),
                      _Wordmark(progress: word),
                      const SizedBox(height: 10),
                      Opacity(
                        opacity: tag,
                        child: Transform.translate(
                          offset: Offset(0, 8 * (1 - tag)),
                          child: Text(
                            'Guided trips to America\u2019s great peaks',
                            style: TextStyle(
                              fontSize: 13,
                              letterSpacing: 0.3,
                              color: Colors.white.withValues(alpha: 0.7),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final letters = trailBrand.toUpperCase().split('');
    return Row(
      key: const ValueKey('trail-splash-word'),
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < letters.length; i++)
          Builder(
            builder: (context) {
              final start = i / (letters.length + 4);
              final t = ((progress - start) * 2.6).clamp(0.0, 1.0);
              final e = TrailMotion.emphasized.transform(t);
              return Opacity(
                opacity: e,
                child: Transform.translate(
                  offset: Offset(0, 14 * (1 - e)),
                  child: Text(
                    letters[i],
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 5,
                      color: Colors.white,
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

/// Twin-peak mark with a snow line, drawn as a single stroke.
class TrailLogoPainter extends CustomPainter {
  TrailLogoPainter({required this.draw, required this.sun});

  final double draw;
  final double sun;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Sun rises from behind the right peak.
    if (sun > 0) {
      final center = Offset(w * 0.7, h * (0.62 - 0.4 * sun));
      canvas.save();
      canvas.clipRect(Rect.fromLTWH(0, 0, w, h * 0.78));
      canvas.drawCircle(
        center,
        h * 0.15,
        Paint()
          ..shader = TrailPalette.sunsetGradient.createShader(
            Rect.fromCircle(center: center, radius: h * 0.15),
          ),
      );
      canvas.restore();
    }

    final ridge = Path()
      ..moveTo(w * 0.04, h * 0.9)
      ..lineTo(w * 0.36, h * 0.22)
      ..lineTo(w * 0.52, h * 0.52)
      ..lineTo(w * 0.64, h * 0.36)
      ..lineTo(w * 0.96, h * 0.9)
      ..close();
    final snow = Path()
      ..moveTo(w * 0.25, h * 0.46)
      ..lineTo(w * 0.31, h * 0.52)
      ..lineTo(w * 0.36, h * 0.44)
      ..lineTo(w * 0.42, h * 0.53)
      ..lineTo(w * 0.47, h * 0.45);

    if (draw >= 1) {
      canvas.drawPath(
        ridge,
        Paint()..color = Colors.white.withValues(alpha: 0.08),
      );
    }

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.white;
    _drawPartial(canvas, ridge, (draw / 0.8).clamp(0.0, 1.0), stroke);
    _drawPartial(
      canvas,
      snow,
      ((draw - 0.7) / 0.3).clamp(0.0, 1.0),
      stroke..strokeWidth = 3,
    );
  }

  void _drawPartial(Canvas canvas, Path path, double t, Paint paint) {
    if (t <= 0) return;
    final metrics = path.computeMetrics().toList();
    final total = metrics.fold<double>(0, (s, m) => s + m.length);
    var remaining = total * t;
    for (final PathMetric m in metrics) {
      final len = math.min(remaining, m.length);
      canvas.drawPath(m.extractPath(0, len), paint);
      remaining -= len;
      if (remaining <= 0) break;
    }
  }

  @override
  bool shouldRepaint(TrailLogoPainter old) =>
      old.draw != draw || old.sun != sun;
}
