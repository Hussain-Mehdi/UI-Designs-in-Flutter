import 'package:flutter/material.dart';

import 'drone_model.dart';

/// Colours from the original drone store mockup, tidied into tokens.
class DronePalette {
  const DronePalette._();

  static const Color background = Color(0xFFFAFAFB);
  static const Color tile = Color(0xFFF1F2F4);
  static const Color ink = Color(0xFF14171C);
  static const Color muted = Color(0xFF8A919C);
  static const Color line = Color(0xFFE3E5E9);
  static const Color accent = Color(0xFF66A3EA);
  static const Color accentDeep = Color(0xFF4270A5);
}

class DroneMotion {
  const DroneMotion._();

  static const Curve emphasized = Cubic(0.2, 0, 0, 1);
  static const Duration quick = Duration(milliseconds: 220);
  static const Duration medium = Duration(milliseconds: 420);

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}

/// One decode size for every view of a render, so heroes fly an image that
/// is already in the cache instead of blinking while a new size decodes.
const int droneDecodeWidth = 1000;

/// Decodes a product render at roughly the size it is shown, so a huge
/// source file (one is 6.5k px wide) never stalls the first frame.
Widget droneImage(
  String asset, {
  double? height,
  double? width,
  required int decodeWidth,
  BoxFit fit = BoxFit.contain,
}) {
  return Image.asset(
    asset,
    height: height,
    width: width,
    fit: fit,
    cacheWidth: decodeWidth,
    filterQuality: FilterQuality.medium,
    gaplessPlayback: true,
  );
}

/// Shrinks slightly while pressed — gives every tap a physical feel.
class DronePressable extends StatefulWidget {
  const DronePressable({
    super.key,
    required this.child,
    required this.onTap,
    this.scale = 0.96,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  @override
  State<DronePressable> createState() => _DronePressableState();
}

class _DronePressableState extends State<DronePressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapCancel: () => _set(false),
      onTapUp: (_) => _set(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: DroneMotion.quick,
        curve: DroneMotion.emphasized,
        child: widget.child,
      ),
    );
  }
}

/// Fades and lifts its child into place after [delay].
class DroneEntrance extends StatelessWidget {
  const DroneEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = 24,
  });

  final Widget child;
  final Duration delay;
  final double offset;

  @override
  Widget build(BuildContext context) {
    if (DroneMotion.reduced(context)) return child;
    final total = delay + const Duration(milliseconds: 560);
    final start = delay.inMilliseconds / total.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(start, 1, curve: DroneMotion.emphasized),
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, (1 - t) * offset),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Outlined circular icon button used in both headers.
class DroneCircleButton extends StatelessWidget {
  const DroneCircleButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.semanticLabel,
    this.badge,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: DronePressable(
        onTap: onTap,
        scale: 0.9,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: DronePalette.line),
                  ),
                  child: Icon(icon, size: 18, color: DronePalette.ink),
                ),
              ),
              ?badge,
            ],
          ),
        ),
      ),
    );
  }
}

/// Cart button whose badge pops whenever an item is added.
class DroneCartButton extends StatelessWidget {
  const DroneCartButton({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: droneCartCount,
      builder: (context, count, _) => DroneCircleButton(
        key: const ValueKey('drone-cart'),
        icon: Icons.shopping_cart_outlined,
        semanticLabel: 'Cart, $count items',
        onTap: onTap,
        badge: count == 0
            ? null
            : Positioned(
                right: -2,
                top: -2,
                child: TweenAnimationBuilder<double>(
                  key: ValueKey(count),
                  tween: Tween(begin: 0.4, end: 1),
                  duration: const Duration(milliseconds: 520),
                  curve: Curves.elasticOut,
                  builder: (context, s, child) =>
                      Transform.scale(scale: s, child: child),
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 18),
                    height: 18,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: DronePalette.accent,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: Text(
                      '$count',
                      key: const ValueKey('drone-cart-count'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

/// Small blue circular arrow from the original design.
class DroneArrowButton extends StatelessWidget {
  const DroneArrowButton({super.key, required this.onTap, this.label});

  final VoidCallback onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: DronePressable(
        onTap: onTap,
        scale: 0.86,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: DronePalette.accent,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: DronePalette.accent.withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 14,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

/// Shared route: fade + slight rise, long enough for heroes to read.
Route<T> droneRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 520),
    reverseTransitionDuration: const Duration(milliseconds: 420),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: DroneMotion.emphasized,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

void showDroneToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: DronePalette.ink,
        margin: const EdgeInsets.fromLTRB(18, 0, 18, 96),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        duration: const Duration(milliseconds: 1600),
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: DronePalette.accent,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
}
