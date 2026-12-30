import 'package:flutter/material.dart';

/// Charcoal gym palette with a volt-lime accent for effort, and two ring
/// colours (ember, aqua) so the three activity rings read at a glance.
class ForgePalette {
  const ForgePalette._();

  static const Color ink = Color(0xFF0A0B0D);
  static const Color base = Color(0xFF111316);
  static const Color card = Color(0xFF181B1F);
  static const Color raised = Color(0xFF22262B);
  static const Color line = Color(0xFF2B3036);
  static const Color text = Color(0xFFF4F6F2);
  static const Color muted = Color(0xFF969C94);
  static const Color faint = Color(0xFF5C625B);

  /// Effort accent: buttons, live states, the "move" ring.
  static const Color volt = Color(0xFFD4FF3A);
  static const Color ember = Color(0xFFFF6B3D);
  static const Color aqua = Color(0xFF3DD9D6);

  /// Rest phase wash.
  static const Color rest = Color(0xFF2F6BFF);

  static const LinearGradient photoShade = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x00000000), Color(0x660A0B0D), Color(0xF20A0B0D)],
    stops: [0.3, 0.6, 1],
  );
}

class ForgeMotion {
  const ForgeMotion._();

  static const Curve emphasized = Cubic(0.2, 0, 0, 1);
  static const Curve snap = Cubic(0.3, 1.4, 0.6, 1);
  static const Duration quick = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 420);
  static const Duration slow = Duration(milliseconds: 780);

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration of(BuildContext context, Duration d) =>
      reduced(context) ? Duration.zero : d;

  /// AnimatedSize asserts on a zero duration, so reduced motion gets 1ms.
  static Duration size(BuildContext context, Duration d) =>
      reduced(context) ? const Duration(milliseconds: 1) : d;
}

/// The gym photos are 3–6k px; decode them at phone size so scrolling and
/// transitions stay smooth. One width keeps every view on a cached image.
ImageProvider forgePhoto(String asset) =>
    ResizeImage(AssetImage(asset), width: 1000);

String forgeThousands(num value) {
  final digits = value.round().toString();
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
    out.write(digits[i]);
  }
  return out.toString();
}

String forgeClock(int seconds) {
  final m = seconds ~/ 60;
  final s = seconds % 60;
  return '$m:${s.toString().padLeft(2, '0')}';
}

/// Scales down slightly while pressed.
class ForgePressable extends StatefulWidget {
  const ForgePressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.96,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  @override
  State<ForgePressable> createState() => _ForgePressableState();
}

class _ForgePressableState extends State<ForgePressable> {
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
        duration: ForgeMotion.of(context, const Duration(milliseconds: 130)),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Fades and slides its child in once, after [delay].
class ForgeEntrance extends StatefulWidget {
  const ForgeEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = const Offset(0, 28),
    this.duration = const Duration(milliseconds: 640),
  });

  final Widget child;
  final Duration delay;
  final Offset offset;
  final Duration duration;

  @override
  State<ForgeEntrance> createState() => _ForgeEntranceState();
}

class _ForgeEntranceState extends State<ForgeEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: ForgeMotion.emphasized,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (ForgeMotion.reduced(context)) {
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
class ForgeCountUp extends StatelessWidget {
  const ForgeCountUp({
    super.key,
    required this.value,
    required this.format,
    this.style,
    this.from = 0,
    this.duration = const Duration(milliseconds: 1200),
    this.delay = Duration.zero,
  });

  final double value;
  final double from;
  final String Function(double) format;
  final TextStyle? style;
  final Duration duration;

  /// Holds at [from] for this long before counting.
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final total = duration + delay;
    final lead = total.inMicroseconds == 0
        ? 0.0
        : delay.inMicroseconds / total.inMicroseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: ForgeMotion.of(context, total),
      builder: (context, t, _) {
        final p = lead >= 1
            ? 1.0
            : Curves.easeOutCubic.transform(
                ((t - lead) / (1 - lead)).clamp(0.0, 1.0),
              );
        return Text(format(from + (value - from) * p), style: style);
      },
    );
  }
}

/// Round icon button on dark glass.
class ForgeIconButton extends StatelessWidget {
  const ForgeIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 44,
    this.filled = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return ForgePressable(
      onTap: onTap,
      scale: 0.88,
      child: AnimatedContainer(
        duration: ForgeMotion.of(context, ForgeMotion.quick),
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: filled ? ForgePalette.volt : const Color(0x26000000),
          border: Border.all(
            color: filled ? ForgePalette.volt : const Color(0x33FFFFFF),
          ),
        ),
        child: Icon(
          icon,
          size: size * 0.46,
          color: filled ? ForgePalette.ink : ForgePalette.text,
        ),
      ),
    );
  }
}

/// Primary pill button: volt fill, ink label.
class ForgeButton extends StatelessWidget {
  const ForgeButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon = Icons.arrow_forward_rounded,
    this.height = 58,
  });

  final String label;
  final VoidCallback onTap;
  final IconData icon;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ForgePressable(
      onTap: onTap,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: ForgePalette.volt,
          borderRadius: BorderRadius.circular(height / 2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40D4FF3A),
              blurRadius: 24,
              offset: Offset(0, 8),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: ForgePalette.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Icon(icon, color: ForgePalette.ink, size: 22),
          ],
        ),
      ),
    );
  }
}

/// Small uppercase label with wide tracking.
class ForgeTag extends StatelessWidget {
  const ForgeTag(
    this.label, {
    super.key,
    this.color = ForgePalette.volt,
    this.icon,
  });

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ForgeSectionHeader extends StatelessWidget {
  const ForgeSectionHeader({super.key, required this.title, this.trailing});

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
              color: ForgePalette.text,
              fontSize: 19,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}
