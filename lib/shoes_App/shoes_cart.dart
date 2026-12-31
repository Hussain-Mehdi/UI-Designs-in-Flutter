import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'shoes_model.dart';
import 'shoes_style.dart';

/// Header cart icon with a live badge. The cart jiggles and the badge pops
/// whenever a pair is added; tapping opens the cart sheet.
class CartButton extends StatefulWidget {
  const CartButton({super.key});

  @override
  State<CartButton> createState() => _CartButtonState();
}

class _CartButtonState extends State<CartButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bump = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  int _last = ShoeStore.count;

  @override
  void initState() {
    super.initState();
    ShoeStore.cart.addListener(_changed);
  }

  void _changed() {
    final c = ShoeStore.count;
    if (c > _last && mounted && !ShoeMotion.reduced(context)) {
      _bump.forward(from: 0);
    }
    _last = c;
  }

  @override
  void dispose() {
    ShoeStore.cart.removeListener(_changed);
    _bump.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const ValueKey('shoe-cart-button'),
      behavior: HitTestBehavior.opaque,
      onTap: () => showCartSheet(context),
      child: SizedBox(
        width: 48,
        height: 48,
        child: AnimatedBuilder(
          animation: _bump,
          builder: (context, _) {
            final t = _bump.value;
            final jiggle = math.sin(t * math.pi * 5) * 0.25 * (1 - t);
            final pop = 1 + 0.5 * math.sin(math.min(t * 2, 1) * math.pi);
            return Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Transform.rotate(
                  angle: jiggle,
                  child: const Icon(
                    Icons.shopping_cart_outlined,
                    color: ShoePalette.navy,
                  ),
                ),
                ValueListenableBuilder<List<CartLine>>(
                  valueListenable: ShoeStore.cart,
                  builder: (context, _, _) {
                    final n = ShoeStore.count;
                    return Positioned(
                      top: 6,
                      right: 4,
                      child: AnimatedScale(
                        scale: n == 0 ? 0 : pop,
                        duration: ShoeMotion.of(context, ShoeMotion.medium),
                        curve: ShoeMotion.spring,
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 17),
                          height: 17,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: ShoePalette.like,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          child: Text(
                            '$n',
                            key: const ValueKey('shoe-cart-count'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              height: 1,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A heart that fills, pops and throws a ring of sparks when liked.
class LikeHeart extends StatefulWidget {
  const LikeHeart({
    super.key,
    required this.shoeId,
    required this.tapKey,
    this.size = 24,
    this.color = Colors.white,
  });

  final String shoeId;

  /// Key on the tap target, so rows and the detail page differ.
  final String tapKey;
  final double size;

  /// Outline color while not liked.
  final Color color;

  @override
  State<LikeHeart> createState() => _LikeHeartState();
}

class _LikeHeartState extends State<LikeHeart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void toggle() {
    final was = ShoeStore.liked.value.contains(widget.shoeId);
    HapticFeedback.selectionClick();
    ShoeStore.toggleLike(widget.shoeId);
    if (!was && !ShoeMotion.reduced(context)) _c.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return ValueListenableBuilder<Set<String>>(
      valueListenable: ShoeStore.liked,
      builder: (context, liked, _) {
        final on = liked.contains(widget.shoeId);
        return AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value;
            final pop = t == 0
                ? 1.0
                : 1 + 0.4 * math.sin(math.min(t / 0.5, 1) * math.pi);
            return GestureDetector(
              key: ValueKey(widget.tapKey),
              behavior: HitTestBehavior.opaque,
              onTap: toggle,
              child: SizedBox(
                width: s * 1.6,
                height: s * 1.6,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    if (t > 0 && t < 1)
                      CustomPaint(
                        size: Size.square(s * 1.6),
                        painter: _SparkPainter(t),
                      ),
                    Transform.scale(
                      scale: pop,
                      child: Icon(
                        on
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: s,
                        color: on ? ShoePalette.like : widget.color,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _SparkPainter extends CustomPainter {
  const _SparkPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final e = Curves.easeOutCubic.transform(t);
    canvas.drawCircle(
      c,
      size.width * (0.25 + 0.4 * e),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4 * (1 - t)
        ..color = ShoePalette.like.withValues(alpha: 1 - t),
    );
    final dot = Paint()..color = ShoePalette.like.withValues(alpha: 1 - t);
    for (var i = 0; i < 8; i++) {
      final a = i / 8 * 2 * math.pi;
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a)) * size.width * (0.4 + 0.4 * e),
        2.4 * (1 - t),
        dot,
      );
    }
  }

  @override
  bool shouldRepaint(_SparkPainter old) => old.t != t;
}

Future<void> showCartSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  barrierColor: ShoePalette.cartPanel.withValues(alpha: 0.45),
  builder: (_) => const _CartSheet(),
);

class _CartSheet extends StatefulWidget {
  const _CartSheet();

  @override
  State<_CartSheet> createState() => _CartSheetState();
}

class _CartSheetState extends State<_CartSheet> {
  bool _placed = false;

  void _checkout() {
    HapticFeedback.mediumImpact();
    setState(() => _placed = true);
    Future.delayed(
      ShoeMotion.of(context, const Duration(milliseconds: 600)),
      ShoeStore.clear,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final maxH = MediaQuery.sizeOf(context).height * 0.78;
    return Container(
      key: const ValueKey('shoe-sheet'),
      constraints: BoxConstraints(maxHeight: maxH),
      decoration: const BoxDecoration(
        color: ShoePalette.page,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(20, 10, 20, math.max(pad.bottom, 16) + 6),
      child: AnimatedSize(
        duration: ShoeMotion.size(context, ShoeMotion.medium),
        curve: ShoeMotion.emphasized,
        alignment: Alignment.topCenter,
        child: AnimatedSwitcher(
          duration: ShoeMotion.of(context, ShoeMotion.medium),
          switchInCurve: const Interval(0.35, 1),
          switchOutCurve: const Interval(0.5, 1),
          child: _placed
              ? const _Placed(key: ValueKey('placed'))
              : ValueListenableBuilder<List<CartLine>>(
                  key: const ValueKey('cart'),
                  valueListenable: ShoeStore.cart,
                  builder: (context, lines, _) => _CartBody(
                    lines: lines,
                    total: ShoeStore.total,
                    onCheckout: _checkout,
                  ),
                ),
        ),
      ),
    );
  }
}

class _CartBody extends StatelessWidget {
  const _CartBody({
    required this.lines,
    required this.total,
    required this.onCheckout,
  });

  final List<CartLine> lines;
  final double total;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: ShoePalette.line,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Expanded(
              child: Text(
                'My Cart',
                style: TextStyle(
                  color: ShoePalette.navy,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '${ShoeStore.count} items',
              style: const TextStyle(color: ShoePalette.navySoft),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (lines.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 36),
            child: Column(
              children: [
                Icon(
                  Icons.shopping_cart_outlined,
                  size: 44,
                  color: ShoePalette.navySoft,
                ),
                SizedBox(height: 10),
                Text(
                  'Your cart is empty',
                  key: ValueKey('shoe-cart-empty'),
                  style: TextStyle(
                    color: ShoePalette.navy,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          )
        else ...[
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              children: [
                for (final (i, l) in lines.indexed)
                  ShoeEntrance(
                    key: ValueKey('line-${l.shoeId}'),
                    delay: Duration(milliseconds: 60 * i),
                    offset: const Offset(40, 0),
                    child: _CartRow(line: l),
                  ),
              ],
            ),
          ),
          const Divider(height: 26, color: ShoePalette.line),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total Price',
                  style: TextStyle(color: ShoePalette.grey, fontSize: 14),
                ),
              ),
              TweenAnimationBuilder<double>(
                tween: Tween(end: total),
                duration: ShoeMotion.of(
                  context,
                  const Duration(milliseconds: 600),
                ),
                curve: Curves.easeOutCubic,
                builder: (context, v, _) => Text(
                  amount(v, dollar: true),
                  key: const ValueKey('shoe-cart-total'),
                  style: const TextStyle(
                    color: ShoePalette.navy,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ShoePressable(
            key: const ValueKey('shoe-checkout'),
            onTap: onCheckout,
            child: Container(
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: ShoePalette.navy,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'Checkout',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _CartRow extends StatelessWidget {
  const _CartRow({required this.line});

  final CartLine line;

  @override
  Widget build(BuildContext context) {
    final s = line.shoe;
    Widget step(String key, IconData icon, int qty) => ShoePressable(
      key: ValueKey(key),
      onTap: () => ShoeStore.setQty(s.id, qty),
      scale: 0.85,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: ShoePalette.tint,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(icon, size: 16, color: ShoePalette.navy),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 84,
            height: 70,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: ShoePalette.tint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: ShoePhoto(shoe: s),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.name,
                  style: const TextStyle(
                    color: ShoePalette.navy,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  amount(line.total),
                  style: const TextStyle(
                    color: ShoePalette.navy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          step(
            'shoe-qty-minus-${s.id}',
            line.qty == 1 ? Icons.delete_outline_rounded : Icons.remove_rounded,
            line.qty - 1,
          ),
          SizedBox(
            width: 30,
            child: Text(
              '${line.qty}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: ShoePalette.navy,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          step('shoe-qty-plus-${s.id}', Icons.add_rounded, line.qty + 1),
        ],
      ),
    );
  }
}

class _Placed extends StatelessWidget {
  const _Placed({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: ShoeMotion.of(context, const Duration(milliseconds: 900)),
            builder: (context, t, _) => SizedBox(
              width: 110,
              height: 110,
              child: CustomPaint(painter: _CheckPainter(t)),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Order placed',
            key: ValueKey('shoe-order-placed'),
            style: TextStyle(
              color: ShoePalette.navy,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'We will email you when your pairs ship.',
            style: TextStyle(color: ShoePalette.grey),
          ),
          const SizedBox(height: 22),
          ShoePressable(
            key: const ValueKey('shoe-order-done'),
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: ShoePalette.navy,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'Done',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  const _CheckPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width * 0.38;
    final grow = Curves.easeOutBack.transform((t / 0.45).clamp(0.0, 1.0));
    canvas.drawCircle(c, r * grow, Paint()..color = ShoePalette.navy);
    final b = ((t - 0.25) / 0.6).clamp(0.0, 1.0);
    if (b > 0 && b < 1) {
      canvas.drawCircle(
        c,
        r * (1 + 0.45 * b),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3 * (1 - b)
          ..color = ShoePalette.navy.withValues(alpha: 1 - b),
      );
    }
    final k = ((t - 0.35) / 0.45).clamp(0.0, 1.0);
    if (k <= 0) return;
    final p1 = c + Offset(-r * 0.42, 0);
    final p2 = c + Offset(-r * 0.1, r * 0.3);
    final p3 = c + Offset(r * 0.45, -r * 0.28);
    final path = Path()..moveTo(p1.dx, p1.dy);
    if (k < 0.4) {
      final p = Offset.lerp(p1, p2, k / 0.4)!;
      path.lineTo(p.dx, p.dy);
    } else {
      path.lineTo(p2.dx, p2.dy);
      final p = Offset.lerp(p2, p3, (k - 0.4) / 0.6)!;
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.t != t;
}
