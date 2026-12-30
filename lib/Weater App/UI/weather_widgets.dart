import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'weather_data.dart';
import 'weather_style.dart';

// ---------------------------------------------------------------------------
// Temperature curve
// ---------------------------------------------------------------------------

/// Smooth temperature curve that draws itself in, with a glowing marker that
/// glides to the selected hour.
class TemperatureChart extends StatelessWidget {
  const TemperatureChart({
    super.key,
    required this.hours,
    required this.selected,
  });

  final List<HourForecast> hours;
  final int selected;

  @override
  Widget build(BuildContext context) {
    // Draw-in plays once per data set (the parent keys this per tab).
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeInOutCubic,
      builder: (context, draw, _) => TweenAnimationBuilder<double>(
        tween: Tween(end: selected.toDouble()),
        duration: const Duration(milliseconds: 560),
        curve: WeatherMotion.emphasized,
        builder: (context, marker, _) => CustomPaint(
          size: Size.infinite,
          painter: _TemperatureChartPainter(
            fontFamily: DefaultTextStyle.of(context).style.fontFamily,
            temps: [for (final h in hours) h.temp.toDouble()],
            labels: [for (final h in hours) h.time],
            draw: draw,
            marker: marker,
          ),
        ),
      ),
    );
  }
}

class _TemperatureChartPainter extends CustomPainter {
  _TemperatureChartPainter({
    required this.fontFamily,
    required this.temps,
    required this.labels,
    required this.draw,
    required this.marker,
  });

  final String? fontFamily;
  final List<double> temps;
  final List<String> labels;
  final double draw;
  final double marker;

  static const double _top = 34; // room for the marker bubble
  static const double _bottom = 22; // room for hour labels
  static const double _side = 18;

  @override
  void paint(Canvas canvas, Size size) {
    if (temps.length < 2) return;
    final lo = temps.reduce(math.min) - 2;
    final hi = temps.reduce(math.max) + 2;
    final plotH = size.height - _top - _bottom;
    final step = (size.width - _side * 2) / (temps.length - 1);

    Offset pointAt(int i) => Offset(
      _side + step * i,
      _top + plotH * (1 - (temps[i] - lo) / (hi - lo)),
    );
    final points = [for (var i = 0; i < temps.length; i++) pointAt(i)];

    // Smooth curve: horizontal-tangent cubic segments between points.
    final curve = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final a = points[i];
      final b = points[i + 1];
      final mid = (b.dx - a.dx) / 2;
      curve.cubicTo(a.dx + mid, a.dy, b.dx - mid, b.dy, b.dx, b.dy);
    }

    final drawX = _side + (size.width - _side * 2) * draw;

    // Gradient fill under the curve, revealed left-to-right with the stroke.
    final fill = Path.from(curve)
      ..lineTo(points.last.dx, size.height - _bottom)
      ..lineTo(points.first.dx, size.height - _bottom)
      ..close();
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(0, 0, drawX, size.height));
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            WeatherPalette.sun.withValues(alpha: 0.28),
            WeatherPalette.sun.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, _top, size.width, plotH)),
    );
    canvas.restore();

    // Stroke drawn progressively along its length.
    final metric = curve.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * draw),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          colors: [
            Color(0xFFFFE08A),
            WeatherPalette.sun,
            WeatherPalette.sunDeep,
          ],
        ).createShader(Offset.zero & size),
    );

    // Hour dots + labels appear as the line reaches them.
    final labelStyle = TextStyle(
      fontFamily: fontFamily,
      fontSize: 10,
      fontWeight: FontWeight.w600,
      color: WeatherPalette.textMuted,
    );
    for (var i = 0; i < points.length; i++) {
      final reached = ((drawX - points[i].dx) / 24).clamp(0.0, 1.0);
      if (reached <= 0) continue;
      canvas.drawCircle(
        points[i],
        2.6 * reached,
        Paint()..color = Colors.white.withValues(alpha: 0.75 * reached),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: labelStyle.copyWith(
            color: labelStyle.color!.withValues(alpha: 0.5 * reached),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(points[i].dx - tp.width / 2, size.height - tp.height),
      );
    }

    if (draw < 0.98) return;

    // Marker: find the curve point at the marker's x (bisect along metric).
    final mx = _side + step * marker;
    final markerPos = _pointOnCurveAtX(metric, mx);

    final dash = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..strokeWidth = 1;
    for (var y = markerPos.dy + 8; y < size.height - _bottom; y += 6) {
      canvas.drawLine(Offset(mx, y), Offset(mx, y + 3), dash);
    }
    canvas.drawCircle(
      markerPos,
      11,
      Paint()..color = WeatherPalette.sun.withValues(alpha: 0.22),
    );
    canvas.drawCircle(markerPos, 6, Paint()..color = WeatherPalette.sun);
    canvas.drawCircle(markerPos, 2.6, Paint()..color = WeatherPalette.base);

    // Temperature bubble above the marker.
    final value = _interpolate(marker).round();
    final bubbleText = TextPainter(
      text: TextSpan(
        text: '$value°',
        style: TextStyle(
          fontFamily: fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: WeatherPalette.base,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final bubble = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(mx.clamp(22.0, size.width - 22), markerPos.dy - 24),
        width: bubbleText.width + 16,
        height: 22,
      ),
      const Radius.circular(11),
    );
    canvas.drawRRect(bubble, Paint()..color = WeatherPalette.sun);
    bubbleText.paint(
      canvas,
      bubble.center - Offset(bubbleText.width / 2, bubbleText.height / 2),
    );
  }

  double _interpolate(double index) {
    final i = index.floor().clamp(0, temps.length - 1);
    final j = (i + 1).clamp(0, temps.length - 1);
    final f = index - i;
    return temps[i] + (temps[j] - temps[i]) * f;
  }

  Offset _pointOnCurveAtX(ui.PathMetric metric, double x) {
    var lo = 0.0;
    var hi = metric.length;
    for (var k = 0; k < 18; k++) {
      final mid = (lo + hi) / 2;
      final pos = metric.getTangentForOffset(mid)!.position;
      if (pos.dx < x) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return metric.getTangentForOffset((lo + hi) / 2)!.position;
  }

  @override
  bool shouldRepaint(covariant _TemperatureChartPainter old) =>
      old.draw != draw || old.marker != marker || old.temps != temps;
}

// ---------------------------------------------------------------------------
// Metric tiles
// ---------------------------------------------------------------------------

/// Glass tile with an animated ring gauge (humidity, rain chance).
class GaugeTile extends StatelessWidget {
  const GaugeTile({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;

  /// 0–100.
  final int value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: WeatherPalette.glass(radius: 20),
      child: Row(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value / 100),
            duration: const Duration(milliseconds: 900),
            curve: WeatherMotion.emphasized,
            builder: (context, v, _) => SizedBox.square(
              dimension: 38,
              child: CustomPaint(
                painter: _RingPainter(progress: v, color: color),
                child: Center(child: Icon(icon, size: 15, color: color)),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _TileText(
              label: label,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: value.toDouble()),
                duration: const Duration(milliseconds: 900),
                curve: WeatherMotion.emphasized,
                builder: (context, v, _) =>
                    Text('${v.round()}%', style: _tileValueStyle),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Glass tile with a compass arrow that swings to the wind direction.
class WindTile extends StatelessWidget {
  const WindTile({super.key, required this.mph, required this.degrees});

  final int mph;
  final double degrees;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: WeatherPalette.glass(radius: 20),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
            ),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: degrees),
              duration: const Duration(milliseconds: 1000),
              curve: WeatherMotion.pop,
              builder: (context, deg, _) => Transform.rotate(
                angle: deg * math.pi / 180,
                child: const Icon(
                  Icons.navigation_rounded,
                  size: 17,
                  color: WeatherPalette.sun,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _TileText(
              label: 'Wind',
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: mph.toDouble()),
                duration: const Duration(milliseconds: 900),
                curve: WeatherMotion.emphasized,
                builder: (context, v, _) => Text.rich(
                  TextSpan(
                    text: '${v.round()}',
                    children: [
                      TextSpan(
                        text: ' mph',
                        style: _tileValueStyle.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: WeatherPalette.textMuted,
                        ),
                      ),
                    ],
                  ),
                  style: _tileValueStyle,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const TextStyle _tileValueStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w700,
  color: WeatherPalette.textPrimary,
  fontFeatures: [FontFeature.tabularFigures()],
);

class _TileText extends StatelessWidget {
  const _TileText({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: WeatherPalette.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          child,
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(2);
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..color = Colors.white.withValues(alpha: 0.12),
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * progress.clamp(0.0, 1.0),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress || old.color != color;
}

// ---------------------------------------------------------------------------
// Tabs
// ---------------------------------------------------------------------------

/// Glass segmented control with a sunshine pill gliding to the active tab.
class WeatherSegments extends StatelessWidget {
  const WeatherSegments({
    super.key,
    required this.tabs,
    required this.active,
    required this.onChanged,
  });

  final List<String> tabs;
  final int active;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: WeatherPalette.glass(radius: 16, alpha: 0.07),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth / tabs.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 460),
                curve: WeatherMotion.emphasized,
                left: w * active,
                top: 0,
                bottom: 0,
                width: w,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: WeatherPalette.sunGradient,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: WeatherPalette.sun.withValues(alpha: 0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < tabs.length; i++)
                    Expanded(
                      child: WeatherPressable(
                        key: ValueKey('weather-tab-$i'),
                        semanticLabel: tabs[i],
                        onTap: () => onChanged(i),
                        child: Center(
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(end: i == active ? 1 : 0),
                            duration: WeatherMotion.standard,
                            builder: (context, t, _) => Text(
                              tabs[i],
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Color.lerp(
                                  WeatherPalette.textSecondary,
                                  WeatherPalette.base,
                                  t,
                                ),
                              ),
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

// ---------------------------------------------------------------------------
// Hourly card & week row
// ---------------------------------------------------------------------------

class HourCard extends StatelessWidget {
  const HourCard({
    super.key,
    required this.hour,
    required this.selected,
    required this.onTap,
  });

  final HourForecast hour;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? WeatherPalette.base : WeatherPalette.textPrimary;
    return WeatherPressable(
      onTap: onTap,
      semanticLabel:
          '${hour.time}, ${hour.temp} degrees, ${hour.condition.label}',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 420),
        curve: WeatherMotion.emphasized,
        width: 70,
        margin: EdgeInsets.only(
          top: selected ? 0 : 8,
          bottom: selected ? 8 : 0,
        ),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          gradient: selected ? WeatherPalette.sunGradient : null,
          color: selected ? null : Colors.white.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected
                ? Colors.white.withValues(alpha: 0.4)
                : Colors.white.withValues(alpha: 0.1),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: WeatherPalette.sun.withValues(alpha: 0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ]
              : const [],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              hour.time,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: fg.withValues(alpha: 0.75),
              ),
            ),
            weatherImage(hour.condition.asset, size: 38),
            Text(
              '${hour.temp}°',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: fg,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DayRow extends StatelessWidget {
  const DayRow({
    super.key,
    required this.day,
    required this.weekMin,
    required this.weekMax,
    required this.index,
  });

  final DayForecast day;
  final int weekMin;
  final int weekMax;
  final int index;

  @override
  Widget build(BuildContext context) {
    final span = (weekMax - weekMin).toDouble();
    final start = (day.min - weekMin) / span;
    final end = (day.max - weekMin) / span;
    final muted = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: WeatherPalette.textMuted,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            child: Text(
              day.day,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: WeatherPalette.textPrimary,
              ),
            ),
          ),
          weatherImage(day.condition.asset, size: 32),
          SizedBox(
            width: 42,
            child: day.rainChance > 0
                ? Text(
                    '${day.rainChance}%',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: WeatherPalette.rain,
                    ),
                  )
                : null,
          ),
          SizedBox(
            width: 30,
            child: Text(
              '${day.min}°',
              textAlign: TextAlign.right,
              style: muted,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            // Range bar grows out from its centre, staggered per row.
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: Duration(milliseconds: 700 + index * 70),
              curve: WeatherMotion.emphasized,
              builder: (context, grow, _) => LayoutBuilder(
                builder: (context, c) {
                  final full = c.maxWidth;
                  final centre = (start + end) / 2 * full;
                  final width = (end - start) * full * grow;
                  return SizedBox(
                    height: 6,
                    child: Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        Positioned(
                          left: centre - width / 2,
                          width: width,
                          top: 0,
                          bottom: 0,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(3),
                              gradient: LinearGradient(
                                colors: [
                                  Color.lerp(
                                    WeatherPalette.cool,
                                    WeatherPalette.sun,
                                    start,
                                  )!,
                                  Color.lerp(
                                    WeatherPalette.cool,
                                    WeatherPalette.sunDeep,
                                    end,
                                  )!,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 30,
            child: Text(
              '${day.max}°',
              style: muted.copyWith(color: WeatherPalette.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Daylight / sun path
// ---------------------------------------------------------------------------

/// Sunrise → sunset arc. The sun glides along it to the selected hour and
/// becomes a crescent moon once the hour is after sunset.
class SunPathCard extends StatelessWidget {
  const SunPathCard({super.key, required this.hourLabel});

  /// e.g. "9 AM", "11 PM".
  final String hourLabel;

  static const double sunrise = 7 + 14 / 60;
  static const double sunset = 17 + 28 / 60;

  static double hourOf(String label) {
    final parts = label.split(' ');
    var h = int.tryParse(parts.first) ?? 12;
    final pm = parts.length > 1 && parts[1].toUpperCase() == 'PM';
    if (pm && h != 12) h += 12;
    if (!pm && h == 12) h = 0;
    return h.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final hour = hourOf(hourLabel);
    final night = hour < sunrise || hour > sunset;
    final progress = ((hour - sunrise) / (sunset - sunrise)).clamp(0.0, 1.0);
    final caption = TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: WeatherPalette.textSecondary,
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: WeatherPalette.glass(radius: 24, alpha: 0.06),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'DAYLIGHT',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.9,
                  color: WeatherPalette.textMuted,
                ),
              ),
              const Spacer(),
              AnimatedSwitcher(
                duration: WeatherMotion.standard,
                child: Text(
                  night ? 'After sunset' : '10h 14m of light',
                  key: ValueKey(night),
                  style: caption.copyWith(
                    color: night ? WeatherPalette.cool : WeatherPalette.sun,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(
            height: 70,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 900),
              curve: WeatherMotion.emphasized,
              builder: (context, p, _) => TweenAnimationBuilder<double>(
                tween: Tween(end: night ? 1 : 0),
                duration: const Duration(milliseconds: 600),
                builder: (context, n, _) => CustomPaint(
                  size: Size.infinite,
                  painter: _SunPathPainter(progress: p, night: n),
                ),
              ),
            ),
          ),
          Row(
            children: [
              const Icon(
                Icons.wb_twilight_rounded,
                size: 15,
                color: WeatherPalette.sun,
              ),
              const SizedBox(width: 5),
              Text('7:14 AM', style: caption),
              const Spacer(),
              Text('5:28 PM', style: caption),
              const SizedBox(width: 5),
              const Icon(
                Icons.nights_stay_rounded,
                size: 15,
                color: WeatherPalette.cool,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SunPathPainter extends CustomPainter {
  _SunPathPainter({required this.progress, required this.night});

  final double progress;

  /// 0 = sun, 1 = moon (animated cross-fade).
  final double night;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(10, 8, size.width - 20, (size.height - 12) * 2);
    const start = math.pi;
    const sweep = math.pi;

    // Horizon line.
    canvas.drawLine(
      Offset(0, rect.center.dy),
      Offset(size.width, rect.center.dy),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.1)
        ..strokeWidth = 1,
    );

    // Dashed full arc.
    final dash = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.2);
    const dashes = 30;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(
        rect,
        start + sweep * i / dashes,
        sweep / dashes * 0.5,
        false,
        dash,
      );
    }

    // Travelled daylight.
    canvas.drawArc(
      rect,
      start,
      sweep * progress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          colors: [WeatherPalette.sunDeep, WeatherPalette.sun],
        ).createShader(rect),
    );

    final angle = start + sweep * progress;
    final pos = Offset(
      rect.center.dx + math.cos(angle) * rect.width / 2,
      rect.center.dy + math.sin(angle) * rect.height / 2,
    );

    // Sun (fades out at night).
    final sun = 1 - night;
    if (sun > 0) {
      canvas.drawCircle(
        pos,
        14,
        Paint()..color = WeatherPalette.sun.withValues(alpha: 0.22 * sun),
      );
      canvas.drawCircle(
        pos,
        7,
        Paint()..color = WeatherPalette.sun.withValues(alpha: sun),
      );
    }
    // Crescent moon (fades in at night).
    // It rises off the horizon into the sky so it never sits on the labels.
    if (night > 0) {
      final moon = Offset.lerp(
        pos,
        Offset(rect.right - rect.width * 0.16, rect.top + 18),
        Curves.easeOutCubic.transform(night),
      )!;
      canvas.saveLayer(Rect.fromCircle(center: moon, radius: 16), Paint());
      canvas.drawCircle(
        moon,
        13,
        Paint()..color = WeatherPalette.cool.withValues(alpha: 0.18 * night),
      );
      canvas.drawCircle(
        moon,
        7,
        Paint()..color = const Color(0xFFE0E7FF).withValues(alpha: night),
      );
      canvas.drawCircle(
        moon + const Offset(3.5, -2.5),
        6,
        Paint()..blendMode = BlendMode.dstOut,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _SunPathPainter old) =>
      old.progress != progress || old.night != night;
}
