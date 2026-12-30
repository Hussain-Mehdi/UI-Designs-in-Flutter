import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'adventure_style.dart';
import 'model.dart';

class TrailSectionHeader extends StatelessWidget {
  const TrailSectionHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: TrailPalette.ink,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class TrailRatingPill extends StatelessWidget {
  const TrailRatingPill({super.key, required this.rating, this.glass = true});

  final double rating;
  final bool glass;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        color: glass
            ? Colors.black.withValues(alpha: 0.3)
            : TrailPalette.sunsetSoft,
        border: glass
            ? Border.all(color: Colors.white.withValues(alpha: 0.22))
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 15, color: TrailPalette.star),
          const SizedBox(width: 4),
          Text(
            rating.toStringAsFixed(1),
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: glass ? Colors.white : TrailPalette.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class TrailLevelChip extends StatelessWidget {
  const TrailLevelChip({super.key, required this.level, this.onDark = false});

  final TrailLevel level;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        color: onDark
            ? level.color.withValues(alpha: 0.9)
            : level.color.withValues(alpha: 0.14),
      ),
      child: Text(
        level.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
          color: onDark ? Colors.white : level.color,
        ),
      ),
    );
  }
}

class TrailEmptyState extends StatelessWidget {
  const TrailEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    this.onAction,
    this.actionKey,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? action;
  final VoidCallback? onAction;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: TrailMotion.of(
              context,
              const Duration(milliseconds: 700),
            ),
            curve: TrailMotion.pop,
            builder: (context, t, child) =>
                Transform.scale(scale: 0.6 + 0.4 * t, child: child),
            child: Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: TrailPalette.mist,
              ),
              child: Icon(icon, size: 38, color: TrailPalette.pine),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: TrailPalette.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.45,
              color: TrailPalette.muted,
            ),
          ),
          if (action != null) ...[
            const SizedBox(height: 20),
            TrailPressable(
              key: actionKey,
              onTap: onAction,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  color: TrailPalette.ink,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  action!,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Boarding-pass style card for a confirmed trip.
class TrailTicket extends StatelessWidget {
  const TrailTicket({super.key, required this.booking, this.compact = false});

  final TrailBooking booking;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final d = booking.destination;
    return ClipPath(
      clipper: const _TicketClipper(notchY: 132),
      child: Container(
        color: TrailPalette.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 122,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  trailImage(d.image, alignment: d.imageAlignment),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x11000000), Color(0xB3000000)],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    top: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: TrailPalette.success,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_rounded,
                            size: 13,
                            color: Colors.white,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Confirmed',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 14,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          d.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${d.trail} \u00b7 ${d.region}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const _Perforation(),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
              child: Row(
                children: [
                  _TicketField(
                    label: 'Date',
                    value: formatTripDate(booking.date),
                  ),
                  _TicketField(label: 'Guests', value: '${booking.guests}'),
                  _TicketField(
                    label: 'Code',
                    value: booking.code,
                    alignEnd: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TicketField extends StatelessWidget {
  const _TicketField({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: alignEnd
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 10,
              letterSpacing: 1,
              fontWeight: FontWeight.w700,
              color: TrailPalette.muted,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: TrailPalette.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Perforation extends StatelessWidget {
  const _Perforation();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 1,
      child: LayoutBuilder(
        builder: (context, c) {
          final count = (c.maxWidth / 10).floor();
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < count; i++)
                Container(width: 5, height: 1, color: TrailPalette.line),
            ],
          );
        },
      ),
    );
  }
}

class _TicketClipper extends CustomClipper<Path> {
  const _TicketClipper({required this.notchY});

  final double notchY;

  @override
  Path getClip(Size size) {
    const r = 22.0;
    const notch = 10.0;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(r)),
      );
    final cut = Path()
      ..addOval(Rect.fromCircle(center: Offset(0, notchY), radius: notch))
      ..addOval(
        Rect.fromCircle(center: Offset(size.width, notchY), radius: notch),
      );
    return Path.combine(PathOperation.difference, path, cut);
  }

  @override
  bool shouldReclip(_TicketClipper old) => old.notchY != notchY;
}

/// Trail elevation profile. The line draws itself in, then the user can
/// scrub along it to read the elevation at any point.
class ElevationChart extends StatefulWidget {
  const ElevationChart({super.key, required this.destination});

  final Destination destination;

  @override
  State<ElevationChart> createState() => _ElevationChartState();
}

class _ElevationChartState extends State<ElevationChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  double? _scrub;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (TrailMotion.reduced(context)) {
      _c.value = 1;
    } else if (!_c.isAnimating && _c.value == 0) {
      Future.delayed(const Duration(milliseconds: 620), () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _update(Offset local, double width) {
    setState(() => _scrub = (local.dx / width).clamp(0.0, 1.0));
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.destination;
    final at = _scrub == null ? null : sampleProfile(d.profile, _scrub!);
    final feet = at == null ? null : (d.trailheadFt + d.gainFt * at).round();
    final miles = _scrub == null ? null : d.distanceMi * _scrub!;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      decoration: BoxDecoration(
        color: TrailPalette.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: TrailPalette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Elevation profile',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: TrailPalette.ink,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: AnimatedSwitcher(
                      duration: TrailMotion.of(context, TrailMotion.quick),
                      child: Text(
                        feet == null
                            ? '+${formatFeet(d.gainFt)} ft gain'
                            : '${formatFeet(feet)} ft \u00b7 mi ${miles!.toStringAsFixed(1)}',
                        key: ValueKey(feet == null ? 'gain' : 'scrub'),
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: feet == null
                              ? TrailPalette.muted
                              : TrailPalette.sunset,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, c) => GestureDetector(
              key: const ValueKey('trail-elevation'),
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: (e) =>
                  _update(e.localPosition, c.maxWidth),
              onHorizontalDragUpdate: (e) =>
                  _update(e.localPosition, c.maxWidth),
              onHorizontalDragEnd: (_) => setState(() => _scrub = null),
              onTapDown: (e) => _update(e.localPosition, c.maxWidth),
              onTapUp: (_) => setState(() => _scrub = null),
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) => CustomPaint(
                  size: Size(c.maxWidth, 112),
                  painter: _ElevationPainter(
                    profile: d.profile,
                    progress: Curves.easeInOutCubic.transform(_c.value),
                    scrub: _scrub,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Flexible(
                child: Text(
                  'Trailhead ${formatFeet(d.trailheadFt)} ft',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: TrailPalette.muted,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Spacer(),
              Flexible(
                child: Text(
                  '${d.distanceMi % 1 == 0 ? d.distanceMi.toInt() : d.distanceMi} mi round trip',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: TrailPalette.muted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Smoothly interpolates the profile at x in 0..1.
double sampleProfile(List<double> p, double x) {
  final f = x * (p.length - 1);
  final i = f.floor().clamp(0, p.length - 2);
  final t = f - i;
  final s = t * t * (3 - 2 * t);
  return p[i] + (p[i + 1] - p[i]) * s;
}

class _ElevationPainter extends CustomPainter {
  _ElevationPainter({
    required this.profile,
    required this.progress,
    required this.scrub,
  });

  final List<double> profile;
  final double progress;
  final double? scrub;

  Offset _point(double x, Size size) {
    final y = sampleProfile(profile, x);
    return Offset(x * size.width, size.height - 8 - y * (size.height - 22));
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Grid lines.
    final grid = Paint()
      ..color = TrailPalette.line
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = 8 + i * (size.height - 16) / 3;
      for (var x = 0.0; x < size.width; x += 8) {
        canvas.drawLine(Offset(x, y), Offset(x + 3, y), grid);
      }
    }
    if (progress <= 0) return;

    const steps = 90;
    final end = (steps * progress).ceil();
    final line = Path();
    for (var i = 0; i <= end; i++) {
      final x = math.min(i / steps, progress);
      final p = _point(x, size);
      if (i == 0) {
        line.moveTo(p.dx, p.dy);
      } else {
        line.lineTo(p.dx, p.dy);
      }
    }
    final tip = _point(progress, size);
    final fill = Path.from(line)
      ..lineTo(tip.dx, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            TrailPalette.sunset.withValues(alpha: 0.32),
            TrailPalette.sunset.withValues(alpha: 0),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..shader = const LinearGradient(
          colors: [TrailPalette.teal, TrailPalette.sunset],
        ).createShader(Offset.zero & size),
    );

    // Summit flag at the high point once the line has passed it.
    var peakX = 0.0;
    var peak = -1.0;
    for (var i = 0; i < profile.length; i++) {
      if (profile[i] > peak) {
        peak = profile[i];
        peakX = i / (profile.length - 1);
      }
    }
    if (progress >= peakX) {
      final p = _point(peakX, size);
      final pole = Paint()
        ..color = TrailPalette.ink
        ..strokeWidth = 1.6;
      canvas.drawLine(p, p - const Offset(0, 16), pole);
      canvas.drawPath(
        Path()
          ..moveTo(p.dx, p.dy - 16)
          ..lineTo(p.dx + 10, p.dy - 12.5)
          ..lineTo(p.dx, p.dy - 9)
          ..close(),
        Paint()..color = TrailPalette.sunset,
      );
    }

    final s = scrub;
    if (s != null) {
      final p = _point(s, size);
      canvas.drawLine(
        Offset(p.dx, 0),
        Offset(p.dx, size.height),
        Paint()
          ..color = TrailPalette.ink.withValues(alpha: 0.25)
          ..strokeWidth = 1.2,
      );
      canvas.drawCircle(
        p,
        9,
        Paint()..color = TrailPalette.sunset.withValues(alpha: 0.2),
      );
      canvas.drawCircle(p, 5.5, Paint()..color = Colors.white);
      canvas.drawCircle(
        p,
        5.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = TrailPalette.sunset,
      );
    } else if (progress < 1) {
      canvas.drawCircle(tip, 5, Paint()..color = TrailPalette.sunset);
      canvas.drawCircle(
        tip,
        9,
        Paint()..color = TrailPalette.sunset.withValues(alpha: 0.22),
      );
    }
  }

  @override
  bool shouldRepaint(_ElevationPainter old) =>
      old.progress != progress || old.scrub != scrub;
}
