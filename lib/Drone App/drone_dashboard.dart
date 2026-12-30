import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'drone_detail.dart';
import 'drone_model.dart';
import 'drone_motion.dart';
import 'drone_widgets.dart';

class DroneDashboard extends StatefulWidget {
  const DroneDashboard({super.key});

  @override
  State<DroneDashboard> createState() => _DroneDashboardState();
}

class _DroneDashboardState extends State<DroneDashboard>
    with SingleTickerProviderStateMixin {
  final ScrollController _scroll = ScrollController();
  final GlobalKey _trendingKey = GlobalKey();
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  int _category = 0;
  int _previousCategory = 0;

  DroneModel get _featured =>
      droneList.firstWhere((d) => d.category == droneCategories[_category]);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (DroneMotion.reduced(context)) {
      _float.stop();
    } else if (!_float.isAnimating) {
      _float.repeat();
    }
  }

  @override
  void dispose() {
    _float.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _selectCategory(int i) {
    if (i == _category) return;
    setState(() {
      _previousCategory = _category;
      _category = i;
    });
  }

  void _open(DroneModel drone, String heroTag) {
    Navigator.of(context)
        .push(droneRoute(DroneDetail(drone, heroTag: heroTag)));
  }

  void _showTrending() {
    final ctx = _trendingKey.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 650),
      curve: DroneMotion.emphasized,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DronePalette.background,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          controller: _scroll,
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverToBoxAdapter(child: _buildCategories()),
            SliverToBoxAdapter(child: _buildFeatured()),
            SliverToBoxAdapter(child: _buildTrendingHeader()),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                18,
                0,
                18,
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.84,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, i) => DroneEntrance(
                    delay: Duration(milliseconds: 260 + 70 * math.min(i, 5)),
                    child: _DroneCard(
                      drone: droneList[i],
                      index: i,
                      onTap: () => _open(
                        droneList[i],
                        'drone-grid-${droneList[i].name}',
                      ),
                    ),
                  ),
                  childCount: droneList.length,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
      child: Row(
        children: [
          const ImageIcon(
            AssetImage('./images/droneimages/drone.png'),
            color: DronePalette.ink,
            size: 26,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              const TextSpan(
                children: [
                  TextSpan(
                    text: droneStoreBrand,
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  TextSpan(
                    text: '  Store',
                    style: TextStyle(color: DronePalette.muted),
                  ),
                ],
              ),
              style: const TextStyle(
                color: DronePalette.ink,
                fontSize: 16,
                letterSpacing: -0.2,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          DroneCartButton(
            onTap: () => showDroneToast(
              context,
              droneCartCount.value == 0
                  ? 'Your cart is empty'
                  : '${droneCartCount.value} item(s) in your cart',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 18, 8, 0),
      child: Row(
        children: [
          for (var i = 0; i < droneCategories.length; i++)
            Expanded(
              child: _CategoryTab(
                key: ValueKey('drone-category-$i'),
                label: droneCategories[i],
                selected: i == _category,
                onTap: () => _selectCategory(i),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFeatured() {
    final drone = _featured;
    final forward = _category >= _previousCategory;
    final heroTag = 'drone-featured-${drone.name}';
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 560),
      switchInCurve: DroneMotion.emphasized,
      switchOutCurve: Curves.easeIn,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, animation) {
        final incoming = child.key == ValueKey(drone.name);
        final dx = (incoming ? 0.18 : -0.18) * (forward ? 1 : -1);
        // Outgoing clears in the first half, incoming arrives after, so the
        // two names never overlap mid-swap.
        final opacity = CurvedAnimation(
          parent: animation,
          curve: incoming
              ? const Interval(0.35, 1, curve: Curves.easeOut)
              : const Interval(0.5, 1, curve: Curves.easeIn),
        );
        return FadeTransition(
          opacity: opacity,
          child: SlideTransition(
            position: Tween(
              begin: Offset(dx, 0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: KeyedSubtree(
        key: ValueKey(drone.name),
        child: DronePressable(
          key: const ValueKey('drone-featured'),
          scale: 0.98,
          onTap: () => _open(drone, heroTag),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 210,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Soft halo + ground shadow that breathe with the hover.
                    AnimatedBuilder(
                      animation: _float,
                      builder: (context, _) {
                        final t = math.sin(_float.value * 2 * math.pi);
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 210,
                              height: 210,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    DronePalette.accent.withValues(alpha: 0.16),
                                    DronePalette.accent.withValues(alpha: 0),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 10,
                              child: Transform.scale(
                                scaleX: 4.2 - 0.5 * t,
                                scaleY: 0.42,
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: RadialGradient(
                                      colors: [
                                        Colors.black.withValues(
                                          alpha: 0.16 - 0.04 * t,
                                        ),
                                        Colors.black.withValues(alpha: 0),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    AnimatedBuilder(
                      animation: _float,
                      builder: (context, child) {
                        final t = _float.value * 2 * math.pi;
                        return Transform.translate(
                          offset: Offset(0, -8 + math.sin(t) * 8),
                          child: Transform.rotate(
                            angle: math.sin(t + 0.8) * 0.018,
                            child: child,
                          ),
                        );
                      },
                      child: Hero(
                        tag: heroTag,
                        createRectTween: droneRectTween,
                        flightShuttleBuilder: droneLiftOffShuttle(drone),
                        child: DroneRender(
                          drone: drone,
                          width: 300,
                          height: 170,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            drone.name,
                            key: const ValueKey('drone-featured-name'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: DronePalette.ink,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${drone.category} drone · Version ${drone.version}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              color: DronePalette.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    DroneArrowButton(
                      key: const ValueKey('drone-featured-open'),
                      label: 'Open ${drone.name}',
                      onTap: () => _open(drone, heroTag),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrendingHeader() {
    return Padding(
      key: _trendingKey,
      padding: const EdgeInsets.fromLTRB(18, 26, 18, 12),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Trending',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: DronePalette.ink,
              ),
            ),
          ),
          DroneArrowButton(
            key: const ValueKey('drone-trending-more'),
            label: 'Show trending drones',
            onTap: _showTrending,
          ),
        ],
      ),
    );
  }
}

class _CategoryTab extends StatelessWidget {
  const _CategoryTab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              AnimatedDefaultTextStyle(
                duration: DroneMotion.quick,
                curve: DroneMotion.emphasized,
                style: DefaultTextStyle.of(context).style.copyWith(
                  fontSize: selected ? 15 : 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? DronePalette.accentDeep
                      : const Color(0xFF626D7A),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label, maxLines: 1),
                ),
              ),
              const SizedBox(height: 6),
              AnimatedContainer(
                duration: DroneMotion.medium,
                curve: DroneMotion.emphasized,
                width: selected ? 18 : 0,
                height: 3,
                decoration: BoxDecoration(
                  color: DronePalette.accentDeep,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DroneCard extends StatelessWidget {
  const _DroneCard({
    required this.drone,
    required this.index,
    required this.onTap,
  });

  final DroneModel drone;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${drone.name}, ${drone.priceLabel}',
      child: DronePressable(
        key: ValueKey('drone-card-$index'),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: DronePalette.tile,
            borderRadius: BorderRadius.circular(18),
          ),
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SizedBox(
                  width: double.infinity,
                  child: Hero(
                    tag: 'drone-grid-${drone.name}',
                    createRectTween: droneRectTween,
                    flightShuttleBuilder: droneLiftOffShuttle(drone),
                    // Parked on the shelf: rotors idle until it takes off.
                    child: DroneRender(drone: drone, spin: 0),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                drone.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: DronePalette.ink,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Version ${drone.version}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: DronePalette.muted,
                      ),
                    ),
                  ),
                  Text(
                    drone.priceLabel,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: DronePalette.accentDeep,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
