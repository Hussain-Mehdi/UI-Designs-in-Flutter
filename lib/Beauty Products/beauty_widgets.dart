import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'beauty_style.dart';
import 'product_model.dart';

String beautyHeroTag(ProductModel p) => 'beauty-product-${p.id}';

/// Header bag button with a live, popping count badge.
class BeautyBagButton extends StatelessWidget {
  const BeautyBagButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Map<String, int>>(
      valueListenable: BeautyStore.bag,
      builder: (context, _, _) {
        final count = BeautyStore.bagCount;
        return BeautyIconButton(
          key: const ValueKey('beauty-bag'),
          icon: Icons.shopping_bag_outlined,
          semanticLabel: 'Bag, $count items',
          onTap: onTap,
          badge: count == 0 ? null : BeautyCountBadge(count: count),
        );
      },
    );
  }
}

/// Heart that pops and bursts into petals when a product is saved.
class WishButton extends StatefulWidget {
  const WishButton({
    super.key,
    required this.product,
    this.size = 34,
    this.onChanged,
  });

  final ProductModel product;
  final double size;
  final ValueChanged<bool>? onChanged;

  @override
  State<WishButton> createState() => _WishButtonState();
}

class _WishButtonState extends State<WishButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  void _toggle() {
    final added = BeautyStore.toggleWish(widget.product);
    if (added && !BeautyMotion.reduced(context)) _burst.forward(from: 0);
    widget.onChanged?.call(added);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: BeautyStore.wishlist,
      builder: (context, wished, _) {
        final on = wished.contains(widget.product.id);
        return Semantics(
          button: true,
          toggled: on,
          label: on ? 'Remove from wishlist' : 'Add to wishlist',
          child: BeautyPressable(
            key: ValueKey('beauty-wish-${widget.product.id}'),
            onTap: _toggle,
            scale: 0.85,
            child: SizedBox(
              width: widget.size,
              height: widget.size,
              child: CustomPaint(
                painter: _BurstPainter(_burst),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                  ),
                  child: AnimatedBuilder(
                    animation: _burst,
                    builder: (context, child) {
                      final t = _burst.value;
                      final pop = t == 0
                          ? 1.0
                          : 1 + 0.35 * math.sin(math.pi * math.min(t * 1.6, 1));
                      return Transform.scale(scale: pop, child: child);
                    },
                    child: AnimatedSwitcher(
                      duration: BeautyMotion.quick,
                      transitionBuilder: (child, a) =>
                          ScaleTransition(scale: a, child: child),
                      child: Icon(
                        on
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        key: ValueKey(on),
                        size: widget.size * 0.52,
                        color: on ? BeautyPalette.rose : BeautyPalette.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.t) : super(repaint: t);

  final Animation<double> t;

  @override
  void paint(Canvas canvas, Size size) {
    final v = t.value;
    if (v == 0 || v == 1) return;
    final c = size.center(Offset.zero);
    final e = Curves.easeOutCubic.transform(v);
    // Ring.
    canvas.drawCircle(
      c,
      size.width * (0.45 + 0.45 * e),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5 * (1 - e)
        ..color = BeautyPalette.rose.withValues(alpha: 1 - e),
    );
    // Petals.
    const colors = [BeautyPalette.rose, BeautyPalette.mauve, Color(0xFFF2A7C3)];
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 + 0.3;
      final d = size.width * (0.45 + 0.6 * e);
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a)) * d,
        2.6 * (1 - e) + 0.4,
        Paint()..color = colors[i % 3].withValues(alpha: 1 - v),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter old) => false;
}

/// Horizontal skin-type chips; the selected one fills with ink.
class SkinTypeChips extends StatelessWidget {
  const SkinTypeChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final SkinType? selected;
  final ValueChanged<SkinType?> onSelected;

  @override
  Widget build(BuildContext context) {
    final options = <SkinType?>[null, ...SkinType.values];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final type = options[i];
          final on = type == selected;
          return BeautyPressable(
            key: ValueKey('beauty-skin-${type?.name ?? 'all'}'),
            onTap: () => onSelected(type),
            scale: 0.92,
            child: AnimatedContainer(
              duration: BeautyMotion.medium,
              curve: BeautyMotion.emphasized,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: on ? BeautyPalette.ink : BeautyPalette.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: on ? BeautyPalette.ink : BeautyPalette.line,
                ),
                boxShadow: [
                  if (on)
                    BoxShadow(
                      color: BeautyPalette.ink.withValues(alpha: 0.18),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                ],
              ),
              child: AnimatedDefaultTextStyle(
                duration: BeautyMotion.quick,
                style: DefaultTextStyle.of(context).style.copyWith(
                  fontSize: 13,
                  fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                  color: on ? Colors.white : BeautyPalette.ink,
                ),
                child: Text(type?.label ?? 'All'),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Catalog card: tinted tile, floating product, heart, rating and quick add.
class ProductCard extends StatefulWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onOpen,
    required this.onQuickAdd,
    this.sheenPhase = 0,
  });

  final ProductModel product;
  final VoidCallback onOpen;

  /// Offsets the light sweep so neighbouring cards glint in turn.
  final double sheenPhase;

  /// Called with the on-screen rect of the product shot.
  final ValueChanged<Rect?> onQuickAdd;

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  final GlobalKey _imageKey = GlobalKey();
  bool _added = false;
  Timer? _reset;

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  void _quickAdd() {
    widget.onQuickAdd(globalRectOf(_imageKey));
    setState(() => _added = true);
    _reset?.cancel();
    _reset = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _added = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return Semantics(
      button: true,
      label: '${p.brand} ${p.name}, ${formatPrice(p.price)}',
      child: BeautyPressable(
        key: ValueKey('beauty-card-${p.id}'),
        onTap: widget.onOpen,
        scale: 0.97,
        child: Container(
          decoration: BoxDecoration(
            color: p.tint,
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Center(
                        child: FractionallySizedBox(
                          widthFactor: 0.78,
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.55),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      top: 6,
                      bottom: 2,
                      child: Hero(
                        tag: beautyHeroTag(p),
                        child: KeyedSubtree(
                          key: _imageKey,
                          child: BeautySheen(
                            phase: widget.sheenPhase,
                            child: beautyImage(p.image),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: WishButton(product: p, size: 32),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                p.brand.toUpperCase(),
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 10,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w700,
                  color: BeautyPalette.muted,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                p.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: BeautyPalette.ink,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.star_rounded,
                    size: 14,
                    color: BeautyPalette.star,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    '${p.rating}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: BeautyPalette.ink,
                    ),
                  ),
                  Flexible(
                    child: Text(
                      '  (${_compact(p.reviews)})',
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      style: const TextStyle(
                        fontSize: 12,
                        color: BeautyPalette.muted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        formatPrice(p.price),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: BeautyPalette.ink,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                  ),
                  BeautyPressable(
                    key: ValueKey('beauty-quick-add-${p.id}'),
                    onTap: _added ? null : _quickAdd,
                    scale: 0.85,
                    child: AnimatedContainer(
                      duration: BeautyMotion.medium,
                      curve: BeautyMotion.emphasized,
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: _added
                            ? BeautyPalette.success
                            : BeautyPalette.ink,
                        shape: BoxShape.circle,
                      ),
                      child: AnimatedSwitcher(
                        duration: BeautyMotion.quick,
                        transitionBuilder: (child, a) => RotationTransition(
                          turns: Tween(begin: 0.6, end: 1.0).animate(a),
                          child: ScaleTransition(scale: a, child: child),
                        ),
                        child: Icon(
                          _added ? Icons.check_rounded : Icons.add_rounded,
                          key: ValueKey(_added),
                          size: 19,
                          color: Colors.white,
                        ),
                      ),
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

  static String _compact(int n) =>
      n >= 1000 ? '${(n / 1000).toStringAsFixed(1)}k' : '$n';
}

/// Rolls between numbers digit-style when [value] changes.
class RollingNumber extends StatelessWidget {
  const RollingNumber({
    super.key,
    required this.value,
    required this.style,
    this.format,
  });

  final double value;
  final TextStyle style;
  final String Function(double v)? format;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: BeautyMotion.reduced(context)
          ? Duration.zero
          : const Duration(milliseconds: 650),
      curve: BeautyMotion.emphasized,
      builder: (context, v, _) => Text(
        format?.call(v) ?? v.round().toString(),
        style: style.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

Future<void> showBeautyBag(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (_) => const _BagSheet(),
  );
}

class _BagSheet extends StatefulWidget {
  const _BagSheet();

  @override
  State<_BagSheet> createState() => _BagSheetState();
}

class _BagSheetState extends State<_BagSheet> {
  /// idle → working → done
  int _checkout = 0;

  Future<void> _placeOrder() async {
    if (_checkout != 0) return;
    final reduced = BeautyMotion.reduced(context);
    setState(() => _checkout = 1);
    await Future<void>.delayed(
      reduced ? Duration.zero : const Duration(milliseconds: 1100),
    );
    if (!mounted) return;
    setState(() => _checkout = 2);
    await Future<void>.delayed(
      reduced ? Duration.zero : const Duration(milliseconds: 900),
    );
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    BeautyStore.bag.value = {};
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: BeautyPalette.ink,
        margin: const EdgeInsets.fromLTRB(18, 0, 18, 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: const Text(
          'Order placed · arriving in 2–3 days',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Container(
      constraints: BoxConstraints(maxHeight: media.size.height * 0.82),
      decoration: const BoxDecoration(
        color: BeautyPalette.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(18, 10, 18, 18 + media.padding.bottom),
      child: ValueListenableBuilder<Map<String, int>>(
        valueListenable: BeautyStore.bag,
        builder: (context, _, _) {
          final lines = BeautyStore.lines;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: BeautyPalette.line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Your Bag',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: BeautyPalette.ink,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ),
                  Text(
                    '${BeautyStore.bagCount} items',
                    style: const TextStyle(
                      fontSize: 13,
                      color: BeautyPalette.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (lines.isEmpty)
                const _EmptyBag()
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: lines.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) => BeautyEntrance(
                      delay: Duration(milliseconds: 60 * i),
                      child: _BagRow(line: lines[i]),
                    ),
                  ),
                ),
              if (lines.isNotEmpty) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Subtotal',
                        style: TextStyle(
                          fontSize: 15,
                          color: BeautyPalette.muted,
                        ),
                      ),
                    ),
                    RollingNumber(
                      key: const ValueKey('beauty-subtotal'),
                      value: BeautyStore.subtotal,
                      format: formatPrice,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: BeautyPalette.ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                BeautyPressable(
                  key: const ValueKey('beauty-checkout'),
                  onTap: _checkout == 0 ? _placeOrder : null,
                  child: AnimatedContainer(
                    duration: BeautyMotion.medium,
                    curve: BeautyMotion.emphasized,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: _checkout == 2
                          ? null
                          : BeautyPalette.roseGradient,
                      color: _checkout == 2 ? BeautyPalette.success : null,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: AnimatedSwitcher(
                      duration: BeautyMotion.quick,
                      child: switch (_checkout) {
                        1 => const SizedBox(
                          key: ValueKey(1),
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: Colors.white,
                          ),
                        ),
                        2 => const Icon(
                          Icons.check_rounded,
                          key: ValueKey(2),
                          color: Colors.white,
                          size: 26,
                        ),
                        _ => const Text(
                          'Checkout',
                          key: ValueKey(0),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      },
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _BagRow extends StatelessWidget {
  const _BagRow({required this.line});

  final BagLine line;

  @override
  Widget build(BuildContext context) {
    final p = line.product;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: BeautyPalette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: BeautyPalette.line),
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: p.tint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: beautyImage(p.image),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: BeautyPalette.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${p.brand} · ${p.sizes[line.sizeIndex]}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: BeautyPalette.muted,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  formatPrice(line.total),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: BeautyPalette.ink,
                  ),
                ),
              ],
            ),
          ),
          QuantityStepper(
            value: line.quantity,
            compact: true,
            onChanged: (q) => BeautyStore.setQuantity(line.key, q),
          ),
        ],
      ),
    );
  }
}

class _EmptyBag extends StatelessWidget {
  const _EmptyBag();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 36),
      child: Column(
        children: [
          CircleAvatar(
            radius: 34,
            backgroundColor: BeautyPalette.blush,
            child: Icon(
              Icons.shopping_bag_outlined,
              color: BeautyPalette.roseDeep,
              size: 30,
            ),
          ),
          SizedBox(height: 14),
          Text(
            'Your bag is empty',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: BeautyPalette.ink,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Tap + on any product to add it here.',
            style: TextStyle(fontSize: 13, color: BeautyPalette.muted),
          ),
        ],
      ),
    );
  }
}

/// − value + stepper; the number rolls vertically when it changes.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.compact = false,
  });

  final int value;
  final int min;
  final bool compact;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = compact ? 30.0 : 40.0;
    Widget button(IconData icon, VoidCallback? onTap, String key) =>
        BeautyPressable(
          key: ValueKey(key),
          onTap: onTap,
          scale: 0.85,
          child: Container(
            width: s,
            height: s,
            decoration: BoxDecoration(
              color: onTap == null
                  ? BeautyPalette.field
                  : BeautyPalette.surface,
              shape: BoxShape.circle,
              border: Border.all(color: BeautyPalette.line),
            ),
            child: Icon(
              icon,
              size: compact ? 16 : 18,
              color: onTap == null ? BeautyPalette.muted : BeautyPalette.ink,
            ),
          ),
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        button(
          Icons.remove_rounded,
          value > min ? () => onChanged(value - 1) : null,
          'beauty-qty-minus',
        ),
        SizedBox(
          width: compact ? 28 : 36,
          child: ClipRect(
            child: AnimatedSwitcher(
              duration: BeautyMotion.quick,
              transitionBuilder: (child, a) {
                final incoming = child.key == ValueKey(value);
                return SlideTransition(
                  position: Tween(
                    begin: Offset(0, incoming ? 0.8 : -0.8),
                    end: Offset.zero,
                  ).animate(a),
                  child: FadeTransition(opacity: a, child: child),
                );
              },
              child: Text(
                '$value',
                key: ValueKey(value),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: compact ? 14 : 17,
                  fontWeight: FontWeight.w800,
                  color: BeautyPalette.ink,
                ),
              ),
            ),
          ),
        ),
        button(
          Icons.add_rounded,
          () => onChanged(value + 1),
          'beauty-qty-plus',
        ),
      ],
    );
  }
}
