import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'adventure_style.dart';
import 'adventure_widgets.dart';
import 'model.dart';

/// Returns true when the traveler taps "View my trips" after booking.
Future<bool?> showTrailBooking(
  BuildContext context,
  Destination destination,
  DateTime date,
) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => _BookingSheet(destination: destination, date: date),
  );
}

enum _Stage { form, processing, done }

class _BookingSheet extends StatefulWidget {
  const _BookingSheet({required this.destination, required this.date});

  final Destination destination;
  final DateTime date;

  @override
  State<_BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends State<_BookingSheet> {
  int _guests = 2;
  bool _gear = false;
  int _lastTotal = 0;
  bool _guestsUp = true;
  _Stage _stage = _Stage.form;
  TrailBooking? _booking;

  Destination get d => widget.destination;
  int get _total => TrailStore.totalFor(d, _guests, _gear);

  @override
  void initState() {
    super.initState();
    _lastTotal = _total;
  }

  void _change(VoidCallback f) {
    final before = _total;
    setState(() {
      f();
      _lastTotal = before;
    });
  }

  Future<void> _confirm() async {
    if (_stage != _Stage.form) return;
    setState(() => _stage = _Stage.processing);
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    final booking = TrailStore.book(d, widget.date, _guests, _gear);
    setState(() {
      _booking = booking;
      _stage = _Stage.done;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      decoration: const BoxDecoration(
        color: TrailPalette.paper,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      padding: EdgeInsets.fromLTRB(20, 10, 20, (bottom > 0 ? bottom : 16) + 4),
      child: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: TrailPalette.line,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(height: 14),
            AnimatedSize(
              duration: TrailMotion.size(context, TrailMotion.slow),
              curve: TrailMotion.emphasized,
              alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
                duration: TrailMotion.of(context, TrailMotion.medium),
                switchInCurve: const Interval(0.35, 1, curve: Curves.easeOut),
                switchOutCurve: const Interval(0.5, 1),
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.topCenter,
                  children: [...previous, ?current],
                ),
                child: _stage == _Stage.done
                    ? _SuccessView(
                        key: const ValueKey('done'),
                        booking: _booking!,
                      )
                    : _form(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _form(BuildContext context) {
    return Column(
      key: const ValueKey('form'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Confirm your trip',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: TrailPalette.ink,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: TrailPalette.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: TrailPalette.line),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 62,
                  height: 62,
                  child: trailImage(d.image, alignment: d.imageAlignment),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      d.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: TrailPalette.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      d.trail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: TrailPalette.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: TrailPalette.sunsetSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  formatTripDate(widget.date),
                  key: const ValueKey('trail-booking-date'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: TrailPalette.sunset,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _row(
          icon: Icons.group_outlined,
          title: 'Guests',
          subtitle: 'Max 8 per group',
          trailing: _Stepper(
            value: _guests,
            up: _guestsUp,
            onMinus: _guests > 1
                ? () => _change(() {
                    _guests--;
                    _guestsUp = false;
                  })
                : null,
            onPlus: _guests < 8
                ? () => _change(() {
                    _guests++;
                    _guestsUp = true;
                  })
                : null,
          ),
        ),
        const SizedBox(height: 12),
        _row(
          icon: Icons.backpack_outlined,
          title: 'Gear rental',
          subtitle: '+\$${TrailStore.gearPerGuest} per guest',
          trailing: _Toggle(
            key: const ValueKey('trail-gear'),
            on: _gear,
            onTap: () => _change(() => _gear = !_gear),
          ),
        ),
        const SizedBox(height: 18),
        Container(height: 1, color: TrailPalette.line),
        const SizedBox(height: 14),
        _line(
          '\$${d.price} \u00d7 $_guests ${_guests == 1 ? 'guest' : 'guests'}',
          '\$${d.price * _guests}',
        ),
        AnimatedSize(
          duration: TrailMotion.size(context, TrailMotion.medium),
          curve: TrailMotion.emphasized,
          child: _gear
              ? Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: _line(
                    'Gear rental \u00d7 $_guests',
                    '\$${TrailStore.gearPerGuest * _guests}',
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Total',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: TrailPalette.ink,
                ),
              ),
            ),
            TrailCountUp(
              key: const ValueKey('trail-total'),
              from: _lastTotal.toDouble(),
              value: _total.toDouble(),
              duration: const Duration(milliseconds: 520),
              format: (v) => '\$${v.round()}',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: TrailPalette.ink,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _ConfirmButton(
          processing: _stage == _Stage.processing,
          onTap: _confirm,
        ),
      ],
    );
  }

  Widget _row({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: TrailPalette.mist,
          ),
          child: Icon(icon, size: 20, color: TrailPalette.pine),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: TrailPalette.ink,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: TrailPalette.muted,
                ),
              ),
            ],
          ),
        ),
        trailing,
      ],
    );
  }

  Widget _line(String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 13.5, color: TrailPalette.muted),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: TrailPalette.ink,
          ),
        ),
      ],
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.value,
    required this.up,
    required this.onMinus,
    required this.onPlus,
  });

  final int value;
  final bool up;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) {
    Widget button(IconData icon, VoidCallback? onTap, String key) {
      return TrailPressable(
        key: ValueKey(key),
        onTap: onTap,
        scale: 0.86,
        child: AnimatedOpacity(
          opacity: onTap == null ? 0.35 : 1,
          duration: TrailMotion.of(context, TrailMotion.quick),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: TrailPalette.surface,
              border: Border.all(color: TrailPalette.line),
            ),
            child: Icon(icon, size: 18, color: TrailPalette.ink),
          ),
        ),
      );
    }

    return Row(
      children: [
        button(Icons.remove_rounded, onMinus, 'trail-guests-minus'),
        SizedBox(
          width: 38,
          height: 30,
          child: ClipRect(
            child: AnimatedSwitcher(
              duration: TrailMotion.of(
                context,
                const Duration(milliseconds: 280),
              ),
              transitionBuilder: (child, a) {
                final incoming = child.key == ValueKey(value);
                final dir = up ? 1.0 : -1.0;
                return SlideTransition(
                  position:
                      Tween(
                        begin: Offset(0, (incoming ? 1 : -1) * dir),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(parent: a, curve: Curves.easeOutCubic),
                      ),
                  child: FadeTransition(opacity: a, child: child),
                );
              },
              child: Center(
                key: ValueKey(value),
                child: Text(
                  '$value',
                  key: const ValueKey('trail-guests'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: TrailPalette.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
        button(Icons.add_rounded, onPlus, 'trail-guests-plus'),
      ],
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({super.key, required this.on, required this.onTap});

  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final duration = TrailMotion.of(context, const Duration(milliseconds: 300));
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: duration,
        curve: TrailMotion.emphasized,
        width: 52,
        height: 30,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: on ? TrailPalette.pine : TrailPalette.line,
          borderRadius: BorderRadius.circular(99),
        ),
        child: AnimatedAlign(
          duration: duration,
          curve: TrailMotion.pop,
          alignment: on ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: AnimatedSwitcher(
              duration: duration,
              child: on
                  ? const Icon(
                      Icons.check_rounded,
                      key: ValueKey('on'),
                      size: 15,
                      color: TrailPalette.pine,
                    )
                  : const SizedBox.shrink(key: ValueKey('off')),
            ),
          ),
        ),
      ),
    );
  }
}

/// Full-width pill that shrinks into a spinning circle while the booking
/// goes through.
class _ConfirmButton extends StatelessWidget {
  const _ConfirmButton({required this.processing, required this.onTap});

  final bool processing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final duration = TrailMotion.of(context, const Duration(milliseconds: 480));
    return LayoutBuilder(
      builder: (context, c) => Center(
        child: TrailPressable(
          key: const ValueKey('trail-confirm'),
          onTap: processing ? null : onTap,
          child: AnimatedContainer(
            duration: duration,
            curve: TrailMotion.emphasized,
            width: processing ? 58 : c.maxWidth,
            height: 58,
            decoration: BoxDecoration(
              gradient: TrailPalette.sunsetGradient,
              borderRadius: BorderRadius.circular(99),
              boxShadow: [
                BoxShadow(
                  color: TrailPalette.sunset.withValues(alpha: 0.38),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: AnimatedSwitcher(
              duration: TrailMotion.of(context, TrailMotion.quick),
              child: processing
                  ? const Padding(
                      key: ValueKey('spin'),
                      padding: EdgeInsets.all(17),
                      child: CircularProgressIndicator(
                        strokeWidth: 2.6,
                        color: Colors.white,
                      ),
                    )
                  : const FittedBox(
                      key: ValueKey('label'),
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.lock_outline_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Confirm booking',
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SuccessView extends StatefulWidget {
  const _SuccessView({super.key, required this.booking});

  final TrailBooking booking;

  @override
  State<_SuccessView> createState() => _SuccessViewState();
}

class _SuccessViewState extends State<_SuccessView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (TrailMotion.reduced(context)) {
      _c.value = 1;
    } else if (_c.value == 0) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.booking;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 112,
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) => CustomPaint(
              painter: _CelebrationPainter(_c.value),
              child: Center(
                child: Transform.scale(
                  scale: TrailMotion.pop.transform(
                    (_c.value / 0.35).clamp(0.0, 1.0),
                  ),
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: TrailPalette.success,
                      boxShadow: [
                        BoxShadow(
                          color: TrailPalette.success.withValues(alpha: 0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: CustomPaint(
                      painter: _CheckPainter(
                        ((_c.value - 0.2) / 0.3).clamp(0.0, 1.0),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        TrailEntrance(
          delay: const Duration(milliseconds: 260),
          offset: const Offset(0, 12),
          child: Text(
            'You\u2019re going to ${b.destination.name}!',
            key: const ValueKey('trail-success-title'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              color: TrailPalette.ink,
            ),
          ),
        ),
        const SizedBox(height: 6),
        TrailEntrance(
          delay: const Duration(milliseconds: 340),
          offset: const Offset(0, 12),
          child: Text(
            'Your guide will meet you at the trailhead at 6:30 AM.\n'
            'Total paid \$${b.total}.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.45,
              color: TrailPalette.muted,
            ),
          ),
        ),
        const SizedBox(height: 18),
        TrailEntrance(
          delay: const Duration(milliseconds: 420),
          offset: const Offset(0, 70),
          duration: const Duration(milliseconds: 760),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: TrailPalette.ink.withValues(alpha: 0.1),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: TrailTicket(booking: b),
          ),
        ),
        const SizedBox(height: 20),
        TrailEntrance(
          delay: const Duration(milliseconds: 560),
          child: Row(
            children: [
              Expanded(
                child: TrailPressable(
                  key: const ValueKey('trail-done'),
                  onTap: () => Navigator.of(context).pop(false),
                  child: Container(
                    height: 54,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: TrailPalette.surface,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: TrailPalette.line),
                    ),
                    child: const Text(
                      'Done',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: TrailPalette.ink,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: TrailPressable(
                  key: const ValueKey('trail-view-trips'),
                  onTap: () => Navigator.of(context).pop(true),
                  child: Container(
                    height: 54,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: TrailPalette.ink,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: const Text(
                      'View my trips',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final w = size.width;
    final path = Path()
      ..moveTo(w * 0.3, w * 0.52)
      ..lineTo(w * 0.44, w * 0.65)
      ..lineTo(w * 0.71, w * 0.37);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * Curves.easeOut.transform(t)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.t != t;
}

/// Expanding ring plus confetti thrown out from the check, falling under a
/// little gravity.
class _CelebrationPainter extends CustomPainter {
  _CelebrationPainter(this.t);

  final double t;

  static const _colors = [
    TrailPalette.sunset,
    TrailPalette.star,
    TrailPalette.teal,
    TrailPalette.success,
    Color(0xFFE85D75),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final ringT = ((t - 0.15) / 0.45).clamp(0.0, 1.0);
    if (ringT > 0 && ringT < 1) {
      canvas.drawCircle(
        c,
        36 + 34 * Curves.easeOut.transform(ringT),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3 * (1 - ringT)
          ..color = TrailPalette.success.withValues(alpha: 0.5 * (1 - ringT)),
      );
    }

    final p = ((t - 0.18) / 0.82).clamp(0.0, 1.0);
    if (p <= 0 || p >= 1) return;
    final rnd = math.Random(7);
    for (var i = 0; i < 26; i++) {
      final angle = -math.pi / 2 + (rnd.nextDouble() - 0.5) * math.pi * 1.9;
      final speed = 70 + rnd.nextDouble() * 90;
      final e = Curves.easeOutCubic.transform(p);
      final pos =
          c +
          Offset(math.cos(angle), math.sin(angle)) * speed * e +
          Offset(0, 60 * p * p);
      final fade = (1 - p).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = _colors[i % _colors.length].withValues(alpha: fade);
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(angle + p * 6 * (i.isEven ? 1 : -1));
      if (i % 3 == 0) {
        canvas.drawCircle(Offset.zero, 3, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-4, -2, 8, 4),
            const Radius.circular(1.5),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_CelebrationPainter old) => old.t != t;
}
