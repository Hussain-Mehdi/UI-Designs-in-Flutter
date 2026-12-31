import 'package:flutter/material.dart';

/// The original Project Management look: a warm cream page, a white sheet with
/// elliptical shoulders, charcoal type and butter-yellow stat tiles.
class PmPalette {
  const PmPalette._();

  static const Color page = Color(0xFFFAF4F2);
  static const Color sheet = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF333333);
  static const Color title = Color(0xFF3D3733);
  static const Color body = Color(0xFF555555);
  static const Color grey = Color(0xFF9E9E9E);
  static const Color soft = Color(0xFF7C7C7C);
  static const Color border = Color(0xFFDCDCDC);
  static const Color chip = Color(0xFFF2EDED);
  static const Color track = Color(0xFFD6D6D6);
  static const Color star = Color(0xFFF8B916);
  static const Color tile = Color(0xFFFFE7AB);
  static const Color urgent = Color(0xFFE5484D);
  static const Color success = Color(0xFF2E9E6A);
  static const Color online = Color(0xFF34C77B);
}

class PmMotion {
  const PmMotion._();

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
class PmClock {
  const PmClock._();

  static DateTime Function() now = DateTime.now;
}

const List<String> _weekdaysLong = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];
const List<String> _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// `Deadline is today`, `Deadline is Friday`, `Deadline is Mar 21`.
String deadlineLabel(int days) {
  if (days < 0) return 'Overdue';
  if (days == 0) return 'Deadline is today';
  if (days == 1) return 'Deadline is tomorrow';
  final d = dateOnly(PmClock.now()).add(Duration(days: days));
  if (days < 7) return 'Deadline is ${_weekdaysLong[d.weekday - 1]}';
  return 'Deadline is ${_months[d.month - 1]} ${d.day}';
}

/// `Due today`, `Due Friday`, `Due Jan 7`.
String dueLabel(int days) {
  if (days < 0) return 'Overdue';
  if (days == 0) return 'Due today';
  if (days == 1) return 'Due tomorrow';
  final d = dateOnly(PmClock.now()).add(Duration(days: days));
  if (days < 7) return 'Due ${_weekdaysLong[d.weekday - 1]}';
  return 'Due ${_months[d.month - 1]} ${d.day}';
}

/// `Overdue`, `Today`, `Tomorrow`, `Fri`.
String dueShort(int days) {
  if (days < 0) return 'Overdue';
  if (days == 0) return 'Today';
  if (days == 1) return 'Tomorrow';
  final d = dateOnly(PmClock.now()).add(Duration(days: days));
  return _weekdaysLong[d.weekday - 1].substring(0, 3);
}

/// `45m`, `5hr`.
String hoursLabel(int minutes) {
  if (minutes <= 0) return 'Done';
  if (minutes < 60) return '${minutes}m';
  return '${(minutes / 60).round()}hr';
}

/// `3h 12m`
String trackedLabel(int seconds) {
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  return '${h}h ${m.toString().padLeft(2, '0')}m';
}

/// Scales down slightly while pressed.
class PmPressable extends StatefulWidget {
  const PmPressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.96,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  @override
  State<PmPressable> createState() => _PmPressableState();
}

class _PmPressableState extends State<PmPressable> {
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
        duration: PmMotion.of(context, const Duration(milliseconds: 130)),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Fades, slides and optionally scales its child in once, after [delay].
class PmEntrance extends StatefulWidget {
  const PmEntrance({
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
  State<PmEntrance> createState() => _PmEntranceState();
}

class _PmEntranceState extends State<PmEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: PmMotion.emphasized,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (PmMotion.reduced(context)) {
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
      duration: PmMotion.of(context, duration),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) =>
          Text(format?.call(v) ?? v.round().toString(), style: style),
    );
  }
}

/// The original bar: a grey track with a charcoal fill.
class PmProgressBar extends StatelessWidget {
  const PmProgressBar({
    super.key,
    required this.value,
    this.color = Colors.black,
    this.track = PmPalette.track,
    this.height = 5,
  });

  final double value;
  final Color color;
  final Color track;
  final double height;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
      duration: PmMotion.of(context, const Duration(milliseconds: 900)),
      curve: PmMotion.emphasized,
      builder: (context, v, _) => ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: height,
          child: Stack(
            children: [
              Positioned.fill(child: ColoredBox(color: track)),
              FractionallySizedBox(
                widthFactor: v,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Swaps text with a short vertical roll, like an odometer.
class RollText extends StatelessWidget {
  const RollText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: PmMotion.of(context, const Duration(milliseconds: 360)),
      switchInCurve: PmMotion.emphasized,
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
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.centerLeft,
        children: [...previous, ?current],
      ),
      child: Text(text, key: ValueKey(text), style: style),
    );
  }
}

/// The section header the original repeats: bold title, grey "See All".
class PmSectionHeader extends StatelessWidget {
  const PmSectionHeader({
    super.key,
    required this.title,
    this.action = 'See All',
    this.onAction,
    this.actionKey,
    this.size = 16,
  });

  final String title;
  final String action;
  final VoidCallback? onAction;
  final Key? actionKey;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: size,
              fontWeight: FontWeight.bold,
              color: PmPalette.ink,
            ),
          ),
        ),
        if (onAction != null)
          PmPressable(
            key: actionKey,
            onTap: onAction,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
              child: AnimatedSwitcher(
                duration: PmMotion.of(
                  context,
                  const Duration(milliseconds: 220),
                ),
                child: Text(
                  action,
                  key: ValueKey(action),
                  style: const TextStyle(fontSize: 14, color: PmPalette.grey),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
