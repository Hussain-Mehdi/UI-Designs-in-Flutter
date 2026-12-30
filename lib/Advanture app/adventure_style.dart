import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Alpine palette: deep pine greens with a sunset accent.
class TrailPalette {
  const TrailPalette._();

  static const Color paper = Color(0xFFF6F4EF);
  static const Color surface = Colors.white;
  static const Color field = Color(0xFFEDEAE3);
  static const Color ink = Color(0xFF14211F);
  static const Color muted = Color(0xFF7B8784);
  static const Color line = Color(0xFFE4E0D7);

  static const Color pine = Color(0xFF1E5B52);
  static const Color pineDeep = Color(0xFF0F2E2A);
  static const Color teal = Color(0xFF367C77);
  static const Color mist = Color(0xFFE3EEEB);

  static const Color sunset = Color(0xFFFF7A45);
  static const Color sunsetSoft = Color(0xFFFFE8DD);
  static const Color star = Color(0xFFF5B83D);
  static const Color success = Color(0xFF2F9E74);

  static const LinearGradient sunsetGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF9A5C), Color(0xFFF2603A)],
  );

  static const LinearGradient pineGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2A7266), Color(0xFF0F2E2A)],
  );
}

class TrailMotion {
  const TrailMotion._();

  static const Curve emphasized = Cubic(0.2, 0, 0, 1);
  static const Curve pop = Cubic(0.34, 1.56, 0.64, 1);
  static const Duration quick = Duration(milliseconds: 220);
  static const Duration medium = Duration(milliseconds: 420);
  static const Duration slow = Duration(milliseconds: 720);

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration of(BuildContext context, Duration d) =>
      reduced(context) ? Duration.zero : d;

  /// AnimatedSize asserts on a zero duration, so reduced motion gets 1ms.
  static Duration size(BuildContext context, Duration d) =>
      reduced(context) ? const Duration(milliseconds: 1) : d;
}

/// Landscape photos are up to 8k wide. One decode width everywhere means the
/// detail page reuses the image the card already decoded.
const int trailDecodeWidth = 1400;

ImageProvider trailPhoto(String asset) =>
    ResizeImage(AssetImage(asset), width: trailDecodeWidth);

Widget trailImage(
  String asset, {
  Alignment alignment = Alignment.center,
  BoxFit fit = BoxFit.cover,
}) {
  return Image(
    image: trailPhoto(asset),
    fit: fit,
    alignment: alignment,
    filterQuality: FilterQuality.medium,
    gaplessPlayback: true,
  );
}

const ImageProvider trailAvatar = ResizeImage(
  AssetImage('images/adventure/pot1.jpg'),
  width: 360,
);

class TrailPressable extends StatefulWidget {
  const TrailPressable({
    super.key,
    required this.child,
    required this.onTap,
    this.scale = 0.96,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  @override
  State<TrailPressable> createState() => _TrailPressableState();
}

class _TrailPressableState extends State<TrailPressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: widget.onTap == null ? null : (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: TrailMotion.of(context, const Duration(milliseconds: 140)),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Fade + rise on first build, with an optional delay for cascades.
class TrailEntrance extends StatefulWidget {
  const TrailEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = const Offset(0, 24),
    this.duration = const Duration(milliseconds: 560),
  });

  final Widget child;
  final Duration delay;
  final Offset offset;
  final Duration duration;

  @override
  State<TrailEntrance> createState() => _TrailEntranceState();
}

class _TrailEntranceState extends State<TrailEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: TrailMotion.emphasized,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (TrailMotion.reduced(context) || widget.delay == Duration.zero) {
      if (TrailMotion.reduced(context)) {
        _c.value = 1;
      } else {
        _c.forward();
      }
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _t.value.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: widget.offset * (1 - _t.value),
          child: child,
        ),
      ),
    );
  }
}

class TrailCircleButton extends StatelessWidget {
  const TrailCircleButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.glass = false,
    this.size = 44,
    this.color,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final bool glass;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return TrailPressable(
      onTap: onTap,
      scale: 0.9,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: glass
              ? Colors.black.withValues(alpha: 0.28)
              : TrailPalette.surface,
          border: glass
              ? Border.all(color: Colors.white.withValues(alpha: 0.25))
              : Border.all(color: TrailPalette.line),
        ),
        child: Icon(
          icon,
          size: size * 0.46,
          color: color ?? (glass ? Colors.white : TrailPalette.ink),
        ),
      ),
    );
  }
}

/// Number that rolls from its previous value; used for prices and stats.
class TrailCountUp extends StatelessWidget {
  const TrailCountUp({
    super.key,
    required this.value,
    required this.format,
    required this.style,
    this.duration = const Duration(milliseconds: 900),
    this.from = 0,
  });

  final double value;
  final double from;
  final String Function(double v) format;
  final TextStyle style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: from, end: value),
      duration: TrailMotion.of(context, duration),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Text(format(v), style: style),
    );
  }
}

void showTrailToast(BuildContext context, String message, {IconData? icon}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: TrailPalette.ink,
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 96),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        duration: const Duration(milliseconds: 1600),
        content: Row(
          children: [
            Icon(
              icon ?? Icons.check_circle_rounded,
              color: TrailPalette.sunset,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
}

/// Heart that pops and throws a ring of sparks when it turns on.
class TrailHeart extends StatefulWidget {
  const TrailHeart({
    super.key,
    required this.active,
    required this.onTap,
    this.size = 40,
    this.glass = true,
  });

  final bool active;
  final VoidCallback onTap;
  final double size;
  final bool glass;

  @override
  State<TrailHeart> createState() => _TrailHeartState();
}

class _TrailHeartState extends State<TrailHeart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );

  @override
  void didUpdateWidget(TrailHeart old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active && !TrailMotion.reduced(context)) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return TrailPressable(
      onTap: widget.onTap,
      scale: 0.86,
      child: SizedBox(
        width: s,
        height: s,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value;
            final pop = t == 0
                ? 1.0
                : 1 + 0.32 * math.sin(math.pi * Curves.easeOut.transform(t));
            return CustomPaint(
              painter: _SparkPainter(t),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.glass
                      ? Colors.black.withValues(alpha: 0.26)
                      : TrailPalette.surface,
                  border: Border.all(
                    color: widget.glass
                        ? Colors.white.withValues(alpha: 0.25)
                        : TrailPalette.line,
                  ),
                ),
                child: Transform.scale(
                  scale: pop,
                  child: Icon(
                    widget.active
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: s * 0.5,
                    color: widget.active
                        ? TrailPalette.sunset
                        : (widget.glass ? Colors.white : TrailPalette.ink),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final c = size.center(Offset.zero);
    final r = size.width * (0.45 + 0.55 * Curves.easeOut.transform(t));
    final fade = 1 - t;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * fade
      ..color = TrailPalette.sunset.withValues(alpha: 0.6 * fade);
    canvas.drawCircle(c, r * 0.9, ring);
    final dot = Paint()..color = TrailPalette.sunset.withValues(alpha: fade);
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 + math.pi / 8;
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a)) * r,
        2.4 * fade + 0.4,
        dot,
      );
    }
  }

  @override
  bool shouldRepaint(_SparkPainter old) => old.t != t;
}
