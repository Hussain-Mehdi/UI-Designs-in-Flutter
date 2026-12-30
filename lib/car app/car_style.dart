import 'package:flutter/material.dart';

/// Night showroom palette: graphite surfaces, an ion-blue accent and a warm
/// champagne for prices and premium details.
class CarPalette {
  const CarPalette._();

  static const Color night = Color(0xFF07090D);
  static const Color stage = Color(0xFF0E1118);
  static const Color surface = Color(0xFF151A23);
  static const Color raised = Color(0xFF1C222D);
  static const Color line = Color(0xFF262D3A);
  static const Color text = Color(0xFFF2F4F8);
  static const Color muted = Color(0xFF8C95A5);
  static const Color faint = Color(0xFF555E6E);

  static const Color ion = Color(0xFF3D9BFF);
  static const Color ionSoft = Color(0x333D9BFF);
  static const Color champagne = Color(0xFFE6C493);
  static const Color success = Color(0xFF3DD68C);

  static const LinearGradient ionGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF5CB0FF), Color(0xFF2466F0)],
  );

  static const RadialGradient spotlight = RadialGradient(
    center: Alignment(0, -0.1),
    radius: 0.95,
    colors: [Color(0xFF2A3344), Color(0xFF10141C), night],
    stops: [0, 0.55, 1],
  );
}

class CarMotion {
  const CarMotion._();

  static const Curve emphasized = Cubic(0.2, 0, 0, 1);
  static const Curve pop = Cubic(0.34, 1.56, 0.64, 1);
  static const Duration quick = Duration(milliseconds: 220);
  static const Duration medium = Duration(milliseconds: 420);
  static const Duration slow = Duration(milliseconds: 760);

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration of(BuildContext context, Duration d) =>
      reduced(context) ? Duration.zero : d;

  /// AnimatedSize asserts on a zero duration, so reduced motion gets 1ms.
  static Duration size(BuildContext context, Duration d) =>
      reduced(context) ? const Duration(milliseconds: 1) : d;
}

/// Car photos are up to 1.5k wide; one decode width keeps every view of a car
/// on an image that is already in the cache.
const int carDecodeWidth = 1000;

ImageProvider carPhoto(String asset) =>
    ResizeImage(AssetImage(asset), width: carDecodeWidth);

Widget carImage(
  String asset, {
  BoxFit fit = BoxFit.contain,
  Alignment alignment = Alignment.center,
}) {
  return Image(
    image: carPhoto(asset),
    fit: fit,
    alignment: alignment,
    filterQuality: FilterQuality.medium,
    gaplessPlayback: true,
  );
}

const ImageProvider carAvatar = ResizeImage(
  AssetImage('images/carapp/pot1.jpg'),
  width: 300,
);

String formatMoney(num value) {
  final digits = value.round().toString();
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
    out.write(digits[i]);
  }
  return '\$$out';
}

/// Scales down slightly while pressed.
class CarPressable extends StatefulWidget {
  const CarPressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.96,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  @override
  State<CarPressable> createState() => _CarPressableState();
}

class _CarPressableState extends State<CarPressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : (_) => _set(true),
      onTapUp: widget.onTap == null ? null : (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: CarMotion.of(context, const Duration(milliseconds: 140)),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Fades and slides its child in once, after [delay].
class CarEntrance extends StatefulWidget {
  const CarEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = const Offset(0, 24),
    this.duration = const Duration(milliseconds: 620),
  });

  final Widget child;
  final Duration delay;
  final Offset offset;
  final Duration duration;

  @override
  State<CarEntrance> createState() => _CarEntranceState();
}

class _CarEntranceState extends State<CarEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: CarMotion.emphasized,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (CarMotion.reduced(context)) {
      _c.value = 1;
    } else if (widget.delay == Duration.zero) {
      _c.forward();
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

/// Number that counts from [from] to [value] whenever [value] changes.
class CarCountUp extends StatelessWidget {
  const CarCountUp({
    super.key,
    required this.value,
    required this.format,
    this.style,
    this.from = 0,
    this.duration = const Duration(milliseconds: 1100),
  });

  final double value;
  final double from;
  final String Function(double) format;
  final TextStyle? style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: from, end: value),
      duration: CarMotion.of(context, duration),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Text(format(v), style: style),
    );
  }
}

/// Round glass button used in headers.
class CarCircleButton extends StatelessWidget {
  const CarCircleButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.active = false,
    this.size = 44,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CarPressable(
      onTap: onTap,
      scale: 0.9,
      child: AnimatedContainer(
        duration: CarMotion.of(context, CarMotion.quick),
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active ? CarPalette.ion : const Color(0x1FFFFFFF),
          border: Border.all(
            color: active ? CarPalette.ion : const Color(0x26FFFFFF),
          ),
          boxShadow: active
              ? const [BoxShadow(color: Color(0x803D9BFF), blurRadius: 18)]
              : null,
        ),
        child: Icon(icon, size: size * 0.45, color: CarPalette.text),
      ),
    );
  }
}

class CarSectionHeader extends StatelessWidget {
  const CarSectionHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: CarPalette.text,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Small uppercase label with wide tracking ("SPOTLIGHT", "ELECTRIC").
class CarTag extends StatelessWidget {
  const CarTag(this.label, {super.key, this.color = CarPalette.ion, this.dot});

  final String label;
  final Color color;
  final bool? dot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot ?? false) ...[
            _LiveDot(color: color),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveDot extends StatefulWidget {
  const _LiveDot({required this.color});

  final Color color;

  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!CarMotion.reduced(context) && !_c.isAnimating) _c.repeat();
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
      builder: (context, _) => Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.color,
          boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha: 0.7 * (1 - _c.value)),
              spreadRadius: 6 * _c.value,
            ),
          ],
        ),
      ),
    );
  }
}

/// Showroom presentation of a car photo: the car stands on a glossy floor
/// with a faded mirror reflection, and a band of light sweeps across the
/// paint once per [period]. Reduced motion keeps the car still and unlit.
class CarOnFloor extends StatefulWidget {
  const CarOnFloor({
    super.key,
    required this.image,
    this.reflection = 0.22,
    this.shine = true,
    this.period = const Duration(milliseconds: 5200),
    this.phase = 0.82,
  });

  final String image;
  final double reflection;
  final bool shine;
  final Duration period;

  /// Where in the cycle the shine starts; the sweep plays at 0 to 0.32.
  final double phase;

  @override
  State<CarOnFloor> createState() => _CarOnFloorState();
}

class _CarOnFloorState extends State<CarOnFloor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final run = widget.shine && !CarMotion.reduced(context);
    if (run && !_sweep.isAnimating) {
      // Start partway in so the first sweep lands just after the entrance.
      _sweep.value = widget.phase;
      _sweep.repeat(period: widget.period);
    } else if (!run) {
      _sweep.stop();
      _sweep.value = 0;
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final car = carImage(widget.image, fit: BoxFit.contain);
    return LayoutBuilder(
      builder: (context, box) {
        // The car takes the top 78%; its reflection fills the rest.
        final carHeight = box.maxHeight * 0.78;
        return Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: carHeight - 2,
              height: carHeight,
              child: IgnorePointer(
                child: Opacity(
                  opacity: widget.reflection,
                  child: ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback: (r) => const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.white, Colors.transparent],
                      stops: [0, 0.28],
                    ).createShader(r),
                    child: Transform.flip(
                      flipY: true,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: car,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: carHeight,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: AnimatedBuilder(
                  animation: _sweep,
                  child: car,
                  builder: (context, car) {
                    // The band crosses during the first 32% of each period.
                    final t = (_sweep.value / 0.32).clamp(0.0, 1.0);
                    if (t <= 0 || t >= 1) return car!;
                    final x = -1.6 + 3.2 * Curves.easeInOut.transform(t);
                    return ShaderMask(
                      blendMode: BlendMode.srcATop,
                      shaderCallback: (r) => LinearGradient(
                        begin: Alignment(x - 0.5, -1),
                        end: Alignment(x + 0.5, 1),
                        colors: const [
                          Color(0x00FFFFFF),
                          Color(0x59FFFFFF),
                          Color(0x00FFFFFF),
                        ],
                        stops: const [0.35, 0.5, 0.65],
                      ).createShader(r),
                      child: car,
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// An elliptical pool of light (or shadow) on the floor. A plain
/// [RadialGradient] in a wide box draws a circle; this stretches it to fill.
class CarFloorGlow extends StatelessWidget {
  const CarFloorGlow({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _FloorGlowPainter(color), size: Size.infinite);
}

class _FloorGlowPainter extends CustomPainter {
  const _FloorGlowPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final r = size.width / 2;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(1, size.height / size.width);
    final circle = Rect.fromCircle(center: Offset.zero, radius: r);
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
            .createShader(circle),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FloorGlowPainter old) => old.color != color;
}
