import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'shoes_search.dart';

/// The original shoe collection look: white pages, navy type, and the two
/// dark action panels (heart and cart) that sit behind each row.
class ShoePalette {
  const ShoePalette._();

  static const Color page = Color(0xFFFFFFFF);
  static const Color navy = Color(0xFF0A3E7B);
  static const Color navySoft = Color(0x970A3F7B);
  static const Color heartPanel = Color(0xFF47435C);
  static const Color cartPanel = Color(0xFF201D2E);
  static const Color grey = Color(0xFF7E7E7E);
  static const Color line = Color(0xFFEDEFF3);
  static const Color tint = Color(0xFFF4F6FA);
  static const Color like = Color(0xFFFF4D67);
  static const Color success = Color(0xFF22B573);
}

class ShoeMotion {
  const ShoeMotion._();

  static const Curve emphasized = Cubic(0.2, 0, 0, 1);
  static const Curve spring = Cubic(0.34, 1.4, 0.64, 1);
  static const Duration quick = Duration(milliseconds: 200);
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

/// `125.00` as on the original rows; [dollar] adds the sign.
String amount(double v, {bool dollar = false}) {
  final whole = v.truncate();
  final digits = whole.toString();
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
    out.write(digits[i]);
  }
  final c = ((v - whole) * 100).round().clamp(0, 99);
  out.write('.${c.toString().padLeft(2, '0')}');
  return dollar ? '\$$out' : out.toString();
}

/// Rotates hue by [degrees] while keeping luminance, for colorways.
List<double> hueMatrix(double degrees) {
  final r = degrees * math.pi / 180;
  final c = math.cos(r), s = math.sin(r);
  const lr = 0.213, lg = 0.715, lb = 0.072;
  return [
    lr + c * (1 - lr) + s * -lr, lg + c * -lg + s * -lg, //
    lb + c * -lb + s * (1 - lb), 0, 0,
    lr + c * -lr + s * 0.143, lg + c * (1 - lg) + s * 0.140, //
    lb + c * -lb + s * -0.283, 0, 0,
    lr + c * -lr + s * -(1 - lr), lg + c * -lg + s * lg, //
    lb + c * (1 - lb) + s * lb, 0, 0,
    0, 0, 0, 1, 0,
  ];
}

/// Multiplies the shoe by [tint], so whites take the color and blacks stay.
List<double> tintMatrix(Color tint) => [
  tint.r, 0, 0, 0, 0, //
  0, tint.g, 0, 0, 0,
  0, 0, tint.b, 0, 0,
  0, 0, 0, 1, 0,
];

/// Scales down slightly while pressed.
class ShoePressable extends StatefulWidget {
  const ShoePressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = 0.95,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;

  @override
  State<ShoePressable> createState() => _ShoePressableState();
}

class _ShoePressableState extends State<ShoePressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => _set(true) : null,
      onTapUp: enabled ? (_) => _set(false) : null,
      onTapCancel: () => _set(false),
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: ShoeMotion.of(context, const Duration(milliseconds: 130)),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Fades and slides its child in once, after [delay].
class ShoeEntrance extends StatefulWidget {
  const ShoeEntrance({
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
  State<ShoeEntrance> createState() => _ShoeEntranceState();
}

class _ShoeEntranceState extends State<ShoeEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: ShoeMotion.emphasized,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (ShoeMotion.reduced(context)) {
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

/// The original header: menu on the left, search on the right, with room
/// for a cart button between. Search opens in a circle grown from its icon.
class ShoeHeader extends StatelessWidget {
  const ShoeHeader({
    super.key,
    this.leading,
    this.onMenu,
    this.trailing = const [],
  });

  final Widget? leading;
  final VoidCallback? onMenu;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Row(
        children: [
          leading ??
              IconButton(
                key: const ValueKey('shoe-menu'),
                onPressed: onMenu,
                icon: const Icon(Icons.sort_rounded, color: ShoePalette.navy),
              ),
          const Spacer(),
          ...trailing,
          Builder(
            builder: (iconContext) => IconButton(
              key: const ValueKey('shoe-search'),
              onPressed: () {
                final box = iconContext.findRenderObject() as RenderBox;
                openShoeSearch(
                  context,
                  from: box.localToGlobal(box.size.center(Offset.zero)),
                );
              },
              icon: const Icon(Icons.search_rounded, color: ShoePalette.navy),
            ),
          ),
        ],
      ),
    );
  }
}

/// A soft elliptical floor shadow that shrinks as the shoe lifts.
class ShoeShadow extends StatelessWidget {
  const ShoeShadow({super.key, required this.width, this.lift = 0});

  final double width;
  final double lift;

  @override
  Widget build(BuildContext context) {
    final s = 1 - 0.4 * lift.clamp(0.0, 1.0);
    return Opacity(
      opacity: (0.32 - 0.16 * lift).clamp(0.0, 1.0),
      child: Container(
        width: width * s,
        height: width * 0.07 * s,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.all(
            Radius.elliptical(width * s / 2, width * 0.035 * s),
          ),
          boxShadow: [
            BoxShadow(
              color: ShoePalette.cartPanel.withValues(alpha: 0.8),
              blurRadius: width * 0.06,
              spreadRadius: -width * 0.015,
            ),
          ],
        ),
      ),
    );
  }
}
