import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'money_style.dart';

/// Balance line with a soft area fill. On first show the line draws itself
/// left to right; when [values] change it morphs into the new shape. Drag
/// across it to scrub: a guide and dot follow the finger and [onScrub]
/// reports the value under it (null when released).
class BalanceChart extends StatefulWidget {
  const BalanceChart({
    super.key,
    required this.values,
    this.color = MoneyPalette.violetSoft,
    this.height = 170,
    this.onScrub,
  });

  final List<double> values;
  final Color color;
  final double height;
  final ValueChanged<double?>? onScrub;

  @override
  State<BalanceChart> createState() => _BalanceChartState();
}

class _BalanceChartState extends State<BalanceChart>
    with TickerProviderStateMixin {
  static const int _samples = 60;

  late final AnimationController _draw = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  late final AnimationController _morph = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  late List<double> _from = _resample(widget.values);
  late List<double> _to = _from;
  double? _scrubX;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_draw.isAnimating || _draw.isCompleted) return;
    if (MoneyMotion.reduced(context)) {
      _draw.value = 1;
    } else {
      _draw.forward();
    }
    _morph.value = 1;
  }

  @override
  void didUpdateWidget(BalanceChart old) {
    super.didUpdateWidget(old);
    if (identical(old.values, widget.values)) return;
    _from = _current;
    _to = _resample(widget.values);
    if (MoneyMotion.reduced(context)) {
      _morph.value = 1;
    } else {
      _morph.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _draw.dispose();
    _morph.dispose();
    super.dispose();
  }

  List<double> get _current {
    final t = MoneyMotion.emphasized.transform(_morph.value);
    return [
      for (var i = 0; i < _samples; i++) _from[i] + (_to[i] - _from[i]) * t,
    ];
  }

  /// Linear resample to a fixed count so any two series can morph.
  static List<double> _resample(List<double> v) {
    if (v.length == 1) return List.filled(_samples, v.first);
    return [
      for (var i = 0; i < _samples; i++)
        () {
          final x = i / (_samples - 1) * (v.length - 1);
          final a = x.floor();
          final b = math.min(a + 1, v.length - 1);
          return v[a] + (v[b] - v[a]) * (x - a);
        }(),
    ];
  }

  void _scrub(Offset local, double width) {
    final x = local.dx.clamp(0.0, width);
    setState(() => _scrubX = x);
    final values = _current;
    final i = (x / width * (_samples - 1)).round();
    widget.onScrub?.call(values[i]);
  }

  void _release() {
    setState(() => _scrubX = null);
    widget.onScrub?.call(null);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: LayoutBuilder(
        builder: (context, box) => GestureDetector(
          key: const ValueKey('money-chart'),
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: (d) => _scrub(d.localPosition, box.maxWidth),
          onHorizontalDragUpdate: (d) => _scrub(d.localPosition, box.maxWidth),
          onHorizontalDragEnd: (_) => _release(),
          onHorizontalDragCancel: _release,
          child: AnimatedBuilder(
            animation: Listenable.merge([_draw, _morph]),
            builder: (context, _) => CustomPaint(
              size: Size.infinite,
              painter: _LinePainter(
                values: _current,
                reveal: MoneyMotion.emphasized.transform(_draw.value),
                color: widget.color,
                scrubX: _scrubX,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  const _LinePainter({
    required this.values,
    required this.reveal,
    required this.color,
    required this.scrubX,
  });

  final List<double> values;
  final double reveal;
  final Color color;
  final double? scrubX;

  @override
  void paint(Canvas canvas, Size size) {
    final lo = values.reduce(math.min);
    final hi = values.reduce(math.max);
    final range = math.max(hi - lo, hi.abs() * 0.02 + 1);
    const top = 14.0;
    final bottom = size.height - 6;
    Offset at(int i) => Offset(
      i / (values.length - 1) * size.width,
      bottom - (values[i] - lo) / range * (bottom - top),
    );

    // Smooth curve through the samples (midpoint quadratic smoothing).
    final line = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      final p0 = at(i - 1);
      final p1 = at(i);
      final mid = Offset((p0.dx + p1.dx) / 2, (p0.dy + p1.dy) / 2);
      line.quadraticBezierTo(p0.dx, p0.dy, mid.dx, mid.dy);
    }
    line.lineTo(at(values.length - 1).dx, at(values.length - 1).dy);

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width * reveal, size.height));

    // Faint grid.
    for (var g = 0; g < 3; g++) {
      final y = top + (bottom - top) * g / 2;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.05)
          ..strokeWidth = 1,
      );
    }

    final area = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.32), color.withValues(alpha: 0)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = color.withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
    canvas.restore();

    // Leading dot rides the reveal edge, then rests on the last point.
    final headIndex = ((values.length - 1) * reveal).round();
    final head = scrubX == null
        ? at(headIndex)
        : at((scrubX! / size.width * (values.length - 1)).round());
    if (scrubX != null) {
      canvas.drawLine(
        Offset(head.dx, 0),
        Offset(head.dx, size.height),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.35)
          ..strokeWidth = 1,
      );
    }
    canvas.drawCircle(head, 9, Paint()..color = color.withValues(alpha: 0.25));
    canvas.drawCircle(head, 5, Paint()..color = Colors.white);
    canvas.drawCircle(head, 3, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_LinePainter old) => true;
}

/// Donut with a small gap between slices. Slices sweep in one after another;
/// the [selected] slice thickens and steps out from the centre.
class SpendDonut extends StatefulWidget {
  const SpendDonut({
    super.key,
    required this.values,
    required this.colors,
    required this.selected,
    required this.onSelect,
    this.size = 220,
    this.center,
  });

  final List<double> values;
  final List<Color> colors;
  final int? selected;
  final ValueChanged<int?> onSelect;
  final double size;
  final Widget? center;

  @override
  State<SpendDonut> createState() => _SpendDonutState();
}

class _SpendDonutState extends State<SpendDonut>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.isAnimating || _c.isCompleted) return;
    if (MoneyMotion.reduced(context)) {
      _c.value = 1;
    } else {
      Future.delayed(const Duration(milliseconds: 250), () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _tap(Offset local) {
    final c = Offset(widget.size / 2, widget.size / 2);
    final v = local - c;
    final r = v.distance;
    if (r < widget.size * 0.28 || r > widget.size / 2) {
      widget.onSelect(null);
      return;
    }
    var a = math.atan2(v.dy, v.dx) + math.pi / 2;
    if (a < 0) a += 2 * math.pi;
    final total = widget.values.fold(0.0, (s, x) => s + x);
    var acc = 0.0;
    for (var i = 0; i < widget.values.length; i++) {
      acc += widget.values[i] / total * 2 * math.pi;
      if (a <= acc) {
        widget.onSelect(widget.selected == i ? null : i);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const ValueKey('money-donut'),
      onTapUp: (d) => _tap(d.localPosition),
      child: SizedBox.square(
        dimension: widget.size,
        child: TweenAnimationBuilder<double>(
          // Animates selection in/out; keyed by the selected index.
          key: ValueKey(widget.selected),
          tween: Tween(begin: 0, end: 1),
          duration: MoneyMotion.of(context, MoneyMotion.medium),
          curve: MoneyMotion.spring,
          builder: (context, pop, child) => AnimatedBuilder(
            animation: _c,
            builder: (context, child) => CustomPaint(
              painter: _DonutPainter(
                values: widget.values,
                colors: widget.colors,
                progress: _c.value,
                selected: widget.selected,
                pop: pop,
              ),
              child: child,
            ),
            child: child,
          ),
          child: Center(child: widget.center),
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.values,
    required this.colors,
    required this.progress,
    required this.selected,
    required this.pop,
  });

  final List<double> values;
  final List<Color> colors;
  final double progress;
  final int? selected;
  final double pop;

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold(0.0, (s, x) => s + x);
    if (total <= 0) return;
    const stroke = 24.0;
    final c = size.center(Offset.zero);
    final r = size.width / 2 - stroke / 2 - 8;
    const gap = 0.045;
    var start = -math.pi / 2;
    final n = values.length;
    for (var i = 0; i < n; i++) {
      final full = values[i] / total * 2 * math.pi;
      // Staggered sweep: each slice grows inside its own time window.
      final w0 = i / n * 0.6;
      final t = ((progress - w0) / 0.4).clamp(0.0, 1.0);
      final sweep =
          math.max(0.0, full - gap) * Curves.easeOutCubic.transform(t);
      final isSel = selected == i;
      final dir = start + full / 2;
      final shift = isSel ? 8 * pop : 0.0;
      final cc = c + Offset(math.cos(dir), math.sin(dir)) * shift;
      final faded = selected != null && !isSel;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke + (isSel ? 8 * pop : 0)
        ..strokeCap = StrokeCap.butt
        ..color = colors[i].withValues(alpha: faded ? 0.35 : 1);
      if (sweep > 0) {
        canvas.drawArc(
          Rect.fromCircle(center: cc, radius: r),
          start + gap / 2,
          sweep,
          false,
          paint,
        );
      }
      start += full;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => true;
}

/// Six monthly bars that rise in turn; the current month glows violet and a
/// dashed line marks the average.
class MonthBars extends StatelessWidget {
  const MonthBars({
    super.key,
    required this.values,
    required this.labels,
    this.height = 140,
  });

  final List<double> values;
  final List<String> labels;
  final double height;

  @override
  Widget build(BuildContext context) {
    final peak = values.reduce(math.max) * 1.1;
    final avg = values.fold(0.0, (s, v) => s + v) / values.length;
    final reduced = MoneyMotion.reduced(context);
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 22 + (height - 22) * avg / peak,
            child: CustomPaint(
              painter: const _DashPainter(),
              size: const Size(double.infinity, 1),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < values.length; i++)
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: values[i] / peak),
                        duration: reduced
                            ? Duration.zero
                            : Duration(milliseconds: 700 + 90 * i),
                        curve: Interval(
                          i / values.length * 0.4,
                          1,
                          curve: Curves.easeOutBack,
                        ),
                        builder: (context, v, _) {
                          final last = i == values.length - 1;
                          return Container(
                            width: 22,
                            height: math.max(4, (height - 22) * v),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              gradient: last
                                  ? const LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        MoneyPalette.violetSoft,
                                        MoneyPalette.violet,
                                      ],
                                    )
                                  : null,
                              color: last
                                  ? null
                                  : MoneyPalette.violetSoft.withValues(
                                      alpha: 0.32,
                                    ),
                              boxShadow: last
                                  ? const [
                                      BoxShadow(
                                        color: Color(0x666C4BFF),
                                        blurRadius: 14,
                                      ),
                                    ]
                                  : null,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 16,
                        child: Text(
                          labels[i],
                          style: TextStyle(
                            color: i == values.length - 1
                                ? MoneyPalette.text
                                : MoneyPalette.faint,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, 0), Offset(x + 4, 0), p);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => false;
}

/// A glass jar filled to [level] with liquid whose surface rolls in a
/// gentle wave. Level changes slosh up with a spring.
class LiquidJar extends StatefulWidget {
  const LiquidJar({
    super.key,
    required this.level,
    required this.color,
    this.width = 92,
    this.height = 118,
  });

  final double level;
  final Color color;
  final double width;
  final double height;

  @override
  State<LiquidJar> createState() => _LiquidJarState();
}

class _LiquidJarState extends State<LiquidJar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _wave = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MoneyMotion.reduced(context)) {
      _wave.stop();
    } else if (!_wave.isAnimating) {
      _wave.repeat();
    }
  }

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: widget.level),
      duration: MoneyMotion.of(context, const Duration(milliseconds: 1400)),
      curve: Curves.elasticOut,
      builder: (context, level, _) => AnimatedBuilder(
        animation: _wave,
        builder: (context, _) => CustomPaint(
          size: Size(widget.width, widget.height),
          painter: _JarPainter(
            level: level,
            phase: _wave.value * 2 * math.pi,
            color: widget.color,
          ),
        ),
      ),
    );
  }
}

class _JarPainter extends CustomPainter {
  const _JarPainter({
    required this.level,
    required this.phase,
    required this.color,
  });

  final double level;
  final double phase;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // Jar outline: a short neck over a rounded body.
    final neck = RRect.fromLTRBR(
      w * 0.22,
      0,
      w * 0.78,
      h * 0.12,
      const Radius.circular(5),
    );
    final body = RRect.fromLTRBR(0, h * 0.1, w, h, Radius.circular(w * 0.26));
    final jar = Path()..addRRect(body);

    canvas.drawRRect(
      neck,
      Paint()..color = Colors.white.withValues(alpha: 0.22),
    );
    canvas.drawPath(jar, Paint()..color = Colors.white.withValues(alpha: 0.06));

    canvas.save();
    canvas.clipPath(jar);
    final inner = h * 0.9;
    final surface = h - inner * level.clamp(0.0, 1.08);
    final amp = 4.0 * (level > 0.02 ? 1 : 0);
    Path wave(double shift, double a) {
      final p = Path()..moveTo(0, h);
      for (var x = 0.0; x <= w; x += 2) {
        p.lineTo(
          x,
          surface + math.sin(x / w * 2 * math.pi + phase + shift) * a,
        );
      }
      return p
        ..lineTo(w, h)
        ..close();
    }

    canvas.drawPath(
      wave(math.pi, amp * 0.7),
      Paint()..color = color.withValues(alpha: 0.45),
    );
    canvas.drawPath(
      wave(0, amp),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color, Color.lerp(color, Colors.black, 0.35)!],
        ).createShader(Rect.fromLTWH(0, surface, w, h - surface)),
    );
    canvas.restore();

    // Glass edge and a highlight streak.
    canvas.drawPath(
      jar,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: 0.28),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(
        w * 0.12,
        h * 0.22,
        w * 0.2,
        h * 0.7,
        const Radius.circular(4),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.18),
    );
  }

  @override
  bool shouldRepaint(_JarPainter old) =>
      old.level != level || old.phase != phase || old.color != color;
}
