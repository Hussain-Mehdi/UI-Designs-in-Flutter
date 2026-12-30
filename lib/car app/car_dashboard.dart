import 'package:flutter/material.dart';

import 'car_detail.dart';
import 'car_model.dart';
import 'car_style.dart';
import 'car_transitions.dart';

/// Showroom home: category filter, a spotlight card with the category's top
/// pick, and the lineup.
class CarDashboard extends StatefulWidget {
  const CarDashboard({super.key});

  @override
  State<CarDashboard> createState() => _CarDashboardState();
}

class _CarDashboardState extends State<CarDashboard> {
  CarCategory _category = CarCategory.all;

  List<Vehicle> get _cars => lineup.where((v) => v.matches(_category)).toList();

  /// The spotlight card opens the car already parked under the lights.
  void _openSpotlight(Vehicle v) {
    Navigator.of(context)
        .push(carSpotlightRoute<void>(CarDetail(vehicle: v, driveIn: false)));
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final cars = _cars;
    return Scaffold(
      backgroundColor: CarPalette.night,
      body: CustomScrollView(
        key: const ValueKey('car-home-scroll'),
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20, top + 12, 20, 0),
            sliver: SliverList.list(
              children: [
                const CarEntrance(child: _Greeting()),
                const SizedBox(height: 22),
                const CarEntrance(
                  delay: Duration(milliseconds: 80),
                  child: _Headline(),
                ),
                const SizedBox(height: 20),
                CarEntrance(
                  delay: const Duration(milliseconds: 160),
                  child: _CategoryBar(
                    selected: _category,
                    onPick: (c) => setState(() => _category = c),
                  ),
                ),
                const SizedBox(height: 20),
                CarEntrance(
                  delay: const Duration(milliseconds: 240),
                  child: _SpotlightCard(
                    vehicle: spotlightFor(_category),
                    onOpen: _openSpotlight,
                  ),
                ),
                const SizedBox(height: 26),
                CarSectionHeader(
                  title: 'The lineup',
                  trailing: AnimatedSwitcher(
                    duration: CarMotion.of(context, CarMotion.quick),
                    child: Text(
                      '${cars.length} ${cars.length == 1 ? 'model' : 'models'}',
                      key: ValueKey(cars.length),
                      style: const TextStyle(color: CarPalette.muted),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
            sliver: SliverList.builder(
              itemCount: cars.length,
              itemBuilder: (context, i) => CarEntrance(
                // Re-key per category so the list re-staggers on change.
                key: ValueKey('${_category.name}-${cars[i].id}'),
                delay: Duration(milliseconds: 80 * i + 120),
                offset: const Offset(60, 0),
                child: _LineupCard(vehicle: cars[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(2),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: CarPalette.ionGradient,
          ),
          child: const CircleAvatar(
            radius: 22,
            backgroundImage: carAvatar,
            backgroundColor: CarPalette.surface,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good evening',
                style: TextStyle(color: CarPalette.muted, fontSize: 12.5),
              ),
              SizedBox(height: 2),
              Text(
                CarStore.driverName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: CarPalette.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        ValueListenableBuilder<Set<String>>(
          valueListenable: CarStore.garage,
          builder: (context, garage, _) => Stack(
            clipBehavior: Clip.none,
            children: [
              CarCircleButton(
                key: const ValueKey('car-garage'),
                icon: Icons.garage_outlined,
                onTap: () {
                  final names = garage.map((id) => vehicleById(id).name);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: CarPalette.raised,
                      content: Text(
                        garage.isEmpty
                            ? 'Your garage is empty'
                            : 'In your garage: ${names.join(', ')}',
                        style: const TextStyle(color: CarPalette.text),
                      ),
                    ),
                  );
                },
              ),
              Positioned(
                right: -2,
                top: -2,
                child: AnimatedSwitcher(
                  duration: CarMotion.of(context, CarMotion.medium),
                  transitionBuilder: (child, a) => ScaleTransition(
                    scale: CurvedAnimation(parent: a, curve: CarMotion.pop),
                    child: child,
                  ),
                  child: garage.isEmpty
                      ? const SizedBox.shrink()
                      : Container(
                          key: ValueKey(garage.length),
                          width: 18,
                          height: 18,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: CarPalette.champagne,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${garage.length}',
                            key: const ValueKey('car-garage-count'),
                            style: const TextStyle(
                              color: CarPalette.night,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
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

class _Headline extends StatelessWidget {
  const _Headline();

  @override
  Widget build(BuildContext context) {
    return const Text.rich(
      TextSpan(
        children: [
          TextSpan(text: 'Find your\nnext '),
          TextSpan(
            text: 'drive.',
            style: TextStyle(color: CarPalette.ion),
          ),
        ],
      ),
      style: TextStyle(
        color: CarPalette.text,
        fontSize: 34,
        height: 1.1,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({required this.selected, required this.onPick});

  final CarCategory selected;
  final ValueChanged<CarCategory> onPick;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        key: const ValueKey('car-categories'),
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: CarCategory.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final c = CarCategory.values[i];
          final on = c == selected;
          return CarPressable(
            key: ValueKey('car-cat-${c.name}'),
            onTap: () => onPick(c),
            child: AnimatedContainer(
              duration: CarMotion.of(context, CarMotion.medium),
              curve: CarMotion.emphasized,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                gradient: on ? CarPalette.ionGradient : null,
                color: on ? null : CarPalette.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: on ? Colors.transparent : CarPalette.line,
                ),
                boxShadow: on
                    ? const [
                        BoxShadow(color: Color(0x553D9BFF), blurRadius: 16),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    c.icon,
                    size: 17,
                    color: on ? Colors.white : CarPalette.muted,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    c.label,
                    style: TextStyle(
                      color: on ? Colors.white : CarPalette.muted,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Spotlight card: the category's top pick stands under a showroom light on a
/// glossy floor. Changing category drives the old car out to the left and the
/// new pick in from the right while the colour wash follows the paint.
class _SpotlightCard extends StatelessWidget {
  const _SpotlightCard({required this.vehicle, required this.onOpen});

  final Vehicle vehicle;
  final ValueChanged<Vehicle> onOpen;

  // Old text is gone (out runs in reverse) before the new text arrives.
  static const Curve _textIn = Interval(0.45, 1, curve: Curves.easeOut);
  static const Curve _textOut = Interval(0.55, 1, curve: Curves.easeIn);

  @override
  Widget build(BuildContext context) {
    final v = vehicle;
    final swap = CarMotion.of(context, const Duration(milliseconds: 760));
    return CarPressable(
      key: const ValueKey('car-featured'),
      onTap: () => onOpen(v),
      scale: 0.98,
      child: AnimatedContainer(
        duration: swap,
        curve: CarMotion.emphasized,
        height: 330,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: CarPalette.line),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(CarPalette.stage, v.tint, 0.34)!,
              CarPalette.stage,
              CarPalette.night,
            ],
            stops: const [0, 0.62, 1],
          ),
          boxShadow: [
            BoxShadow(
              color: v.tint.withValues(alpha: 0.22),
              blurRadius: 40,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Stack(
            children: [
              const Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _BeamPainter()),
                ),
              ),
              // Giant outlined model name behind the car.
              Positioned(
                left: 0,
                right: 0,
                top: 50,
                height: 92,
                child: AnimatedSwitcher(
                  duration: swap,
                  switchInCurve: _textIn,
                  switchOutCurve: _textOut,
                  child: FittedBox(
                    key: ValueKey(v.id),
                    fit: BoxFit.contain,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(
                        v.name.toUpperCase(),
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 110,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 4,
                          foreground: Paint()
                            ..style = PaintingStyle.stroke
                            ..strokeWidth = 1.2
                            ..color = const Color(0x33FFFFFF),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Pool of light where the car stands.
              const Positioned(
                left: 10,
                right: 10,
                top: 196,
                height: 48,
                child: CarFloorGlow(color: Color(0x30FFFFFF)),
              ),
              Positioned(
                left: 14,
                right: 14,
                top: 64,
                height: 200,
                child: AnimatedSwitcher(
                  duration: swap,
                  transitionBuilder: (child, animation) {
                    final incoming = child.key == ValueKey(v.id);
                    final curved = CurvedAnimation(
                      parent: animation,
                      curve: const Interval(0.3, 1, curve: Curves.easeOutCubic),
                    );
                    // The outgoing car runs this in reverse, so it leaves to
                    // the left while the new one arrives from the right.
                    return SlideTransition(
                      position: Tween(
                        begin: Offset(incoming ? 1.3 : -1.3, 0),
                        end: Offset.zero,
                      ).animate(curved),
                      child: child,
                    );
                  },
                  child: CarOnFloor(key: ValueKey(v.id), image: v.image),
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                top: 18,
                child: Row(
                  children: [
                    const CarTag('SPOTLIGHT', color: CarPalette.champagne),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: swap,
                        switchInCurve: _textIn,
                        switchOutCurve: _textOut,
                        layoutBuilder: (current, previous) => Stack(
                          alignment: Alignment.centerRight,
                          children: [...previous, ?current],
                        ),
                        child: Text(
                          '${v.year} · ${v.drivetrain}',
                          key: ValueKey(v.id),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: CarPalette.muted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 20,
                right: 18,
                bottom: 18,
                child: AnimatedSwitcher(
                  duration: swap,
                  switchInCurve: _textIn,
                  switchOutCurve: _textOut,
                  transitionBuilder: (child, a) => FadeTransition(
                    opacity: a,
                    child: SlideTransition(
                      position:
                          Tween(
                            begin: const Offset(0, 0.25),
                            end: Offset.zero,
                          ).animate(
                            CurvedAnimation(
                              parent: a,
                              curve: CarMotion.emphasized,
                            ),
                          ),
                      child: child,
                    ),
                  ),
                  child: Row(
                    key: ValueKey(v.id),
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              v.fullName,
                              key: const ValueKey('car-featured-name'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: CarPalette.text,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.6,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${v.horsepower} hp  ·  0–60 ${v.zeroToSixty}s  ·  '
                              'From ${formatMoney(v.price)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: CarPalette.muted,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 46,
                        height: 46,
                        decoration: const BoxDecoration(
                          color: CarPalette.text,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_outward_rounded,
                          color: CarPalette.night,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A soft cone of light falling from the top of the card onto the floor.
class _BeamPainter extends CustomPainter {
  const _BeamPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final floor = size.height * 0.7;
    final cone = Path()
      ..moveTo(cx - 34, 0)
      ..lineTo(cx + 34, 0)
      ..lineTo(cx + size.width * 0.46, floor)
      ..lineTo(cx - size.width * 0.46, floor)
      ..close();
    canvas.drawPath(
      cone,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x24FFFFFF), Color(0x00FFFFFF)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, floor))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20),
    );
  }

  @override
  bool shouldRepaint(_BeamPainter old) => false;
}

/// Lineup card. On tap the car accelerates out of the card to the left, the
/// detail page opens with it driving in, and on return it rolls back in.
class _LineupCard extends StatefulWidget {
  const _LineupCard({required this.vehicle});

  final Vehicle vehicle;

  @override
  State<_LineupCard> createState() => _LineupCardState();
}

class _LineupCardState extends State<_LineupCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drive = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 340),
  );

  /// -1 = gone off to the left, 0 = parked, 1 = waiting off to the right.
  double _from = 0;
  double _to = 0;

  Vehicle get v => widget.vehicle;

  @override
  void dispose() {
    _drive.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    final reduced = CarMotion.reduced(context);
    final nav = Navigator.of(context);
    if (!reduced) {
      _from = 0;
      _to = -1;
      _drive.duration = const Duration(milliseconds: 340);
      await _drive.forward(from: 0);
    }
    await nav.push(carDriveRoute<void>(CarDetail(vehicle: v)));
    if (!mounted) return;
    if (reduced) {
      _drive.value = 0;
      setState(() => _from = _to = 0);
      return;
    }
    _from = 1;
    _to = 0;
    _drive.duration = const Duration(milliseconds: 700);
    await _drive.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: CarPressable(
        key: ValueKey('car-card-${v.id}'),
        onTap: _open,
        scale: 0.98,
        child: SizedBox(
          height: 196,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                top: 66,
                child: Container(
                  decoration: BoxDecoration(
                    color: CarPalette.surface,
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: CarPalette.line),
                    gradient: LinearGradient(
                      begin: Alignment.centerRight,
                      end: Alignment.centerLeft,
                      colors: [
                        v.tint.withValues(alpha: 0.32),
                        CarPalette.surface,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 20,
                bottom: 18,
                right: 20,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            v.kind.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: CarPalette.faint,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            v.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: CarPalette.text,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'From ${formatMoney(v.price)}',
                            style: const TextStyle(
                              color: CarPalette.champagne,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: CarPalette.ionGradient,
                      ),
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              // The car sits above the card's top edge, like a showroom plinth.
              Positioned(
                right: 0,
                top: 0,
                width: 230,
                height: 112,
                child: LayoutBuilder(
                  builder: (context, box) {
                    final width = MediaQuery.sizeOf(context).width;
                    return AnimatedBuilder(
                      animation: _drive,
                      builder: (context, child) {
                        final curve = _to < _from
                            ? Curves.easeInCubic
                            : Curves.easeOutCubic;
                        final p = curve.transform(_drive.value);
                        final pos = _from + (_to - _from) * p;
                        return Transform.translate(
                          offset: Offset(pos * (width + box.maxWidth), 0),
                          child: child,
                        );
                      },
                      child: carImage(v.image),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
