import 'package:flutter/material.dart';

/// The original Management look: white pages, navy type, a deep-navy hero
/// card and soft periwinkle tiles.
class MgmtPalette {
  const MgmtPalette._();

  static const Color page = Color(0xFFFFFFFF);
  static const Color navy = Color(0xFF0A3E7B);
  static const Color deep = Color(0xFF0D3571);
  static const Color ink = Color(0xFF0F3776);
  static const Color tile = Color(0xFFEBF1FD);
  static const Color tileDeep = Color(0xFFD7DFF0);
  static const Color field = Color(0xFFF7F7F9);
  static const Color grey = Color(0xFF929292);
  static const Color track = Color(0xFFDDE3EE);
  static const Color line = Color(0xFFEEF1F6);
  static const Color live = Color(0xFFFF5A5F);
  static const Color success = Color(0xFF22B573);
  static const Color amber = Color(0xFFF5A524);
  static const Color callBg = Color(0xFF071C3A);
}

class MgmtMotion {
  const MgmtMotion._();

  static const Curve emphasized = Cubic(0.2, 0, 0, 1);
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

/// The clock the app reads; tests pin it to a fixed moment.
class MgmtClock {
  const MgmtClock._();

  static DateTime Function() now = DateTime.now;
}

const List<String> _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];
const List<String> _monthsLong = [
  'January', 'February', 'March', 'April', 'May', 'June', //
  'July', 'August', 'September', 'October', 'November', 'December',
];
const List<String> _weekdays = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

/// `May 12, 2027`
String dayLabel(DateTime d) => '${_months[d.month - 1]} ${d.day}, ${d.year}';

/// `December 2026`
String monthLabel(DateTime d) => '${_monthsLong[d.month - 1]} ${d.year}';

/// `Mon`
String weekdayLabel(DateTime d) => _weekdays[d.weekday - 1];

/// `9:30 AM`
String timeLabel(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m ${d.hour < 12 ? 'AM' : 'PM'}';
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String greeting(DateTime now) => now.hour < 12
    ? 'Good Morning'
    : now.hour < 17
    ? 'Good Afternoon'
    : 'Good Evening';

/// Scales down slightly while pressed.
class MgmtPressable extends StatefulWidget {
  const MgmtPressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.96,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  @override
  State<MgmtPressable> createState() => _MgmtPressableState();
}

class _MgmtPressableState extends State<MgmtPressable> {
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
        duration: MgmtMotion.of(context, const Duration(milliseconds: 130)),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Fades and slides its child in once, after [delay].
class MgmtEntrance extends StatefulWidget {
  const MgmtEntrance({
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
  State<MgmtEntrance> createState() => _MgmtEntranceState();
}

class _MgmtEntranceState extends State<MgmtEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: MgmtMotion.emphasized,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MgmtMotion.reduced(context)) {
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

/// A number that counts up to [value] when it first shows or changes.
class CountUp extends StatelessWidget {
  const CountUp({
    super.key,
    required this.value,
    required this.format,
    this.style,
    this.duration = const Duration(milliseconds: 900),
  });

  final double value;
  final String Function(double v) format;
  final TextStyle? style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: MgmtMotion.of(context, duration),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => Text(format(v), style: style),
    );
  }
}

/// A thin rounded progress bar that fills to [value].
class MgmtProgressBar extends StatelessWidget {
  const MgmtProgressBar({
    super.key,
    required this.value,
    this.color = MgmtPalette.ink,
    this.track = MgmtPalette.track,
    this.height = 4,
  });

  final double value;
  final Color color;
  final Color track;
  final double height;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value.clamp(0.0, 1.0)),
      duration: MgmtMotion.of(context, const Duration(milliseconds: 900)),
      curve: MgmtMotion.emphasized,
      builder: (context, v, _) => ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: SizedBox(
          height: height,
          child: Stack(
            children: [
              Positioned.fill(child: ColoredBox(color: track)),
              FractionallySizedBox(
                widthFactor: v,
                child: ColoredBox(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
