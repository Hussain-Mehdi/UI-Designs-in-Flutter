import 'package:flutter/material.dart';

/// Midnight indigo palette: a violet accent for brand and actions, mint for
/// money in, coral for money out and amber for goals.
class MoneyPalette {
  const MoneyPalette._();

  static const Color night = Color(0xFF07061A);
  static const Color base = Color(0xFF0D0B26);
  static const Color card = Color(0xFF15123A);
  static const Color raised = Color(0xFF1E1A4D);
  static const Color line = Color(0xFF2A2560);
  static const Color text = Color(0xFFF3F2FF);
  static const Color muted = Color(0xFF9C98C9);
  static const Color faint = Color(0xFF5F5A94);

  static const Color violet = Color(0xFF6C4BFF);
  static const Color violetSoft = Color(0xFF9B85FF);
  static const Color mint = Color(0xFF3FE0A5);
  static const Color coral = Color(0xFFFF6B7D);
  static const Color amber = Color(0xFFFFC25C);
  static const Color sky = Color(0xFF52B6FF);

  static const LinearGradient violetGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8A6BFF), Color(0xFF4B2BD9)],
  );
}

class MoneyMotion {
  const MoneyMotion._();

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

const String _img = 'images/moneymanagement';
const String moneyIllustration = '$_img/dashboard.png';
const String moneyLogo = '$_img/logo.png';

const ImageProvider moneyAvatar = ResizeImage(
  AssetImage('$_img/pot1.jpg'),
  width: 240,
);

/// `$2,178.74`; [cents] false drops the decimals, [sign] prefixes + or −.
String usd(double value, {bool cents = true, bool sign = false}) {
  final negative = value < 0;
  final abs = value.abs();
  final whole = abs.truncate();
  final digits = whole.toString();
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
    out.write(digits[i]);
  }
  if (cents) {
    final c = ((abs - whole) * 100).round().clamp(0, 99);
    out.write('.${c.toString().padLeft(2, '0')}');
  }
  final prefix = sign ? (negative ? '−' : '+') : (negative ? '−' : '');
  return '$prefix\$$out';
}

/// Scales down slightly while pressed.
class MoneyPressable extends StatefulWidget {
  const MoneyPressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = 0.96,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;

  @override
  State<MoneyPressable> createState() => _MoneyPressableState();
}

class _MoneyPressableState extends State<MoneyPressable> {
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
        duration: MoneyMotion.of(context, const Duration(milliseconds: 130)),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Fades and slides its child in once, after [delay].
class MoneyEntrance extends StatefulWidget {
  const MoneyEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = const Offset(0, 26),
    this.duration = const Duration(milliseconds: 620),
  });

  final Widget child;
  final Duration delay;
  final Offset offset;
  final Duration duration;

  @override
  State<MoneyEntrance> createState() => _MoneyEntranceState();
}

class _MoneyEntranceState extends State<MoneyEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: MoneyMotion.emphasized,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MoneyMotion.reduced(context)) {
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

/// A dollar amount that rolls from its previous value to [value].
class MoneyCountUp extends StatelessWidget {
  const MoneyCountUp({
    super.key,
    required this.value,
    this.style,
    this.from,
    this.cents = true,
    this.sign = false,
    this.duration = const Duration(milliseconds: 1100),
  });

  final double value;
  final double? from;
  final TextStyle? style;
  final bool cents;
  final bool sign;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: from ?? value * 0.6, end: value),
      duration: MoneyMotion.of(context, duration),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Text(
        usd(v, cents: cents, sign: sign),
        style: style?.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

/// Segmented control with a sliding violet pill.
class MoneySegmented extends StatelessWidget {
  const MoneySegmented({
    super.key,
    required this.labels,
    required this.selected,
    required this.onPick,
    this.keyPrefix = 'money-seg',
    this.height = 44,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onPick;
  final String keyPrefix;
  final double height;

  @override
  Widget build(BuildContext context) {
    final d = MoneyMotion.of(context, MoneyMotion.medium);
    return Container(
      height: height,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: MoneyPalette.card,
        borderRadius: BorderRadius.circular(height / 2),
        border: Border.all(color: MoneyPalette.line),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth / labels.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: d,
                curve: MoneyMotion.emphasized,
                left: w * selected,
                top: 0,
                bottom: 0,
                width: w,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: MoneyPalette.violetGradient,
                    borderRadius: BorderRadius.circular(height / 2),
                    boxShadow: const [
                      BoxShadow(color: Color(0x666C4BFF), blurRadius: 14),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < labels.length; i++)
                    Expanded(
                      child: GestureDetector(
                        key: ValueKey('$keyPrefix-$i'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onPick(i),
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: d,
                            style: TextStyle(
                              color: i == selected
                                  ? Colors.white
                                  : MoneyPalette.muted,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                            child: Text(
                              labels[i],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class MoneySectionHeader extends StatelessWidget {
  const MoneySectionHeader({super.key, required this.title, this.trailing});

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
              color: MoneyPalette.text,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Round glass icon button.
class MoneyIconButton extends StatelessWidget {
  const MoneyIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 44,
  });

  final IconData icon;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return MoneyPressable(
      onTap: onTap,
      scale: 0.88,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: MoneyPalette.card,
          border: Border.all(color: MoneyPalette.line),
        ),
        child: Icon(icon, size: size * 0.46, color: MoneyPalette.text),
      ),
    );
  }
}

/// Primary pill button with the violet gradient.
class MoneyButton extends StatelessWidget {
  const MoneyButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.height = 56,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final double height;

  @override
  Widget build(BuildContext context) {
    return MoneyPressable(
      onTap: onTap,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: MoneyPalette.violetGradient,
          borderRadius: BorderRadius.circular(height / 2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x806C4BFF),
              blurRadius: 26,
              offset: Offset(0, 10),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20),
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
                  color: Colors.white,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (icon != null) ...[
              const SizedBox(width: 8),
              Icon(icon, color: Colors.white, size: 20),
            ],
          ],
        ),
      ),
    );
  }
}
