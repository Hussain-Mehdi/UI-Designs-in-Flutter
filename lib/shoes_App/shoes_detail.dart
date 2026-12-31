import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'shoes_cart.dart';
import 'shoes_model.dart';
import 'shoes_style.dart';

/// The original detail layout: a big shoe, a "Related Item" strip, the long
/// product title, the description, and the heart with the total price.
/// Picking a related item swaps the hero shoe in place: the current pair
/// slides out to the left as the new one rolls in from the right.
class ShoesDetail extends StatefulWidget {
  const ShoesDetail({super.key, required this.shoeId});

  final String shoeId;

  @override
  State<ShoesDetail> createState() => _ShoesDetailState();
}

class _ShoesDetailState extends State<ShoesDetail>
    with TickerProviderStateMixin {
  late String _id = widget.shoeId;

  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3000),
  );
  bool _started = false;

  Shoe get _shoe => shoeById(_id);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (ShoeMotion.reduced(context)) {
      _enter.value = 1;
    } else {
      // Drop the shoe in as the card finishes growing.
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) _enter.forward();
      });
      _float.repeat();
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    _float.dispose();
    super.dispose();
  }

  void _pick(String id) {
    if (id == _id) return;
    HapticFeedback.selectionClick();
    setState(() => _id = id);
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final screen = MediaQuery.sizeOf(context);
    final stageH = math.min(screen.height * 0.3, 250.0);
    final related = [
      for (final s in shoes)
        if (s.id != _id) s,
    ];
    final d = ShoeMotion.of(context, ShoeMotion.slow);
    return Scaffold(
      backgroundColor: ShoePalette.page,
      body: Column(
        children: [
          SizedBox(height: pad.top),
          ShoeHeader(
            leading: IconButton(
              key: const ValueKey('shoe-detail-back'),
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: ShoePalette.navy,
              ),
            ),
            trailing: const [CartButton()],
          ),
          Expanded(
            child: ListView(
              key: const ValueKey('shoe-detail-scroll'),
              padding: EdgeInsets.zero,
              physics: const BouncingScrollPhysics(),
              children: [
                SizedBox(
                  height: stageH,
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_enter, _float]),
                    builder: (context, child) {
                      final e = Curves.easeOutBack.transform(_enter.value);
                      final bob =
                          math.sin(_float.value * 2 * math.pi) *
                          6 *
                          _enter.value;
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          // A soft tint disc behind the shoe.
                          Transform.scale(
                            scale:
                                0.4 +
                                0.6 * Curves.easeOut.transform(_enter.value),
                            child: Container(
                              width: stageH * 0.95,
                              height: stageH * 0.95,
                              decoration: const BoxDecoration(
                                color: ShoePalette.tint,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: stageH * 0.1,
                            child: ShoeShadow(
                              width: screen.width * 0.6,
                              lift: (bob + 6) / 12 * 0.5,
                            ),
                          ),
                          Transform.translate(
                            offset: Offset(0, -140 * (1 - e) - bob - 8),
                            child: Transform.rotate(
                              angle: -0.7 * (1 - e),
                              child: Opacity(
                                opacity: _enter.value.clamp(0.0, 1.0),
                                child: child,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                    child: AnimatedSwitcher(
                      duration: d,
                      switchInCurve: ShoeMotion.emphasized,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (child, a) {
                        final incoming = child.key == ValueKey(_id);
                        return AnimatedBuilder(
                          animation: a,
                          child: child,
                          builder: (context, child) {
                            final t = a.value;
                            final dx = incoming ? (1 - t) : -(1 - t);
                            return Opacity(
                              opacity: t,
                              child: Transform.translate(
                                offset: Offset(dx * screen.width * 0.7, 0),
                                child: Transform.rotate(
                                  angle: dx * 0.5,
                                  child: child,
                                ),
                              ),
                            );
                          },
                        );
                      },
                      child: Padding(
                        key: ValueKey(_id),
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: ShoePhoto(
                          key: const ValueKey('shoe-stage'),
                          shoe: _shoe,
                          height: stageH * 0.86,
                        ),
                      ),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 18, 20, 10),
                  child: ShoeEntrance(
                    delay: Duration(milliseconds: 500),
                    child: Text(
                      'Related Item',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: ShoePalette.navy,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 100,
                  child: ListView(
                    key: const ValueKey('shoe-related'),
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    physics: const BouncingScrollPhysics(),
                    children: [
                      for (final (i, s) in related.indexed)
                        ShoeEntrance(
                          key: ValueKey('rel-${s.id}'),
                          delay: Duration(milliseconds: 560 + 70 * i),
                          offset: const Offset(50, 0),
                          child: _RelatedTile(
                            shoe: s,
                            onTap: () => _pick(s.id),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
                  child: AnimatedSwitcher(
                    duration: ShoeMotion.of(context, ShoeMotion.medium),
                    switchInCurve: const Interval(0.4, 1),
                    switchOutCurve: const Interval(0.6, 1),
                    layoutBuilder: (current, previous) => Stack(
                      alignment: Alignment.topLeft,
                      children: [...previous, ?current],
                    ),
                    transitionBuilder: (child, a) => FadeTransition(
                      opacity: a,
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(0, 0.12),
                          end: Offset.zero,
                        ).animate(a),
                        child: child,
                      ),
                    ),
                    child: _Copy(key: ValueKey('copy-$_id'), shoe: _shoe),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
          _BottomBar(shoe: _shoe, bottom: pad.bottom),
        ],
      ),
    );
  }
}

class _RelatedTile extends StatelessWidget {
  const _RelatedTile({required this.shoe, required this.onTap});

  final Shoe shoe;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ShoePressable(
      key: ValueKey('shoe-related-${shoe.id}'),
      onTap: onTap,
      scale: 0.88,
      child: Container(
        width: 110,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: ShoePalette.tint,
          borderRadius: BorderRadius.circular(18),
        ),
        child: ShoePhoto(shoe: shoe),
      ),
    );
  }
}

class _Copy extends StatelessWidget {
  const _Copy({super.key, required this.shoe});

  final Shoe shoe;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          shoe.title,
          key: const ValueKey('shoe-detail-title'),
          style: const TextStyle(
            fontSize: 21,
            height: 1.2,
            fontWeight: FontWeight.w700,
            color: ShoePalette.navy,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          shoe.description,
          style: const TextStyle(
            fontSize: 13,
            height: 1.5,
            color: ShoePalette.grey,
          ),
        ),
      ],
    );
  }
}

/// Heart and total price on the right as in the original, with an add to
/// cart button in the free space on the left.
class _BottomBar extends StatefulWidget {
  const _BottomBar({required this.shoe, required this.bottom});

  final Shoe shoe;
  final double bottom;

  @override
  State<_BottomBar> createState() => _BottomBarState();
}

class _BottomBarState extends State<_BottomBar> {
  bool _added = false;
  int _seq = 0;

  Future<void> _add() async {
    HapticFeedback.lightImpact();
    ShoeStore.add(widget.shoe.id);
    final seq = ++_seq;
    setState(() => _added = true);
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (mounted && seq == _seq) setState(() => _added = false);
  }

  @override
  Widget build(BuildContext context) {
    final d = ShoeMotion.of(context, ShoeMotion.medium);
    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 16, math.max(widget.bottom, 12) + 4),
      decoration: BoxDecoration(
        color: ShoePalette.page,
        boxShadow: [
          BoxShadow(
            color: ShoePalette.navy.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: ShoePressable(
              key: const ValueKey('shoe-detail-add'),
              onTap: _add,
              child: AnimatedContainer(
                duration: d,
                curve: ShoeMotion.emphasized,
                height: 54,
                decoration: BoxDecoration(
                  color: _added ? ShoePalette.success : ShoePalette.cartPanel,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: AnimatedSwitcher(
                  duration: d,
                  switchInCurve: const Interval(0.4, 1),
                  switchOutCurve: const Interval(0.6, 1),
                  transitionBuilder: (child, a) => FadeTransition(
                    opacity: a,
                    child: SlideTransition(
                      position: Tween(
                        begin: const Offset(0, 0.4),
                        end: Offset.zero,
                      ).animate(a),
                      child: child,
                    ),
                  ),
                  child: Row(
                    key: ValueKey(_added),
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _added
                            ? Icons.check_rounded
                            : Icons.add_shopping_cart_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          _added ? 'Added' : 'Add to cart',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          LikeHeart(
            shoeId: widget.shoe.id,
            tapKey: 'shoe-detail-like',
            color: ShoePalette.navy,
            size: 26,
          ),
          const SizedBox(width: 6),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Total Price',
                style: TextStyle(fontSize: 12, color: ShoePalette.grey),
              ),
              TweenAnimationBuilder<double>(
                tween: Tween(end: widget.shoe.price),
                duration: ShoeMotion.of(
                  context,
                  const Duration(milliseconds: 700),
                ),
                curve: Curves.easeOutCubic,
                builder: (context, v, _) => Text(
                  amount(v, dollar: true),
                  key: const ValueKey('shoe-detail-price'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: ShoePalette.navy,
                    fontFeatures: [FontFeature.tabularFigures()],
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
