import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'drone_model.dart';
import 'drone_motion.dart';
import 'drone_parts.dart';
import 'drone_widgets.dart';

class DroneDetail extends StatefulWidget {
  const DroneDetail(this.drone, {super.key, String? heroTag})
    : _heroTag = heroTag;

  final DroneModel drone;
  final String? _heroTag;

  String get heroTag => _heroTag ?? 'drone-detail-${drone.name}';

  @override
  State<DroneDetail> createState() => _DroneDetailState();
}

class _DroneDetailState extends State<DroneDetail>
    with SingleTickerProviderStateMixin {
  final GlobalKey _imageKey = GlobalKey();
  final GlobalKey _cartKey = GlobalKey();
  final GlobalKey _buttonKey = GlobalKey();
  late final AnimationController _hover = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  bool _expanded = false;
  bool _added = false;
  Timer? _resetAdded;

  DroneModel get drone => widget.drone;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (DroneMotion.reduced(context)) {
      _hover.stop();
    } else if (!_hover.isAnimating) {
      _hover.repeat();
    }
  }

  @override
  void dispose() {
    _resetAdded?.cancel();
    _hover.dispose();
    super.dispose();
  }

  Rect? _globalRect(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  void _addToCart() {
    setState(() => _added = true);
    showDroneToast(context, '${drone.name} added to your cart');
    _resetAdded?.cancel();
    _resetAdded = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _added = false);
    });

    final cart = _globalRect(_cartKey);
    if (DroneMotion.reduced(context) || cart == null) {
      droneCartCount.value++;
      return;
    }
    // Launch from the drone itself when it's on screen, else from the button.
    final screenTop = MediaQuery.paddingOf(context).top + 60;
    var from = _globalRect(_imageKey);
    if (from == null || from.center.dy < screenTop) {
      final button = _globalRect(_buttonKey);
      from = Rect.fromCenter(
        center: button?.center ?? cart.center,
        width: 110,
        height: 64,
      );
    }
    flyDroneToCart(
      context: context,
      drone: drone,
      from: from,
      to: cart,
      onArrive: () => droneCartCount.value++,
    );
  }

  void _openViewer() {
    Navigator.of(context).push(
      droneRoute(_DroneImageViewer(drone: drone, heroTag: widget.heroTag)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: DronePalette.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
              child: Row(
                children: [
                  DroneCircleButton(
                    key: const ValueKey('drone-back'),
                    icon: Icons.arrow_back_ios_new_rounded,
                    semanticLabel: 'Back',
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  const Spacer(),
                  KeyedSubtree(
                    key: _cartKey,
                    child: DroneCartButton(
                      onTap: () => showDroneToast(
                        context,
                        '${droneCartCount.value} item(s) in your cart',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  _buildImage(),
                  DroneEntrance(
                    delay: const Duration(milliseconds: 180),
                    child: _buildTitle(),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 18),
                    child: Divider(color: DronePalette.line, height: 28),
                  ),
                  DroneEntrance(
                    delay: const Duration(milliseconds: 260),
                    child: _buildDescription(),
                  ),
                  _buildSpecs(),
                ],
              ),
            ),
            _buildBottomBar(bottomInset),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    return Semantics(
      button: true,
      label: 'View ${drone.name} full screen',
      child: GestureDetector(
        key: const ValueKey('drone-detail-image'),
        onTap: _openViewer,
        child: SizedBox(
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      DronePalette.accent.withValues(alpha: 0.14),
                      DronePalette.accent.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
              // Contact shadow that breathes with the hover.
              AnimatedBuilder(
                animation: _hover,
                builder: (context, _) {
                  final t = math.sin(_hover.value * 2 * math.pi);
                  return Positioned(
                    bottom: 4,
                    child: Transform.scale(
                      scaleX: 4.4 - 0.5 * t,
                      scaleY: 0.4,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              Colors.black.withValues(alpha: 0.14 - 0.04 * t),
                              Colors.black.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              AnimatedBuilder(
                animation: _hover,
                builder: (context, child) {
                  final t = _hover.value * 2 * math.pi;
                  return Transform.translate(
                    offset: Offset(0, -6 + math.sin(t) * 6),
                    child: Transform.rotate(
                      angle: math.sin(t + 0.8) * 0.015,
                      child: child,
                    ),
                  );
                },
                child: Hero(
                  tag: widget.heroTag,
                  createRectTween: droneRectTween,
                  flightShuttleBuilder: droneLiftOffShuttle(drone),
                  child: DroneRender(
                    key: _imageKey,
                    drone: drone,
                    width: 310,
                    height: 180,
                  ),
                ),
              ),
              const Positioned(
                right: 22,
                bottom: 8,
                child: Icon(
                  Icons.zoom_out_map_rounded,
                  size: 16,
                  color: DronePalette.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: DronePalette.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    drone.category.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w800,
                      color: DronePalette.accentDeep,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  drone.name,
                  key: const ValueKey('drone-detail-name'),
                  maxLines: 2,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: DronePalette.ink,
                    letterSpacing: -0.4,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Version ${drone.version}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: DronePalette.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            drone.priceLabel,
            key: const ValueKey('drone-detail-price'),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: DronePalette.ink,
              letterSpacing: -0.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescription() {
    const body = TextStyle(
      fontSize: 13.5,
      height: 1.55,
      color: Color(0xFF5E6672),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Description',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: DronePalette.ink,
            ),
          ),
          const SizedBox(height: 8),
          AnimatedSize(
            duration: DroneMotion.medium,
            curve: DroneMotion.emphasized,
            alignment: Alignment.topCenter,
            child: Text(
              drone.description,
              key: const ValueKey('drone-description'),
              style: body,
              maxLines: _expanded ? null : 3,
              overflow: _expanded ? TextOverflow.visible : TextOverflow.fade,
            ),
          ),
          GestureDetector(
            key: const ValueKey('drone-read-more'),
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _expanded ? 'Show less' : 'Read more',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: DronePalette.accentDeep,
                    ),
                  ),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: DroneMotion.medium,
                    curve: DroneMotion.emphasized,
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: DronePalette.accentDeep,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecs() {
    const parts = DronePart.values;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const gap = 12.0;
          final width = (constraints.maxWidth - gap) / 2;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (var i = 0; i < parts.length; i++)
                SizedBox(
                  width: width,
                  child: DroneEntrance(
                    delay: Duration(milliseconds: 340 + 80 * i),
                    child: _SpecTile(
                      key: ValueKey('drone-spec-${parts[i].name}'),
                      icon: parts[i].icon,
                      label: parts[i].specLabel,
                      value: parts[i].specValue(drone),
                      onTap: () =>
                          showDronePartInspector(context, drone, parts[i]),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBottomBar(double bottomInset) {
    return Container(
      padding: EdgeInsets.fromLTRB(18, 12, 18, 12 + bottomInset),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: DronePalette.line)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Price',
                style: TextStyle(fontSize: 12, color: DronePalette.muted),
              ),
              Text(
                drone.priceLabel,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: DronePalette.ink,
                ),
              ),
            ],
          ),
          const SizedBox(width: 18),
          Expanded(
            key: _buttonKey,
            child: DronePressable(
              key: const ValueKey('drone-add-to-cart'),
              onTap: _added ? null : _addToCart,
              child: AnimatedContainer(
                duration: DroneMotion.medium,
                curve: DroneMotion.emphasized,
                height: 54,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: _added ? const Color(0xFF2FB37A) : DronePalette.ink,
                  boxShadow: [
                    BoxShadow(
                      color:
                          (_added ? const Color(0xFF2FB37A) : DronePalette.ink)
                              .withValues(alpha: 0.18),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: AnimatedSwitcher(
                  duration: DroneMotion.quick,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: Tween(begin: 0.8, end: 1.0).animate(animation),
                      child: child,
                    ),
                  ),
                  child: FittedBox(
                    key: ValueKey(_added),
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _added
                              ? Icons.check_rounded
                              : Icons.shopping_bag_outlined,
                          color: Colors.white,
                          size: 19,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _added ? 'Added' : 'Add to Cart',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecTile extends StatelessWidget {
  const _SpecTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$label $value, view part',
      child: DronePressable(
        onTap: onTap,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            _tile(),
            const Positioned(
              top: 12,
              right: 12,
              child: Icon(
                Icons.center_focus_strong_outlined,
                size: 16,
                color: DronePalette.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile() {
    return Container(
      height: 132,
      decoration: BoxDecoration(
        color: DronePalette.tile,
        borderRadius: BorderRadius.circular(18),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: ImageIcon(
              AssetImage(icon),
              size: 22,
              color: DronePalette.accentDeep,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: DronePalette.accent,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: const TextStyle(
                color: DronePalette.ink,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Full-screen, pinch-to-zoom view of the product render.
class _DroneImageViewer extends StatelessWidget {
  const _DroneImageViewer({required this.drone, required this.heroTag});

  final DroneModel drone;
  final String heroTag;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 3,
                child: Center(
                  child: Hero(
                    tag: heroTag,
                    createRectTween: droneRectTween,
                    // Into the viewer the drone just glides, no lift-off.
                    flightShuttleBuilder: (_, _, _, _, _) =>
                        DroneRender(drone: drone, spin: 0),
                    child: AspectRatio(
                      aspectRatio:
                          drone.imageSize.width / drone.imageSize.height,
                      child: DroneRender(drone: drone, spin: 0),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 18,
              top: 12,
              child: DroneCircleButton(
                key: const ValueKey('drone-viewer-close'),
                icon: Icons.close_rounded,
                semanticLabel: 'Close',
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 24,
              child: Text(
                'Pinch to zoom',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: DronePalette.muted.withValues(alpha: 0.9),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
