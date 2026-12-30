import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'weather_data.dart';
import 'weather_style.dart';

/// Strength of each live effect. Lerped so effects cross-fade smoothly when
/// the condition changes (rain eases off while wind picks up, and so on).
@immutable
class SkyEffects {
  const SkyEffects({
    this.rain = 0,
    this.wind = 0,
    this.lightning = 0,
    this.stars = 0,
  });

  factory SkyEffects.of(WeatherCondition condition, {bool night = false}) =>
      SkyEffects(
        rain: condition.rain,
        wind: condition.wind,
        lightning: condition.lightning,
        stars: night && condition.rain < 0.6 ? 1 : (night ? 0.35 : 0),
      );

  final double rain;
  final double wind;
  final double lightning;
  final double stars;

  static SkyEffects lerp(SkyEffects a, SkyEffects b, double t) => SkyEffects(
    rain: a.rain + (b.rain - a.rain) * t,
    wind: a.wind + (b.wind - a.wind) * t,
    lightning: a.lightning + (b.lightning - a.lightning) * t,
    stars: a.stars + (b.stars - a.stars) * t,
  );
}

class _SkyEffectsTween extends Tween<SkyEffects> {
  _SkyEffectsTween({super.begin, super.end});

  @override
  SkyEffects lerp(double t) => SkyEffects.lerp(begin!, end!, t);
}

/// Full-screen animated sky: gradient morph + live weather effects.
class WeatherSky extends StatelessWidget {
  const WeatherSky({
    super.key,
    required this.condition,
    required this.night,
    required this.ambient,
  });

  final WeatherCondition condition;
  final bool night;

  /// Looping 0→1 clock that drives every ambient effect.
  final Animation<double> ambient;

  @override
  Widget build(BuildContext context) {
    final (top, middle) = condition.sky;
    // Night darkens the sky a touch without losing the condition's hue.
    final dim = night ? 0.28 : 0.0;
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedContainer(
          duration: WeatherMotion.sky,
          curve: Curves.easeInOutCubic,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.lerp(top, WeatherPalette.base, dim)!,
                Color.lerp(middle, WeatherPalette.base, dim)!,
                WeatherPalette.base,
              ],
              stops: const [0.0, 0.48, 0.92],
            ),
          ),
        ),
        TweenAnimationBuilder<SkyEffects>(
          tween: _SkyEffectsTween(
            begin: SkyEffects.of(condition, night: night),
            end: SkyEffects.of(condition, night: night),
          ),
          duration: WeatherMotion.sky,
          curve: Curves.easeInOut,
          builder: (context, effects, _) => RepaintBoundary(
            child: CustomPaint(
              painter: WeatherEffectsPainter(clock: ambient, effects: effects),
            ),
          ),
        ),
      ],
    );
  }
}

/// Paints stars, wind streaks, rain and lightning flashes.
///
/// Every effect completes an integer number of cycles per ambient loop, so
/// the loop is seamless when the clock wraps from 1 back to 0.
class WeatherEffectsPainter extends CustomPainter {
  WeatherEffectsPainter({required this.clock, required this.effects})
    : super(repaint: clock);

  final Animation<double> clock;
  final SkyEffects effects;

  static const int _seed = 42;

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value;
    if (effects.stars > 0.01) _paintStars(canvas, size, t);
    if (effects.wind > 0.01) _paintWind(canvas, size, t);
    if (effects.rain > 0.01) _paintRain(canvas, size, t);
    if (effects.lightning > 0.01) _paintLightning(canvas, size, t);
  }

  double _frac(double v) => v - v.floorToDouble();

  void _paintStars(Canvas canvas, Size size, double t) {
    final rng = math.Random(_seed);
    final paint = Paint();
    for (var i = 0; i < 46; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height * 0.5;
      final r = 0.6 + rng.nextDouble() * 1.3;
      final phase = rng.nextDouble();
      final speed = 1 + rng.nextInt(3); // whole cycles per loop
      final twinkle = 0.5 + 0.5 * math.sin(2 * math.pi * (t * speed + phase));
      paint.color = Colors.white.withValues(
        alpha: (0.15 + 0.75 * twinkle) * effects.stars,
      );
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  void _paintWind(Canvas canvas, Size size, double t) {
    final rng = math.Random(_seed + 1);
    for (var i = 0; i < 9; i++) {
      final y = size.height * (0.08 + rng.nextDouble() * 0.55);
      final length = 90 + rng.nextDouble() * 140;
      final laps = 1 + rng.nextInt(2);
      final phase = rng.nextDouble();
      final progress = _frac(t * laps + phase);
      final x = -length + progress * (size.width + length * 2);
      final amp = 4 + rng.nextDouble() * 6;

      final path = Path()..moveTo(x, y);
      for (var s = 1; s <= 12; s++) {
        final px = x + length * s / 12;
        final py = y + math.sin((s / 12) * math.pi * 2 + phase * 6) * amp;
        path.lineTo(px, py);
      }
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.6
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0),
            Colors.white.withValues(alpha: 0.38 * effects.wind),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromLTWH(x, y - amp, length, amp * 2));
      canvas.drawPath(path, paint);
    }
  }

  void _paintRain(Canvas canvas, Size size, double t) {
    final rng = math.Random(_seed + 2);
    final count = (130 * effects.rain).round();
    final slant = 10 + 22 * effects.wind;
    for (var i = 0; i < count; i++) {
      final x0 = rng.nextDouble() * (size.width + slant * 4) - slant * 2;
      final phase = rng.nextDouble();
      final laps = 3 + rng.nextInt(4); // whole falls per loop
      final length = 10 + rng.nextDouble() * 14;
      final depth = 0.35 + rng.nextDouble() * 0.65; // parallax: near = bright
      final p = _frac(t * laps + phase);
      final y = -length + p * (size.height * 0.85 + length);
      final x = x0 + slant * p * 3;
      final paint = Paint()
        ..strokeWidth = 1.1 * depth + 0.3
        ..strokeCap = StrokeCap.round
        ..color = WeatherPalette.rain.withValues(
          alpha: (0.18 + 0.32 * depth) * effects.rain.clamp(0.0, 1.0),
        );
      canvas.drawLine(
        Offset(x, y),
        Offset(x - slant * 0.25, y + length),
        paint,
      );
    }
  }

  void _paintLightning(Canvas canvas, Size size, double t) {
    // Two quick double-flashes per loop, like real sheet lightning.
    double pulse(double center, double width) {
      final d = (t - center).abs();
      return d > width ? 0 : 1 - d / width;
    }

    final flash = math.max(
      math.max(pulse(0.18, 0.012), pulse(0.215, 0.01) * 0.7),
      math.max(pulse(0.66, 0.014), pulse(0.69, 0.008) * 0.6),
    );
    if (flash <= 0) return;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.4, -0.75),
          radius: 1.1,
          colors: [
            const Color(0xFFE0E7FF)
                .withValues(alpha: 0.42 * flash * effects.lightning),
            const Color(0xFFE0E7FF).withValues(alpha: 0),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant WeatherEffectsPainter oldDelegate) =>
      oldDelegate.effects != effects || oldDelegate.clock != clock;
}

/// Pulsing warm halo placed behind the sun artwork.
class SunGlow extends StatelessWidget {
  const SunGlow({
    super.key,
    required this.strength,
    required this.clock,
    required this.size,
  });

  final double strength;
  final Animation<double> clock;
  final double size;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: strength),
      duration: WeatherMotion.sky,
      builder: (context, level, _) => AnimatedBuilder(
        animation: clock,
        builder: (context, _) {
          final breathe = 0.5 + 0.5 * math.sin(clock.value * 2 * math.pi * 2);
          return Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  WeatherPalette.sun.withValues(
                    alpha: (0.30 + 0.14 * breathe) * level,
                  ),
                  WeatherPalette.sunDeep.withValues(alpha: 0.10 * level),
                  WeatherPalette.sun.withValues(alpha: 0),
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          );
        },
      ),
    );
  }
}
