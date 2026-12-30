import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Pastel palette grown from the original blush-pink mockup.
class BeautyPalette {
  const BeautyPalette._();

  static const Color background = Color(0xFFFFFBFA);
  static const Color surface = Colors.white;
  static const Color field = Color(0xFFF7F2F3);
  static const Color ink = Color(0xFF2B1F2A);
  static const Color muted = Color(0xFF9A8C97);
  static const Color line = Color(0xFFF0E6EA);

  /// Brand pinks from the original design.
  static const Color blush = Color(0xFFFCE1F0);
  static const Color mauve = Color(0xFFC497B0);
  static const Color rose = Color(0xFFD4688F);
  static const Color roseDeep = Color(0xFF9E3F67);

  static const Color star = Color(0xFFF2B33D);
  static const Color success = Color(0xFF3FA57E);

  static const LinearGradient roseGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE58AAE), Color(0xFFB94D78)],
  );
}

class BeautyMotion {
  const BeautyMotion._();

  static const Curve emphasized = Cubic(0.2, 0, 0, 1);
  static const Curve pop = Cubic(0.34, 1.56, 0.64, 1);
  static const Duration quick = Duration(milliseconds: 220);
  static const Duration medium = Duration(milliseconds: 420);

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}

/// Product shots are tall; one decode height for every view keeps hero
/// flights on an already-decoded image.
const int beautyDecodeHeight = 900;

Widget beautyImage(String asset, {double? height, double? width}) {
  return Image.asset(
    asset,
    height: height,
    width: width,
    fit: BoxFit.contain,
    cacheHeight: beautyDecodeHeight,
    filterQuality: FilterQuality.medium,
    gaplessPlayback: true,
  );
}

/// The portrait is 5.4k px square; decode it near display size.
const ImageProvider beautyAvatar = ResizeImage(
  AssetImage('./images/beautyproductimages/woman.jpg'),
  width: 720,
);

class BeautyPressable extends StatefulWidget {
  const BeautyPressable({
    super.key,
    required this.child,
    required this.onTap,
    this.scale = 0.96,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  @override
  State<BeautyPressable> createState() => _BeautyPressableState();
}

class _BeautyPressableState extends State<BeautyPressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : (_) => _set(true),
      onTapCancel: () => _set(false),
      onTapUp: (_) => _set(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: BeautyMotion.quick,
        curve: BeautyMotion.emphasized,
        child: widget.child,
      ),
    );
  }
}

/// Fades and lifts its child into place after [delay].
class BeautyEntrance extends StatelessWidget {
  const BeautyEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = 22,
    this.scaleFrom = 1,
  });

  final Widget child;
  final Duration delay;
  final double offset;
  final double scaleFrom;

  @override
  Widget build(BuildContext context) {
    if (BeautyMotion.reduced(context)) return child;
    final total = delay + const Duration(milliseconds: 560);
    final start = delay.inMilliseconds / total.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(start, 1, curve: BeautyMotion.emphasized),
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, (1 - t) * offset),
          child: Transform.scale(
            scale: scaleFrom + (1 - scaleFrom) * t,
            child: child,
          ),
        ),
      ),
      child: child,
    );
  }
}

/// Rounded-square outlined icon button from the original header.
class BeautyIconButton extends StatelessWidget {
  const BeautyIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.semanticLabel,
    this.color = BeautyPalette.ink,
    this.background = BeautyPalette.surface,
    this.badge,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final Color color;
  final Color background;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: BeautyPressable(
        onTap: onTap,
        scale: 0.9,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: BeautyPalette.line),
                  ),
                  child: Icon(icon, size: 20, color: color),
                ),
              ),
              ?badge,
            ],
          ),
        ),
      ),
    );
  }
}

/// Badge that pops each time [count] changes.
class BeautyCountBadge extends StatelessWidget {
  const BeautyCountBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: -4,
      top: -4,
      child: TweenAnimationBuilder<double>(
        key: ValueKey(count),
        tween: Tween(begin: 0.4, end: 1),
        duration: const Duration(milliseconds: 520),
        curve: Curves.elasticOut,
        builder: (context, s, child) => Transform.scale(scale: s, child: child),
        child: Container(
          constraints: const BoxConstraints(minWidth: 20),
          height: 20,
          padding: const EdgeInsets.symmetric(horizontal: 5),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: BeautyPalette.roseGradient,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Text(
            '$count',
            key: const ValueKey('beauty-bag-count'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}

/// Five stars with partial fill for fractional ratings.
class BeautyStars extends StatelessWidget {
  const BeautyStars({super.key, required this.rating, this.size = 13});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 5; i++)
          ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (rect) {
              final fill = (rating - i).clamp(0.0, 1.0);
              return LinearGradient(
                colors: const [BeautyPalette.star, Color(0xFFE8DCE2)],
                stops: [fill, fill],
              ).createShader(rect);
            },
            child: Icon(Icons.star_rounded, size: size, color: Colors.white),
          ),
      ],
    );
  }
}

Route<T> beautyRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 560),
    reverseTransitionDuration: const Duration(milliseconds: 440),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: BeautyMotion.emphasized,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.035),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

void showBeautyToast(
  BuildContext context,
  String message, {
  IconData icon = Icons.check_circle_rounded,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: BeautyPalette.ink,
        margin: const EdgeInsets.fromLTRB(18, 0, 18, 100),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        duration: const Duration(milliseconds: 1600),
        content: Row(
          children: [
            Icon(icon, color: BeautyPalette.blush, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
}

/// Flies a product shot from [from] into [to] along an arc, then pulses a
/// ring there. [onArrive] fires as it lands.
void flyToBag({
  required BuildContext context,
  required String image,
  required Rect from,
  required Rect to,
  required VoidCallback onArrive,
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _BagFlight(
      image: image,
      from: from,
      to: to,
      onArrive: onArrive,
      onDone: () => entry.remove(),
    ),
  );
  overlay.insert(entry);
}

class _BagFlight extends StatefulWidget {
  const _BagFlight({
    required this.image,
    required this.from,
    required this.to,
    required this.onArrive,
    required this.onDone,
  });

  final String image;
  final Rect from;
  final Rect to;
  final VoidCallback onArrive;
  final VoidCallback onDone;

  @override
  State<_BagFlight> createState() => _BagFlightState();
}

class _BagFlightState extends State<_BagFlight>
    with SingleTickerProviderStateMixin {
  static const double _landAt = 0.72;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1150),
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
    final ctrl = Offset(
      a.dx + (b.dx - a.dx) * 0.25,
      math.max(
        MediaQuery.paddingOf(context).top + 8,
        math.min(a.dy, b.dy) - 160,
      ),
    );
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final raw = (_c.value / _landAt).clamp(0.0, 1.0);
          final t = Curves.easeInOutCubic.transform(raw);
          final pos = _bezier(a, ctrl, b, t);
          final startH = widget.from.height;
          final h = startH + (22 - startH) * Curves.easeOutCubic.transform(raw);
          final fade = raw < 0.86 ? 1.0 : 1 - (raw - 0.86) / 0.14;
          final ring = ((_c.value - _landAt) / (1 - _landAt)).clamp(0.0, 1.0);
          return Stack(
            children: [
              for (var k = 1; k <= 6; k++)
                if (raw - k * 0.035 > 0 && raw < 1)
                  _trail(
                    _bezier(
                      a,
                      ctrl,
                      b,
                      Curves.easeInOutCubic.transform(raw - k * 0.035),
                    ),
                    (1 - k / 7) * 0.55 * fade,
                    6.5 - k * 0.7,
                  ),
              if (raw < 1)
                Positioned(
                  left: pos.dx - h / 2,
                  top: pos.dy - h / 2,
                  width: h,
                  height: h,
                  child: Opacity(
                    opacity: fade.clamp(0.0, 1.0),
                    child: Transform.rotate(
                      angle: 0.5 * math.sin(math.pi * raw),
                      child: beautyImage(widget.image),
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

  Widget _trail(Offset p, double alpha, double size) {
    return Positioned(
      left: p.dx - size / 2,
      top: p.dy - size / 2,
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: BeautyPalette.rose.withValues(alpha: alpha.clamp(0.0, 1.0)),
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
        ..color = BeautyPalette.rose.withValues(alpha: 1 - e),
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.t != t;
}

Rect? globalRectOf(GlobalKey key) {
  final box = key.currentContext?.findRenderObject() as RenderBox?;
  if (box == null || !box.hasSize || !box.attached) return null;
  return box.localToGlobal(Offset.zero) & box.size;
}

/// A soft band of light that glides across the product now and then, like
/// a studio light catching glass. It is clipped to the product's own
/// silhouette, so only the packaging lights up — never the background.
///
/// [phase] (0–1) staggers cards so they glint one after another.
/// [bias] (−1…1) holds the highlight at an angle, e.g. while tilting.
class BeautySheen extends StatefulWidget {
  const BeautySheen({
    super.key,
    required this.child,
    this.phase = 0,
    this.bias = 0,
    this.period = const Duration(milliseconds: 5200),
  });

  final Widget child;
  final double phase;
  final double bias;
  final Duration period;

  @override
  State<BeautySheen> createState() => _BeautySheenState();
}

class _BeautySheenState extends State<BeautySheen>
    with SingleTickerProviderStateMixin {
  /// Share of the period spent sweeping; the rest is rest.
  static const double _window = 0.24;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.period,
  );
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = BeautyMotion.reduced(context);
    if (_reduced) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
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
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        var position = 0.0;
        var strength = 0.0;
        if (!_reduced) {
          final t = (_c.value + widget.phase) % 1;
          if (t < _window) {
            final s = Curves.easeInOutSine.transform(t / _window);
            position = -0.25 + 1.5 * s;
            strength = math.sin(math.pi * s);
          }
        }
        final b = widget.bias.clamp(-1.0, 1.0);
        if (b.abs() * 1.4 > strength) {
          position = 0.5 - b * 0.55;
          strength = math.min(1, b.abs() * 1.4);
        }
        if (strength <= 0.01) return child!;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (rect) {
            double at(double v) => v.clamp(0.0, 1.0);
            return LinearGradient(
              begin: const Alignment(-1, -0.7),
              end: const Alignment(1, 0.7),
              colors: [
                Colors.white.withValues(alpha: 0),
                Colors.white.withValues(alpha: 0),
                Colors.white.withValues(alpha: 0.38 * strength),
                Colors.white.withValues(alpha: 0.9 * strength),
                Colors.white.withValues(alpha: 0.38 * strength),
                Colors.white.withValues(alpha: 0),
                Colors.white.withValues(alpha: 0),
              ],
              stops: [
                0,
                at(position - 0.2),
                at(position - 0.06),
                at(position),
                at(position + 0.06),
                at(position + 0.2),
                1,
              ],
            ).createShader(rect);
          },
          child: child,
        );
      },
    );
  }
}
