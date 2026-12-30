import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'car_dashboard.dart';
import 'car_model.dart';
import 'car_style.dart';

/// Opening title: a light bar ignites across the dark, the flagship drives in
/// and brakes on it as the light catches its paint, then the wordmark tracks
/// in and "Enter showroom" rises.
class CarIntro extends StatefulWidget {
  const CarIntro({super.key});

  @override
  State<CarIntro> createState() => _CarIntroState();
}

class _CarIntroState extends State<CarIntro>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  bool _ready = false;

  static final Vehicle _hero = spotlightFor(CarCategory.all);

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((_) => _check());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.isAnimating || _c.isCompleted) return;
    if (CarMotion.reduced(context)) {
      _c.value = 1;
      _check();
    } else {
      _c.forward();
    }
  }

  void _check() {
    if (!_ready && _c.isCompleted) {
      setState(() => _ready = true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _enter() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 800),
        pageBuilder: (_, _, _) => const CarDashboard(),
        transitionsBuilder: (context, a, _, child) {
          final t = CurvedAnimation(parent: a, curve: CarMotion.emphasized);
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

  /// Drives [child] in from the right edge: fast, then braking to a stop with
  /// a slight nose dip that springs back level.
  Widget _arrive(double t, Widget child, double width) {
    if (t >= 1) return child;
    final travel = 1 - Curves.easeOutQuart.transform(t);
    final dive = t < 0.6 ? 0.0 : math.sin(math.pi * (t - 0.6) / 0.4) * -0.03;
    return Opacity(
      opacity: t == 0 ? 0 : 1,
      child: Transform.translate(
        offset: Offset(travel * width, 0),
        child: Transform.rotate(
          angle: dive,
          alignment: const Alignment(0.6, 0.6),
          child: child,
        ),
      ),
    );
  }

  /// Brightness matrix: 0 = near-black silhouette, 1 = untouched photo.
  static List<double> _dim(double lit) {
    final k = 0.08 + 0.92 * lit;
    return [k, 0, 0, 0, 0, 0, k, 0, 0, 0, 0, 0, k, 0, 0, 0, 0, 0, 1, 0];
  }

  double _seg(double begin, double end, [Curve curve = Curves.easeOut]) =>
      curve.transform(((_c.value - begin) / (end - begin)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    final barY = size.height * 0.5;
    final carBox = size.width * 0.88 * 0.47;
    return Scaffold(
      backgroundColor: CarPalette.night,
      body: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final bar = _seg(0, 0.3, CarMotion.emphasized);
          final glow = _seg(0.15, 0.55);
          final word = _seg(0.35, 0.85, CarMotion.emphasized);
          final tag = _seg(0.62, 1);
          final drive = _seg(0.06, 0.62, Curves.linear);
          final lit = _seg(0.2, 0.7);
          return Stack(
            children: [
              // Ambient glow that blooms from the light bar.
              Positioned.fill(
                child: Opacity(
                  opacity: glow,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(gradient: CarPalette.spotlight),
                  ),
                ),
              ),
              // The car stands on the light bar; its reflection falls below.
              Positioned(
                left: size.width * 0.06,
                right: size.width * 0.06,
                top: barY - carBox * 0.78,
                height: carBox,
                child: _arrive(
                  drive,
                  ColorFiltered(
                    // Starts as a silhouette, lit as the bar comes up.
                    colorFilter: ColorFilter.matrix(_dim(lit)),
                    child: CarOnFloor(
                      image: _hero.image,
                      reflection: 0.28 * lit,
                      phase: 0.55,
                    ),
                  ),
                  size.width,
                ),
              ),
              // Light bar: ignites from the centre outwards.
              Positioned(
                top: barY,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    width: size.width * 0.86 * bar,
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Colors.transparent,
                          CarPalette.ion,
                          Colors.white,
                          CarPalette.ion,
                          Colors.transparent,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: CarPalette.ion.withValues(alpha: 0.8 * bar),
                          blurRadius: 24,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: barY + carBox * 0.3 + 18,
                left: 24,
                right: 24,
                child: Column(
                  children: [
                    Opacity(
                      opacity: word,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          carBrand,
                          key: const ValueKey('car-intro-wordmark'),
                          style: TextStyle(
                            color: CarPalette.text,
                            fontSize: 40,
                            fontWeight: FontWeight.w800,
                            // Letters start spread wide and track together.
                            letterSpacing: 30 - 18 * word,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Opacity(
                      opacity: tag,
                      child: Transform.translate(
                        offset: Offset(0, 10 * (1 - tag)),
                        child: const Text(
                          'Engineered in motion.',
                          style: TextStyle(
                            color: CarPalette.muted,
                            fontSize: 15,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 24,
                right: 24,
                bottom: bottom + 28,
                child: AnimatedSlide(
                  offset: _ready ? Offset.zero : const Offset(0, 0.6),
                  duration: CarMotion.of(context, CarMotion.slow),
                  curve: CarMotion.emphasized,
                  child: AnimatedOpacity(
                    opacity: _ready ? 1 : 0,
                    duration: CarMotion.of(context, CarMotion.medium),
                    child: IgnorePointer(
                      ignoring: !_ready,
                      child: CarPressable(
                        key: const ValueKey('car-enter'),
                        onTap: _enter,
                        child: Container(
                          height: 58,
                          decoration: BoxDecoration(
                            color: CarPalette.text,
                            borderRadius: BorderRadius.circular(29),
                          ),
                          alignment: Alignment.center,
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Enter showroom',
                                style: TextStyle(
                                  color: CarPalette.night,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(
                                Icons.arrow_forward_rounded,
                                color: CarPalette.night,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
