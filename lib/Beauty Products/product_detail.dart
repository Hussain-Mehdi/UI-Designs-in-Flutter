import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'beauty_style.dart';
import 'beauty_widgets.dart';
import 'product_model.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.product});

  final ProductModel product;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey _imageKey = GlobalKey();
  final GlobalKey _bagKey = GlobalKey();
  late final AnimationController _ambient = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  );

  int _size = 0;
  int _quantity = 1;
  bool _added = false;
  Timer? _resetAdded;

  ProductModel get p => widget.product;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (BeautyMotion.reduced(context)) {
      _ambient.stop();
    } else if (!_ambient.isAnimating) {
      _ambient.repeat();
    }
  }

  @override
  void dispose() {
    _ambient.dispose();
    _resetAdded?.cancel();
    super.dispose();
  }

  void _addToBag() {
    final size = _size;
    final qty = _quantity;
    setState(() => _added = true);
    _resetAdded?.cancel();
    _resetAdded = Timer(const Duration(milliseconds: 1700), () {
      if (mounted) setState(() => _added = false);
    });
    showBeautyToast(context, '${p.name} added to your bag');

    void commit() => BeautyStore.add(p, sizeIndex: size, quantity: qty);
    final from = globalRectOf(_imageKey);
    final to = globalRectOf(_bagKey);
    if (BeautyMotion.reduced(context) || from == null || to == null) {
      commit();
      return;
    }
    flyToBag(
      context: context,
      image: p.image,
      from: Rect.fromCenter(
        center: from.center,
        width: from.height * 0.55,
        height: from.height * 0.55,
      ),
      to: to,
      onArrive: commit,
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final heroHeight = math.min(380.0, media.size.height * 0.44);
    return Scaffold(
      backgroundColor: p.tint,
      body: Column(
        children: [
          SizedBox(
            height: heroHeight + media.padding.top,
            child: _buildHero(media.padding.top),
          ),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: BeautyPalette.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(32),
                ),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
                  children: [
                    _stagger(0, _buildTitle()),
                    const SizedBox(height: 18),
                    _stagger(1, _buildMatchAndPrice()),
                    const SizedBox(height: 22),
                    _stagger(2, _buildSizes()),
                    const SizedBox(height: 24),
                    _stagger(3, _buildIngredients()),
                    const SizedBox(height: 24),
                    _stagger(4, _buildAbout()),
                    const SizedBox(height: 24),
                    _stagger(5, _buildHowTo()),
                  ],
                ),
              ),
            ),
          ),
          _buildBottomBar(media.padding.bottom),
        ],
      ),
    );
  }

  Widget _stagger(int i, Widget child) => BeautyEntrance(
    delay: Duration(milliseconds: 220 + 70 * i),
    child: child,
  );

  Widget _buildHero(double topInset) {
    return Stack(
      children: [
        // Soft drifting blobs give the backdrop a slow, living feel.
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _ambient,
            builder: (context, _) => CustomPaint(
              painter: _BlobPainter(_ambient.value * 2 * math.pi),
            ),
          ),
        ),
        Positioned.fill(
          top: topInset + 64,
          bottom: 30,
          child: AnimatedBuilder(
            animation: _ambient,
            builder: (context, child) {
              final t = _ambient.value * 2 * math.pi;
              return Transform.translate(
                offset: Offset(0, math.sin(t * 2) * 7),
                child: Transform.rotate(
                  angle: math.sin(t * 2 + 1) * 0.02,
                  child: child,
                ),
              );
            },
            child: _TiltOnDrag(
              builder: (tilt) => Hero(
                tag: beautyHeroTag(p),
                child: KeyedSubtree(
                  key: _imageKey,
                  child: BeautySheen(
                    phase: 0.6,
                    bias: tilt,
                    child: beautyImage(p.image),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 18,
          right: 18,
          top: topInset + 10,
          child: Row(
            children: [
              BeautyIconButton(
                key: const ValueKey('beauty-detail-back'),
                icon: Icons.arrow_back_rounded,
                semanticLabel: 'Back',
                onTap: () => Navigator.of(context).maybePop(),
              ),
              const Spacer(),
              WishButton(product: p, size: 44),
              const SizedBox(width: 10),
              KeyedSubtree(
                key: _bagKey,
                child: BeautyBagButton(onTap: () => showBeautyBag(context)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              p.brand.toUpperCase(),
              style: const TextStyle(
                fontSize: 11,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w800,
                color: BeautyPalette.roseDeep,
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: p.tint,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                p.category,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: BeautyPalette.ink,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          p.name,
          key: const ValueKey('beauty-detail-name'),
          style: const TextStyle(
            fontSize: 26,
            height: 1.15,
            fontWeight: FontWeight.w800,
            color: BeautyPalette.ink,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            BeautyStars(rating: p.rating, size: 16),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                '${p.rating} · ${p.reviews} reviews',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  color: BeautyPalette.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMatchAndPrice() {
    final match = p.matchFor(BeautyStore.mySkin);
    final good = match >= 80;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: BeautyPalette.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: BeautyPalette.line),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 58,
            height: 58,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: match / 100),
              duration: BeautyMotion.reduced(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 1400),
              curve: BeautyMotion.emphasized,
              builder: (context, v, _) => CustomPaint(
                painter: _MatchRingPainter(v, good),
                child: Center(
                  child: Text(
                    '${(v * 100).round()}%',
                    key: const ValueKey('beauty-match'),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: BeautyPalette.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  good ? 'Great match' : 'Okay match',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: good ? BeautyPalette.success : BeautyPalette.mauve,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'for your ${BeautyStore.mySkin.label.toLowerCase()} skin',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: BeautyPalette.muted,
                  ),
                ),
              ],
            ),
          ),
          RollingNumber(
            key: const ValueKey('beauty-detail-price'),
            value: p.priceFor(_size),
            format: formatPrice,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: BeautyPalette.ink,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSizes() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel('Size'),
        const SizedBox(height: 10),
        Container(
          height: 48,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: BeautyPalette.field,
            borderRadius: BorderRadius.circular(16),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth / p.sizes.length;
              return Stack(
                children: [
                  AnimatedPositioned(
                    duration: BeautyMotion.medium,
                    curve: BeautyMotion.emphasized,
                    left: w * _size,
                    top: 0,
                    bottom: 0,
                    width: w,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: BeautyPalette.surface,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: BeautyPalette.ink.withValues(alpha: 0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < p.sizes.length; i++)
                        Expanded(
                          child: GestureDetector(
                            key: ValueKey('beauty-size-$i'),
                            behavior: HitTestBehavior.opaque,
                            onTap: () => setState(() => _size = i),
                            child: Center(
                              child: AnimatedDefaultTextStyle(
                                duration: BeautyMotion.quick,
                                style: DefaultTextStyle.of(context).style
                                    .copyWith(
                                      fontSize: 14,
                                      fontWeight: i == _size
                                          ? FontWeight.w800
                                          : FontWeight.w500,
                                      color: i == _size
                                          ? BeautyPalette.ink
                                          : BeautyPalette.muted,
                                    ),
                                child: Text(p.sizes[i]),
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
      ],
    );
  }

  Widget _buildIngredients() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel('Key ingredients'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (i, name) in p.ingredients.indexed)
              BeautyEntrance(
                delay: Duration(milliseconds: 520 + 60 * i),
                offset: 10,
                scaleFrom: 0.8,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
                  decoration: BoxDecoration(
                    color: p.tint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.eco_rounded,
                        size: 15,
                        color: BeautyPalette.roseDeep,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: BeautyPalette.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildAbout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel('About'),
        const SizedBox(height: 8),
        Text(
          p.description,
          style: const TextStyle(
            fontSize: 14,
            height: 1.6,
            color: Color(0xFF6E6170),
          ),
        ),
      ],
    );
  }

  Widget _buildHowTo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel('How to use'),
        const SizedBox(height: 12),
        for (final (i, step) in p.howToUse.indexed)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        gradient: BeautyPalette.roseGradient,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (i < p.howToUse.length - 1)
                      Expanded(
                        child: Container(
                          width: 2,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          color: BeautyPalette.blush,
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 3, bottom: 16),
                    child: Text(
                      step,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.45,
                        color: BeautyPalette.ink,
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

  Widget _buildBottomBar(double bottomInset) {
    final total = p.priceFor(_size) * _quantity;
    return Container(
      padding: EdgeInsets.fromLTRB(18, 12, 18, 12 + bottomInset),
      decoration: BoxDecoration(
        color: BeautyPalette.surface,
        boxShadow: [
          BoxShadow(
            color: BeautyPalette.ink.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Row(
        children: [
          QuantityStepper(
            value: _quantity,
            min: 1,
            onChanged: (q) => setState(() => _quantity = q),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: BeautyPressable(
              key: const ValueKey('beauty-add-to-bag'),
              onTap: _added ? null : _addToBag,
              child: AnimatedContainer(
                duration: BeautyMotion.medium,
                curve: BeautyMotion.emphasized,
                height: 56,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  gradient: _added ? null : BeautyPalette.roseGradient,
                  color: _added ? BeautyPalette.success : null,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color:
                          (_added ? BeautyPalette.success : BeautyPalette.rose)
                              .withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: AnimatedSwitcher(
                  duration: BeautyMotion.quick,
                  transitionBuilder: (child, a) => FadeTransition(
                    opacity: a,
                    child: ScaleTransition(
                      scale: Tween(begin: 0.85, end: 1.0).animate(a),
                      child: child,
                    ),
                  ),
                  child: FittedBox(
                    key: ValueKey(_added),
                    fit: BoxFit.scaleDown,
                    child: _added
                        ? const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Added to Bag',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Add to Bag  ·  ',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              RollingNumber(
                                value: total,
                                format: formatPrice,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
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

/// Drag the product to turn it in 3D; it springs back when released.
/// [builder] receives the horizontal tilt (−1…1) to steer the highlight.
class _TiltOnDrag extends StatefulWidget {
  const _TiltOnDrag({required this.builder});

  final Widget Function(double tilt) builder;

  @override
  State<_TiltOnDrag> createState() => _TiltOnDragState();
}

class _TiltOnDragState extends State<_TiltOnDrag>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spring = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  Offset _tilt = Offset.zero;
  Offset _releasedAt = Offset.zero;

  @override
  void initState() {
    super.initState();
    _spring.addListener(() {
      setState(() {
        _tilt = _releasedAt * (1 - Curves.elasticOut.transform(_spring.value));
      });
    });
  }

  @override
  void dispose() {
    _spring.dispose();
    super.dispose();
  }

  void _drag(DragUpdateDetails d) {
    _spring.stop();
    setState(() {
      _tilt = Offset(
        (_tilt.dx + d.delta.dx / 140).clamp(-1.0, 1.0),
        (_tilt.dy + d.delta.dy / 160).clamp(-1.0, 1.0),
      );
    });
  }

  void _release([DragEndDetails? _]) {
    _releasedAt = _tilt;
    if (BeautyMotion.reduced(context)) {
      setState(() => _tilt = Offset.zero);
    } else {
      _spring.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = Matrix4.identity()
      ..setEntry(3, 2, 0.0014)
      ..rotateY(_tilt.dx * 0.42)
      ..rotateX(-_tilt.dy * 0.3);
    return GestureDetector(
      key: const ValueKey('beauty-detail-tilt'),
      behavior: HitTestBehavior.opaque,
      onPanUpdate: _drag,
      onPanEnd: _release,
      onPanCancel: _release,
      child: Transform(
        alignment: Alignment.center,
        transform: m,
        child: widget.builder(_tilt.dx),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: BeautyPalette.ink,
      ),
    );
  }
}

class _MatchRingPainter extends CustomPainter {
  _MatchRingPainter(this.value, this.good);

  final double value;
  final bool good;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final ring = rect.deflate(4);
    canvas.drawArc(
      ring,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..color = BeautyPalette.field,
    );
    canvas.drawArc(
      ring,
      -math.pi / 2,
      math.pi * 2 * value,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: -math.pi / 2,
          endAngle: math.pi * 1.5,
          transform: const GradientRotation(-math.pi / 2),
          colors: good
              ? const [Color(0xFF8ED9B6), BeautyPalette.success]
              : const [Color(0xFFE7C6D7), BeautyPalette.mauve],
        ).createShader(ring),
    );
  }

  @override
  bool shouldRepaint(covariant _MatchRingPainter old) =>
      old.value != value || old.good != good;
}

class _BlobPainter extends CustomPainter {
  _BlobPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    void blob(Offset c, double r, double alpha) {
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: alpha),
              Colors.white.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }

    final w = size.width;
    final h = size.height;
    blob(
      Offset(w * (0.5 + 0.08 * math.sin(t)), h * (0.58 + 0.05 * math.cos(t))),
      w * 0.48,
      0.75,
    );
    blob(
      Offset(w * (0.15 + 0.06 * math.cos(t)), h * (0.3 + 0.06 * math.sin(t))),
      w * 0.3,
      0.45,
    );
    blob(
      Offset(w * (0.88 - 0.05 * math.sin(t)), h * (0.8 + 0.04 * math.cos(t))),
      w * 0.26,
      0.4,
    );
  }

  @override
  bool shouldRepaint(covariant _BlobPainter old) => old.t != t;
}
