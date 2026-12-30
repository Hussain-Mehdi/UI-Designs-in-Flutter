import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'car_booking.dart';
import 'car_model.dart';
import 'car_style.dart';
import 'car_transitions.dart';

/// Detail page for a car. By default the car drives in from the right
/// (see [DriveIn]) while its giant name slides the other way behind it. When
/// opened from the spotlight card it is already parked and lit up instead.
class CarDetail extends StatefulWidget {
  const CarDetail({super.key, required this.vehicle, this.driveIn = true});

  final Vehicle vehicle;
  final bool driveIn;

  @override
  State<CarDetail> createState() => _CarDetailState();
}

class _CarDetailState extends State<CarDetail> {
  int _trim = 0;
  int _lastPrice = 0;

  Vehicle get v => widget.vehicle;

  int get _price => v.price + Vehicle.trims[_trim].extra;

  @override
  void initState() {
    super.initState();
    _lastPrice = (v.price * 0.6).round();
  }

  void _pickTrim(int i) {
    if (i == _trim) return;
    setState(() {
      _lastPrice = _price;
      _trim = i;
    });
  }

  Future<void> _book() async {
    final drive = await showTestDrive(context, v);
    if (drive != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: CarPalette.raised,
          content: Text(
            'Test drive saved · ${drive.code}',
            style: const TextStyle(color: CarPalette.text),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final top = MediaQuery.paddingOf(context).top;
    final stageHeight = (size.height * 0.36).clamp(240.0, 330.0);

    return Scaffold(
      backgroundColor: CarPalette.night,
      body: Stack(
        children: [
          // Tinted glow behind the car.
          Positioned(
            top: -size.width * 0.3,
            left: -size.width * 0.3,
            right: -size.width * 0.3,
            height: stageHeight + top + size.width * 0.5,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    v.tint.withValues(alpha: 0.45),
                    v.tint.withValues(alpha: 0.08),
                    Colors.transparent,
                  ],
                  stops: const [0, 0.5, 1],
                ),
              ),
            ),
          ),
          ListView(
            key: const ValueKey('car-detail-scroll'),
            padding: EdgeInsets.only(top: top + 64, bottom: 130),
            physics: const BouncingScrollPhysics(),
            children: [
              SizedBox(
                height: stageHeight,
                child: _Stage(vehicle: v, driveIn: widget.driveIn),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _info(context),
              ),
            ],
          ),
          Positioned(
            top: top + 8,
            left: 16,
            right: 16,
            child: Row(
              children: [
                CarCircleButton(
                  key: const ValueKey('car-detail-back'),
                  icon: Icons.arrow_back_rounded,
                  onTap: () => Navigator.of(context).pop(),
                ),
                const Spacer(),
                const Text(
                  carBrand,
                  style: TextStyle(
                    color: CarPalette.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 5,
                  ),
                ),
                const Spacer(),
                ValueListenableBuilder<Set<String>>(
                  valueListenable: CarStore.garage,
                  builder: (context, garage, _) => CarCircleButton(
                    key: const ValueKey('car-garage-toggle'),
                    icon: garage.contains(v.id)
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    active: garage.contains(v.id),
                    onTap: () => CarStore.toggleGarage(v.id),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _BookBar(price: _price, from: _lastPrice, onBook: _book),
          ),
        ],
      ),
    );
  }

  Widget _info(BuildContext context) {
    Duration at(int ms) => Duration(milliseconds: 520 + ms);
    final rangeLabel = v.rangeUnit == 'mi' ? 'Range' : 'Economy';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CarEntrance(
          delay: at(0),
          child: Row(
            children: [
              CarTag(v.kind.toUpperCase(), color: CarPalette.champagne),
              const Spacer(),
              Text(
                '${v.year}',
                style: const TextStyle(color: CarPalette.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        CarEntrance(
          delay: at(60),
          child: Text(
            v.name,
            key: const ValueKey('car-detail-name'),
            style: const TextStyle(
              color: CarPalette.text,
              fontSize: 34,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
            ),
          ),
        ),
        CarEntrance(
          delay: at(110),
          child: Text(
            v.tagline,
            style: const TextStyle(color: CarPalette.muted, fontSize: 15),
          ),
        ),
        const SizedBox(height: 22),
        CarEntrance(
          delay: at(160),
          child: _TrimPicker(selected: _trim, onPick: _pickTrim),
        ),
        const SizedBox(height: 22),
        CarEntrance(
          delay: at(220),
          child: Row(
            children: [
              Expanded(
                child: _Gauge(
                  key: const ValueKey('car-gauge-power'),
                  label: 'Power',
                  unit: 'hp',
                  value: v.horsepower + _trim * 15.0,
                  fraction: (v.horsepower + _trim * 15) / 1100,
                  decimals: 0,
                  delay: at(260),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Gauge(
                  key: const ValueKey('car-gauge-sprint'),
                  label: '0–60 mph',
                  unit: 's',
                  value: math.max(1.9, v.zeroToSixty - _trim * 0.2),
                  fraction: (10 - v.zeroToSixty + _trim * 0.2) / 8.5,
                  decimals: 1,
                  delay: at(330),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Gauge(
                  key: const ValueKey('car-gauge-range'),
                  label: rangeLabel,
                  unit: v.rangeUnit,
                  value: v.range.toDouble(),
                  fraction: v.rangeUnit == 'mi' ? v.range / 450 : v.range / 50,
                  decimals: 0,
                  delay: at(400),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        CarEntrance(
          delay: at(440),
          child: const CarSectionHeader(title: 'Overview'),
        ),
        const SizedBox(height: 8),
        CarEntrance(
          delay: at(480),
          child: Text(
            v.about,
            style: const TextStyle(
              color: CarPalette.muted,
              fontSize: 14,
              height: 1.55,
            ),
          ),
        ),
        const SizedBox(height: 16),
        CarEntrance(
          delay: at(520),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Fact(icon: Icons.event_seat_outlined, text: '${v.seats} seats'),
              _Fact(icon: Icons.settings_input_component, text: v.drivetrain),
              for (final f in v.features)
                _Fact(icon: Icons.check_rounded, text: f),
            ],
          ),
        ),
      ],
    );
  }
}

/// The car, its floor shadow and the giant outlined name behind it.
class _Stage extends StatelessWidget {
  const _Stage({required this.vehicle, required this.driveIn});

  final Vehicle vehicle;
  final bool driveIn;

  @override
  Widget build(BuildContext context) {
    final animation = ModalRoute.of(context)?.animation;
    final reduced = CarMotion.reduced(context);
    return Stack(
      alignment: Alignment.center,
      children: [
        // Giant name drifts left-to-right as the car drives in the other way.
        Positioned.fill(
          child: AnimatedBuilder(
            animation: animation ?? kAlwaysCompleteAnimation,
            builder: (context, child) {
              final t = reduced
                  ? 1.0
                  : Curves.easeOutCubic.transform(
                      (animation?.value ?? 1).clamp(0.0, 1.0),
                    );
              return Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset(-80 * (1 - t), 0),
                  child: child,
                ),
              );
            },
            child: FittedBox(
              fit: BoxFit.fitWidth,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  vehicle.name.toUpperCase(),
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 120,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 4,
                    foreground: Paint()
                      ..style = PaintingStyle.stroke
                      ..strokeWidth = 1.2
                      ..color = const Color(0x40FFFFFF),
                  ),
                ),
              ),
            ),
          ),
        ),
        // Floor shadow firms up as the car arrives.
        Positioned(
          left: 24,
          right: 24,
          bottom: 12,
          height: 30,
          child: AnimatedBuilder(
            animation: animation ?? kAlwaysCompleteAnimation,
            builder: (context, _) {
              final t = reduced
                  ? 1.0
                  : const Interval(0.55, 1).transform(animation?.value ?? 1);
              return Opacity(
                opacity: t,
                child: const CarFloorGlow(color: Color(0xB3000000)),
              );
            },
          ),
        ),
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 26),
            child: driveIn
                ? DriveIn(
                    streakColor: Color.lerp(vehicle.tint, Colors.white, 0.4),
                    child: carImage(
                      vehicle.image,
                      alignment: Alignment.bottomCenter,
                    ),
                  )
                : carImage(vehicle.image, alignment: Alignment.bottomCenter),
          ),
        ),
      ],
    );
  }
}

/// Segmented trim control with a sliding highlight.
class _TrimPicker extends StatelessWidget {
  const _TrimPicker({required this.selected, required this.onPick});

  final int selected;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final trims = Vehicle.trims;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 46,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: CarPalette.surface,
            borderRadius: BorderRadius.circular(23),
            border: Border.all(color: CarPalette.line),
          ),
          child: LayoutBuilder(
            builder: (context, box) {
              final w = box.maxWidth / trims.length;
              return Stack(
                children: [
                  AnimatedPositioned(
                    duration: CarMotion.of(context, CarMotion.medium),
                    curve: CarMotion.emphasized,
                    left: w * selected,
                    top: 0,
                    bottom: 0,
                    width: w,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: CarPalette.ionGradient,
                        borderRadius: BorderRadius.circular(19),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < trims.length; i++)
                        Expanded(
                          child: GestureDetector(
                            key: ValueKey('car-trim-$i'),
                            behavior: HitTestBehavior.opaque,
                            onTap: () => onPick(i),
                            child: Center(
                              child: AnimatedDefaultTextStyle(
                                duration: CarMotion.of(
                                  context,
                                  CarMotion.quick,
                                ),
                                style: TextStyle(
                                  color: i == selected
                                      ? Colors.white
                                      : CarPalette.muted,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                                child: Text(trims[i].name),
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
        ),
        const SizedBox(height: 8),
        AnimatedSwitcher(
          duration: CarMotion.of(context, CarMotion.quick),
          child: Text(
            trims[selected].note,
            key: ValueKey(selected),
            style: const TextStyle(color: CarPalette.faint, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

/// Arc gauge whose sweep and number animate to the current value.
class _Gauge extends StatefulWidget {
  const _Gauge({
    super.key,
    required this.label,
    required this.unit,
    required this.value,
    required this.fraction,
    required this.decimals,
    required this.delay,
  });

  final String label;
  final String unit;
  final double value;
  final double fraction;
  final int decimals;
  final Duration delay;

  @override
  State<_Gauge> createState() => _GaugeState();
}

class _GaugeState extends State<_Gauge> {
  bool _armed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_armed) return;
    if (CarMotion.reduced(context)) {
      _armed = true;
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) setState(() => _armed = true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final target = _armed ? widget.fraction.clamp(0.04, 1.0) : 0.0;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 14, 8, 12),
      decoration: BoxDecoration(
        color: CarPalette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: CarPalette.line),
      ),
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 1.25,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: target),
              duration: CarMotion.of(
                context,
                const Duration(milliseconds: 1200),
              ),
              curve: Curves.easeOutCubic,
              builder: (context, f, _) => CustomPaint(
                painter: _GaugePainter(f),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          TweenAnimationBuilder<double>(
                            tween: Tween(end: _armed ? widget.value : 0),
                            duration: CarMotion.of(
                              context,
                              const Duration(milliseconds: 1200),
                            ),
                            curve: Curves.easeOutCubic,
                            builder: (context, n, _) => Text(
                              n.toStringAsFixed(widget.decimals),
                              style: const TextStyle(
                                color: CarPalette.text,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            widget.unit,
                            style: const TextStyle(
                              color: CarPalette.muted,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: CarPalette.muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter(this.fraction);

  final double fraction;

  static const double _start = math.pi * 0.75;
  static const double _sweep = math.pi * 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.min(size.width, size.height * 1.2) / 2 - 4;
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height * 0.58),
      radius: r,
    );
    canvas.drawArc(
      rect,
      _start,
      _sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = CarPalette.line,
    );
    if (fraction <= 0) return;
    final sweep = _sweep * fraction;
    canvas.drawArc(
      rect,
      _start,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..shader = const SweepGradient(
          startAngle: _start,
          endAngle: _start + _sweep,
          colors: [Color(0xFF2466F0), Color(0xFF5CB0FF), CarPalette.champagne],
          transform: GradientRotation(0),
        ).createShader(rect),
    );
    // Glowing tip.
    final a = _start + sweep;
    final tip = rect.center + Offset(math.cos(a), math.sin(a)) * r;
    canvas.drawCircle(
      tip,
      5,
      Paint()
        ..color = CarPalette.ion.withValues(alpha: 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(tip, 3, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.fraction != fraction;
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: CarPalette.surface,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: CarPalette.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: CarPalette.ion),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: CarPalette.text, fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookBar extends StatelessWidget {
  const _BookBar({
    required this.price,
    required this.from,
    required this.onBook,
  });

  final int price;
  final int from;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return CarEntrance(
      delay: const Duration(milliseconds: 700),
      offset: const Offset(0, 60),
      child: Container(
        padding: EdgeInsets.fromLTRB(20, 14, 20, math.max(bottom, 16)),
        decoration: const BoxDecoration(
          color: CarPalette.stage,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          border: Border(top: BorderSide(color: CarPalette.line)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Starting at',
                    style: TextStyle(color: CarPalette.muted, fontSize: 12),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: CarCountUp(
                      key: const ValueKey('car-price'),
                      from: from.toDouble(),
                      value: price.toDouble(),
                      duration: const Duration(milliseconds: 700),
                      format: formatMoney,
                      style: const TextStyle(
                        color: CarPalette.champagne,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            CarPressable(
              key: const ValueKey('car-book'),
              onTap: onBook,
              child: Container(
                height: 54,
                padding: const EdgeInsets.symmetric(horizontal: 22),
                decoration: BoxDecoration(
                  gradient: CarPalette.ionGradient,
                  borderRadius: BorderRadius.circular(27),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x663D9BFF),
                      blurRadius: 22,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Test drive',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward_rounded, color: Colors.white),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
