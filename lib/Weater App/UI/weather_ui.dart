import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'weather_data.dart';
import 'weather_effects.dart';
import 'weather_home.dart';
import 'weather_style.dart';

/// Weather intro: a starlit sky, the 3D artwork floating inside slowly
/// orbiting rings, and a headline that reveals line by line. Get Started
/// flies the artwork into the forecast screen.
class WeatherUI extends StatefulWidget {
  const WeatherUI({super.key});

  @override
  State<WeatherUI> createState() => _WeatherUIState();
}

class _WeatherUIState extends State<WeatherUI>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambient = AnimationController(
    vsync: this,
    duration: WeatherMotion.ambientLoop,
  );

  static const _introSkyEffects = SkyEffects(stars: 1);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (WeatherMotion.reduced(context)) {
      _ambient.stop();
    } else if (!_ambient.isAnimating) {
      _ambient.repeat();
    }
    // Decode the forecast artwork up front so the hero flight never stutters.
    for (final condition in WeatherCondition.values) {
      precacheImage(
        ResizeImage(AssetImage(condition.asset), width: 426),
        context,
      );
    }
  }

  @override
  void dispose() {
    _ambient.dispose();
    super.dispose();
  }

  void _start() {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 760),
        reverseTransitionDuration: const Duration(milliseconds: 480),
        pageBuilder: (context, animation, secondaryAnimation) =>
            const WeatherHomeScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: WeatherMotion.emphasized,
            reverseCurve: WeatherMotion.accelerate,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween(begin: 1.06, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final art = math.min(size.width * 0.6, 250.0);

    return Scaffold(
      backgroundColor: WeatherPalette.base,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1E2470),
              WeatherPalette.baseRaised,
              WeatherPalette.base,
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: WeatherEffectsPainter(
                    clock: _ambient,
                    effects: _introSkyEffects,
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  children: [
                    const Spacer(flex: 3),
                    _buildArtwork(art),
                    const Spacer(flex: 2),
                    _buildHeadline(),
                    const SizedBox(height: 16),
                    WeatherEntrance(
                      delay: const Duration(milliseconds: 1050),
                      child: Text(
                        'Sunshine is delicious, rain is refreshing, wind braces '
                        'us up, snow is exhilarating. There is no such thing as '
                        'bad weather — only different kinds of good weather.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.55,
                          fontWeight: FontWeight.w500,
                          color: WeatherPalette.textMuted,
                        ),
                      ),
                    ),
                    const Spacer(flex: 2),
                    WeatherEntrance(
                      delay: const Duration(milliseconds: 1250),
                      offsetY: 24,
                      child: _buildCta(),
                    ),
                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArtwork(double art) {
    return SizedBox(
      width: art * 1.4,
      height: art * 1.25,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Orbit rings fade in, then rotate slowly in opposite directions.
          WeatherEntrance(
            delay: const Duration(milliseconds: 200),
            duration: const Duration(milliseconds: 1200),
            offsetY: 0,
            scaleFrom: 0.7,
            child: AnimatedBuilder(
              animation: _ambient,
              builder: (context, _) => CustomPaint(
                size: Size.square(art * 1.32),
                painter: _OrbitRingsPainter(turn: _ambient.value),
              ),
            ),
          ),
          SunGlow(strength: 1, clock: _ambient, size: art * 1.3),
          WeatherEntrance(
            duration: const Duration(milliseconds: 900),
            offsetY: 30,
            scaleFrom: 0.6,
            child: AnimatedBuilder(
              animation: _ambient,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, math.sin(_ambient.value * math.pi * 4) * 8),
                child: child,
              ),
              child: Hero(
                tag: weatherHeroTag,
                child: weatherImage(
                  WeatherCondition.partlyCloudy.asset,
                  size: art,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeadline() {
    const lineStyle = TextStyle(
      fontSize: 36,
      height: 1.15,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.8,
      color: WeatherPalette.textPrimary,
    );
    return Column(
      children: [
        WeatherEntrance(
          delay: const Duration(milliseconds: 650),
          offsetY: 22,
          child: const Text.rich(
            TextSpan(
              text: 'Weather ',
              children: [
                TextSpan(
                  text: 'News',
                  style: TextStyle(color: WeatherPalette.sun),
                ),
              ],
            ),
            style: lineStyle,
          ),
        ),
        WeatherEntrance(
          delay: const Duration(milliseconds: 820),
          offsetY: 22,
          child: Text(
            '& Feeds',
            style: lineStyle.copyWith(color: WeatherPalette.sun),
          ),
        ),
      ],
    );
  }

  Widget _buildCta() {
    return WeatherPressable(
      key: const ValueKey('weather-get-started'),
      semanticLabel: 'Get Started',
      onTap: _start,
      child: Container(
        height: 58,
        constraints: const BoxConstraints(maxWidth: 320),
        decoration: BoxDecoration(
          gradient: WeatherPalette.sunGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: WeatherPalette.sun.withValues(alpha: 0.38),
              blurRadius: 26,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              // Light sweep at the start of every ambient loop invites a tap.
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _ambient,
                  builder: (context, _) {
                    final t = _ambient.value / 0.28;
                    if (t >= 1) return const SizedBox.shrink();
                    return FractionalTranslation(
                      translation: Offset(-1 + 2.2 * t, 0),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withValues(alpha: 0),
                              Colors.white.withValues(alpha: 0.45),
                              Colors.white.withValues(alpha: 0),
                            ],
                            stops: const [0.3, 0.5, 0.7],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Get Started',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: WeatherPalette.base,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 19,
                      color: WeatherPalette.base,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrbitRingsPainter extends CustomPainter {
  _OrbitRingsPainter({required this.turn});

  final double turn;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outer = size.width / 2;

    void dashedRing(double radius, double rotation, int dashes, double alpha) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: alpha);
      final rect = Rect.fromCircle(center: center, radius: radius);
      final step = 2 * math.pi / dashes;
      for (var i = 0; i < dashes; i++) {
        canvas.drawArc(rect, rotation + i * step, step * 0.45, false, paint);
      }
    }

    dashedRing(outer, turn * 2 * math.pi, 48, 0.14);
    dashedRing(outer * 0.8, -turn * 2 * math.pi, 28, 0.1);

    // A small "satellite" sun dot riding the outer ring.
    final angle = turn * 2 * math.pi - math.pi / 3;
    canvas.drawCircle(
      center + Offset(math.cos(angle), math.sin(angle)) * outer,
      4,
      Paint()..color = WeatherPalette.sun,
    );
    canvas.drawCircle(
      center + Offset(math.cos(angle), math.sin(angle)) * outer,
      9,
      Paint()..color = WeatherPalette.sun.withValues(alpha: 0.18),
    );
  }

  @override
  bool shouldRepaint(covariant _OrbitRingsPainter oldDelegate) =>
      oldDelegate.turn != turn;
}
