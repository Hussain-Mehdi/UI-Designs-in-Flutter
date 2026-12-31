import 'package:flutter/material.dart';

/// The original Todo look: white pages, a lavender-to-blush gradient, soft
/// grey shadows, charcoal type and a coloured accent tab on every card.
class TdPalette {
  const TdPalette._();

  static const Color page = Color(0xFFFFFFFF);
  static const Color card = Color(0xFFFEFEFE);
  static const Color field = Color(0xFFF8F8F8);
  static const Color gradA = Color(0xFFDBE2F4);
  static const Color gradB = Color(0xFFE9D2E2);
  static const Color ink = Color(0xFF333333);
  static const Color heading = Color(0xFF353535);
  static const Color body = Color(0xFF757575);
  static const Color muted = Color(0xFF8F8F8F);
  static const Color meta = Color(0xFFA5A5A5);
  static const Color icon = Color(0xFFA5A9AC);
  static const Color chip = Color(0xFFECECEC);
  static const Color shadow = Color(0xFFE8E9ED);
  static const Color line = Color(0xFFE3E3E3);
  static const Color success = Color(0xFF2E9E6A);
  static const Color urgent = Color(0xFFE5484D);

  static const LinearGradient gradient = LinearGradient(colors: [gradA, gradB]);

  static const List<BoxShadow> softShadow = [
    BoxShadow(color: shadow, blurRadius: 12, spreadRadius: 5),
  ];
}

class TdMotion {
  const TdMotion._();

  static const Curve emphasized = Cubic(0.2, 0, 0, 1);

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static Duration of(BuildContext context, Duration d) =>
      reduced(context) ? Duration.zero : d;

  /// AnimatedSize asserts on a zero duration, so reduced motion gets 1ms.
  static Duration size(BuildContext context, Duration d) =>
      reduced(context) ? const Duration(milliseconds: 1) : d;
}

/// The clock the app reads; tests pin it to a fixed moment.
class TdClock {
  const TdClock._();

  static DateTime Function() now = DateTime.now;
}

const List<String> weekdaysLong = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];
const List<String> weekdaysShort = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];
const List<String> monthsLong = [
  'January', 'February', 'March', 'April', 'May', 'June', //
  'July', 'August', 'September', 'October', 'November', 'December',
];

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Monday of the current week.
DateTime weekStart() {
  final today = dateOnly(TdClock.now());
  return today.subtract(Duration(days: today.weekday - 1));
}

/// 0 for Monday … 6 for Sunday.
int todayIndex() => TdClock.now().weekday - 1;

DateTime dayDate(int day) => weekStart().add(Duration(days: day));

/// `Tuesday, 28 September 2027`
String longDate(int day) {
  final d = dayDate(day);
  return '${weekdaysLong[d.weekday - 1]}, ${d.day} ${monthsLong[d.month - 1]} '
      '${d.year}';
}

/// `Today`, `Tomorrow`, `Yesterday`, `Friday`.
String dayName(int day) {
  final diff = day - todayIndex();
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Tomorrow';
  if (diff == -1) return 'Yesterday';
  return weekdaysLong[day];
}

/// `11:00 AM`
String timeLabel(int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '$h12:${m.toString().padLeft(2, '0')} ${h < 12 ? 'AM' : 'PM'}';
}

String greeting() {
  final h = TdClock.now().hour;
  if (h < 12) return 'Good Morning';
  if (h < 17) return 'Good Afternoon';
  return 'Good Evening';
}

/// Scales down slightly while pressed.
class TdPressable extends StatefulWidget {
  const TdPressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.96,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  @override
  State<TdPressable> createState() => _TdPressableState();
}

class _TdPressableState extends State<TdPressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.onTap != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: on ? (_) => _set(true) : null,
      onTapUp: on ? (_) => _set(false) : null,
      onTapCancel: () => _set(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: TdMotion.of(context, const Duration(milliseconds: 130)),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Fades, slides and optionally scales its child in once, after [delay].
class TdEntrance extends StatefulWidget {
  const TdEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = const Offset(0, 24),
    this.scale = 1,
    this.duration = const Duration(milliseconds: 620),
  });

  final Widget child;
  final Duration delay;
  final Offset offset;
  final double scale;
  final Duration duration;

  @override
  State<TdEntrance> createState() => _TdEntranceState();
}

class _TdEntranceState extends State<TdEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: TdMotion.emphasized,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (TdMotion.reduced(context)) {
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
      builder: (context, child) {
        final t = _t.value;
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: widget.offset * (1 - t),
            child: widget.scale == 1
                ? child
                : Transform.scale(
                    scale: widget.scale + (1 - widget.scale) * t,
                    child: child,
                  ),
          ),
        );
      },
    );
  }
}

/// A number that counts to [value] when it first shows or changes.
class CountUp extends StatelessWidget {
  const CountUp({
    super.key,
    required this.value,
    this.format,
    this.style,
    this.duration = const Duration(milliseconds: 900),
  });

  final double value;
  final String Function(double v)? format;
  final TextStyle? style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: TdMotion.of(context, duration),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) =>
          Text(format?.call(v) ?? v.round().toString(), style: style),
    );
  }
}

/// The original card divider, now a progress line: a hairline track with an
/// accent fill that sweeps to its value.
class TdProgressLine extends StatelessWidget {
  const TdProgressLine({
    super.key,
    required this.value,
    required this.color,
    this.track = TdPalette.line,
    this.height = 3,
    this.delay = Duration.zero,
  });

  final double value;
  final Color color;
  final Color track;
  final double height;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0);
    final done = v >= 1;
    return _Delayed(
      delay: delay,
      builder: (armed) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: armed ? v : 0),
        duration: TdMotion.of(context, const Duration(milliseconds: 900)),
        curve: TdMotion.emphasized,
        builder: (context, t, _) => TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: done ? TdPalette.success : color),
          duration: TdMotion.of(context, const Duration(milliseconds: 420)),
          builder: (context, c, _) => ClipRRect(
            borderRadius: BorderRadius.circular(height),
            child: SizedBox(
              height: height,
              child: Stack(
                children: [
                  Positioned.fill(child: ColoredBox(color: track)),
                  FractionallySizedBox(
                    widthFactor: t,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(height),
                        gradient: LinearGradient(
                          colors: [c!.withValues(alpha: 0.65), c],
                        ),
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Builds with `false` until [delay] has passed, then with `true`.
class _Delayed extends StatefulWidget {
  const _Delayed({required this.delay, required this.builder});

  final Duration delay;
  final Widget Function(bool armed) builder;

  @override
  State<_Delayed> createState() => _DelayedState();
}

class _DelayedState extends State<_Delayed> {
  bool _armed = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.delay == Duration.zero || TdMotion.reduced(context)) {
      _armed = true;
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) setState(() => _armed = true);
      });
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(_armed);
}

/// Swaps text with a short vertical roll, like an odometer.
class RollText extends StatelessWidget {
  const RollText(
    this.text, {
    super.key,
    this.style,
    this.alignment = Alignment.centerLeft,
  });

  final String text;
  final TextStyle? style;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: TdMotion.of(context, const Duration(milliseconds: 380)),
      switchInCurve: TdMotion.emphasized,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, a) {
        final incoming = child.key == ValueKey(text);
        return ClipRect(
          child: SlideTransition(
            position: Tween(
              begin: Offset(0, incoming ? 0.9 : -0.9),
              end: Offset.zero,
            ).animate(a),
            child: FadeTransition(opacity: a, child: child),
          ),
        );
      },
      layoutBuilder: (current, previous) =>
          Stack(alignment: alignment, children: [...previous, ?current]),
      child: Text(
        text,
        key: ValueKey(text),
        style: style,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

/// The original section header: bold title, small grey action.
class TdSectionHeader extends StatelessWidget {
  const TdSectionHeader({
    super.key,
    required this.title,
    required this.action,
    this.onAction,
    this.actionKey,
  });

  final String title;
  final String action;
  final VoidCallback? onAction;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          Expanded(
            child: RollText(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: TdPalette.ink,
              ),
            ),
          ),
          TdPressable(
            key: actionKey,
            onTap: onAction,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
              child: Text(
                action,
                style: const TextStyle(fontSize: 12, color: TdPalette.muted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The original round grey icon button (back, settings).
class TdRoundButton extends StatelessWidget {
  const TdRoundButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 40,
    this.iconSize = 22,
    this.dark = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final double iconSize;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return TdPressable(
      onTap: onTap,
      scale: 0.9,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: dark ? TdPalette.ink : const Color(0xDAECECEC),
          boxShadow: dark
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Icon(
          icon,
          size: iconSize,
          color: dark ? Colors.white : TdPalette.icon,
        ),
      ),
    );
  }
}
