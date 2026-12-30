import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Colour tokens for the Weather app: a deep indigo night with the brand's
/// signature sunshine yellow as the single accent.
class WeatherPalette {
  const WeatherPalette._();

  static const Color base = Color(0xFF0B1026);
  static const Color baseRaised = Color(0xFF131542); // original brand indigo
  static const Color sun = Color(0xFFFFD059); // original brand yellow
  static const Color sunDeep = Color(0xFFF59E0B);
  static const Color rain = Color(0xFF7DD3FC);
  static const Color cool = Color(0xFF60A5FA);

  static const Color textPrimary = Colors.white;
  static Color get textSecondary => Colors.white.withValues(alpha: 0.72);
  static Color get textMuted => Colors.white.withValues(alpha: 0.5);

  /// Frosted-glass surface used by every card on the forecast screen.
  static BoxDecoration glass({double radius = 22, double alpha = 0.08}) =>
      BoxDecoration(
        color: Colors.white.withValues(alpha: alpha),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      );

  static const LinearGradient sunGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFE08A), sun, sunDeep],
  );
}

/// Motion curves and durations shared across the Weather screens.
class WeatherMotion {
  const WeatherMotion._();

  static const Curve decelerate = Cubic(0.16, 1.0, 0.3, 1.0);
  static const Curve emphasized = Cubic(0.2, 0.9, 0.25, 1.0);
  static const Curve accelerate = Cubic(0.4, 0.0, 1.0, 1.0);
  static const Curve pop = Cubic(0.34, 1.56, 0.64, 1.0);

  static const Duration quick = Duration(milliseconds: 180);
  static const Duration standard = Duration(milliseconds: 320);
  static const Duration sky = Duration(milliseconds: 900);

  /// One full loop of the ambient effects (rain, stars, float). Every looping
  /// effect completes a whole number of cycles per loop, so it never jumps.
  static const Duration ambientLoop = Duration(seconds: 6);

  /// True when the platform (or a test) asks for reduced motion.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}

/// Image.asset decoded at roughly display size. The source PNGs are ~3000px,
/// so this keeps memory low and hero flights smooth.
Widget weatherImage(String asset, {required double size}) {
  return Image.asset(
    asset,
    width: size,
    height: size,
    fit: BoxFit.contain,
    cacheWidth: (size * 3).round(),
    filterQuality: FilterQuality.medium,
  );
}

/// Tactile press-to-shrink wrapper.
class WeatherPressable extends StatefulWidget {
  const WeatherPressable({
    super.key,
    required this.child,
    required this.onTap,
    this.scaleDown = 0.95,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scaleDown;
  final String? semanticLabel;

  @override
  State<WeatherPressable> createState() => _WeatherPressableState();
}

class _WeatherPressableState extends State<WeatherPressable> {
  bool _pressed = false;

  void _set(bool value) {
    if (_pressed != value && mounted) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapCancel: () => _set(false),
        onTapUp: (_) => _set(false),
        onTap: widget.onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                widget.onTap!();
              },
        child: AnimatedScale(
          scale: _pressed ? widget.scaleDown : 1,
          duration: Duration(milliseconds: _pressed ? 90 : 220),
          curve: _pressed ? Curves.easeOut : WeatherMotion.pop,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Fades and lifts its child in once, after [delay].
class WeatherEntrance extends StatelessWidget {
  const WeatherEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 600),
    this.offsetY = 18,
    this.scaleFrom = 1,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;
  final double scaleFrom;

  @override
  Widget build(BuildContext context) {
    final total = delay + duration;
    final start = delay.inMicroseconds / total.inMicroseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      child: child,
      builder: (context, raw, child) {
        final local = start >= 1
            ? raw
            : ((raw - start) / (1 - start)).clamp(0.0, 1.0);
        final t = WeatherMotion.decelerate.transform(local);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, offsetY * (1 - t)),
            child: Transform.scale(
              scale: scaleFrom + (1 - scaleFrom) * t,
              child: child,
            ),
          ),
        );
      },
    );
  }
}
