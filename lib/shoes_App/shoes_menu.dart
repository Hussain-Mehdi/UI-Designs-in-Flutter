import 'package:flutter/material.dart';

import 'shoes_model.dart';
import 'shoes_style.dart';

/// The navy menu that the collection page swings aside to reveal. Its items
/// slide in one after another as [animation] runs.
class ShoeMenu extends StatelessWidget {
  const ShoeMenu({
    super.key,
    required this.animation,
    required this.selected,
    required this.onPick,
    required this.onFavorites,
    required this.onCart,
    required this.onClose,
  });

  final Animation<double> animation;
  final ShoeCategory selected;
  final ValueChanged<ShoeCategory> onPick;
  final VoidCallback onFavorites;
  final VoidCallback onCart;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final size = MediaQuery.sizeOf(context);
    var slot = 0;
    Widget item(Widget child) =>
        _Stagger(animation: animation, index: slot++, child: child);
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [ShoePalette.navy, Color(0xFF062A55)],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, pad.top + 12, 0, pad.bottom + 20),
        child: SizedBox(
          width: size.width * 0.58,
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                item(
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      key: const ValueKey('shoe-menu-close'),
                      padding: EdgeInsets.zero,
                      alignment: Alignment.centerLeft,
                      onPressed: onClose,
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                item(const _Profile()),
                const SizedBox(height: 30),
                item(const _Section('COLLECTION')),
                const SizedBox(height: 6),
                for (final c in ShoeCategory.values)
                  item(
                    _MenuItem(
                      key: ValueKey('shoe-menu-cat-${c.name}'),
                      icon: _icon(c),
                      label: c.label,
                      trailing: '${shoesIn(c).length}',
                      selected: c == selected,
                      onTap: () => onPick(c),
                    ),
                  ),
                const SizedBox(height: 22),
                item(const _Section('YOU')),
                const SizedBox(height: 6),
                item(
                  ValueListenableBuilder<Set<String>>(
                    valueListenable: ShoeStore.liked,
                    builder: (context, liked, _) => _MenuItem(
                      key: const ValueKey('shoe-menu-favorites'),
                      icon: Icons.favorite_border_rounded,
                      label: 'Favorites',
                      trailing: liked.isEmpty ? null : '${liked.length}',
                      onTap: onFavorites,
                    ),
                  ),
                ),
                item(
                  ValueListenableBuilder<List<CartLine>>(
                    valueListenable: ShoeStore.cart,
                    builder: (context, _, _) => _MenuItem(
                      key: const ValueKey('shoe-menu-cart'),
                      icon: Icons.shopping_bag_outlined,
                      label: 'My Cart',
                      trailing: ShoeStore.count == 0
                          ? null
                          : '${ShoeStore.count}',
                      onTap: onCart,
                    ),
                  ),
                ),
                const SizedBox(height: 36),
                item(
                  const Row(
                    children: [
                      Icon(
                        Icons.local_shipping_outlined,
                        size: 18,
                        color: Colors.white70,
                      ),
                      SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          'Free shipping over \$150',
                          style: TextStyle(fontSize: 12, color: Colors.white70),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static IconData _icon(ShoeCategory c) => switch (c) {
    ShoeCategory.athletic => Icons.sports_basketball_outlined,
    ShoeCategory.casual => Icons.weekend_outlined,
    ShoeCategory.running => Icons.directions_run_rounded,
    ShoeCategory.sneakers => Icons.auto_awesome_outlined,
  };
}

/// Slides each menu row in from the left on its own slice of the timeline.
class _Stagger extends StatelessWidget {
  const _Stagger({
    required this.animation,
    required this.index,
    required this.child,
  });

  final Animation<double> animation;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final start = (0.2 + 0.05 * index).clamp(0.0, 0.7);
    final t = CurvedAnimation(
      parent: animation,
      curve: Interval(
        start,
        (start + 0.4).clamp(0.0, 1.0),
        curve: ShoeMotion.emphasized,
      ),
    );
    return AnimatedBuilder(
      animation: t,
      child: child,
      builder: (context, child) => Opacity(
        opacity: t.value,
        child: Transform.translate(
          offset: Offset(-40 * (1 - t.value), 0),
          child: child,
        ),
      ),
    );
  }
}

class _Profile extends StatelessWidget {
  const _Profile();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.14),
            border: Border.all(color: Colors.white24, width: 1.5),
          ),
          alignment: Alignment.center,
          child: const Text(
            'RC',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 12),
        const Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Riley Carter',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Denver, CO',
                style: TextStyle(fontSize: 12, color: Colors.white70),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 11,
      letterSpacing: 1.6,
      fontWeight: FontWeight.w700,
      color: Colors.white54,
    ),
  );
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final String? trailing;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ShoePressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: ShoeMotion.of(context, ShoeMotion.quick),
        margin: const EdgeInsets.symmetric(vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: selected
              ? Colors.white.withValues(alpha: 0.14)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Colors.white),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),
            if (trailing != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  trailing!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
