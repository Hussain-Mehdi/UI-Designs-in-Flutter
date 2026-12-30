import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import 'money_model.dart';
import 'money_style.dart';

/// Payment card. Flips in 3D between front (number masked) and back (full
/// number and CVV). When frozen, frost creeps across it from the top-left
/// corner; when [paying], contactless ripples pulse out from its centre.
class WalletCardView extends StatelessWidget {
  const WalletCardView({
    super.key,
    required this.card,
    this.flipped = false,
    this.frozen = false,
    this.paying = false,
  });

  final WalletCard card;
  final bool flipped;
  final bool frozen;
  final bool paying;

  static const double aspect = 1.586;

  @override
  Widget build(BuildContext context) {
    final d = MoneyMotion.of(context, const Duration(milliseconds: 700));
    return AspectRatio(
      aspectRatio: aspect,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: flipped ? 1 : 0),
        duration: d,
        curve: MoneyMotion.emphasized,
        builder: (context, t, _) {
          final angle = t * math.pi;
          final showBack = t > 0.5;
          // Lift towards the viewer mid-flip.
          final lift = 1 + 0.06 * math.sin(t * math.pi);
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateY(angle)
              ..scaleByDouble(lift, lift, 1, 1),
            child: showBack
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationY(math.pi),
                    child: _Back(card: card),
                  )
                : _Front(card: card),
          );
        },
      ),
    ).withOverlays(frozen: frozen, paying: paying);
  }
}

extension on Widget {
  Widget withOverlays({required bool frozen, required bool paying}) => Stack(
    clipBehavior: Clip.none,
    children: [
      this,
      Positioned.fill(child: _Frost(on: frozen)),
      Positioned.fill(
        child: IgnorePointer(child: _Ripples(on: paying)),
      ),
    ],
  );
}

class _Face extends StatelessWidget {
  const _Face({required this.card, required this.child, this.stripe = false});

  final WalletCard card;
  final Widget child;

  /// Magnetic stripe across the full width (card back).
  final bool stripe;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: card.colors,
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        boxShadow: [
          BoxShadow(
            color: card.colors.first.withValues(alpha: 0.35),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            // Soft sheen and an embossed orbit pattern.
            Positioned(
              right: -60,
              top: -80,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                    width: 26,
                  ),
                ),
              ),
            ),
            Positioned(
              left: -40,
              bottom: -110,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
            ),
            if (stripe)
              Positioned(
                left: 0,
                right: 0,
                top: 20,
                height: 36,
                child: ColoredBox(color: Colors.black.withValues(alpha: 0.75)),
              ),
            Padding(padding: const EdgeInsets.all(18), child: child),
          ],
        ),
      ),
    );
  }
}

class _Front extends StatelessWidget {
  const _Front({required this.card});

  final WalletCard card;

  @override
  Widget build(BuildContext context) {
    return _Face(
      card: card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ImageIcon(
                AssetImage(moneyLogo),
                color: Colors.white,
                size: 26,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${card.label} · ${card.kind}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(Icons.contactless_rounded, color: Colors.white70),
            ],
          ),
          const Spacer(),
          Image.asset(
            'images/moneymanagement/chip.png',
            width: 40,
            height: 30,
            fit: BoxFit.contain,
          ),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '••••  ••••  ••••  ${card.last4}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.6,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Expanded(
                child: _Field(label: 'CARDHOLDER', value: MoneyStore.holder),
              ),
              _Field(label: 'EXPIRES', value: card.expiry),
              const SizedBox(width: 14),
              Text(
                moneyBrand.toUpperCase(),
                style: TextStyle(
                  color: card.accent,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2.4,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Back extends StatelessWidget {
  const _Back({required this.card});

  final WalletCard card;

  @override
  Widget build(BuildContext context) {
    return _Face(
      card: card,
      stripe: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 52),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  card.cvv,
                  key: ValueKey('money-cvv-${card.id}'),
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '5291  0738  ${card.cvv}6  ${card.last4}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.6,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _Field(label: 'EXPIRES', value: card.expiry),
              const SizedBox(width: 18),
              _Field(label: 'CVV', value: card.cvv),
              const Spacer(),
              const Icon(Icons.lock_rounded, color: Colors.white60, size: 16),
            ],
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 8.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

/// Frosted glass that spreads from the top-left corner like ice forming.
class _Frost extends StatelessWidget {
  const _Frost({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: on ? 1 : 0),
        duration: MoneyMotion.of(context, const Duration(milliseconds: 900)),
        curve: on ? Curves.easeOutCubic : Curves.easeInCubic,
        builder: (context, t, _) {
          if (t <= 0.001) return const SizedBox.shrink();
          return ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: LayoutBuilder(
              builder: (context, box) {
                final reach = math.sqrt(
                  box.maxWidth * box.maxWidth + box.maxHeight * box.maxHeight,
                );
                return ClipPath(
                  clipper: _CornerCircle(reach * t * 1.05),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 9, sigmaY: 9),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            const Color(0xCCDDEBFF),
                            const Color(0x99A9C8FF),
                            Colors.white.withValues(alpha: 0.55),
                          ],
                        ),
                      ),
                      child: Center(
                        child: Opacity(
                          opacity: ((t - 0.5) / 0.5).clamp(0.0, 1.0),
                          child: Transform.rotate(
                            angle: (1 - t) * math.pi,
                            child: const Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.ac_unit_rounded,
                                  color: Color(0xFF2A3F8F),
                                  size: 38,
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Card frozen',
                                  key: ValueKey('money-frozen-label'),
                                  style: TextStyle(
                                    color: Color(0xFF1E2C66),
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _CornerCircle extends CustomClipper<Path> {
  const _CornerCircle(this.radius);

  final double radius;

  @override
  Path getClip(Size size) =>
      Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: radius));

  @override
  bool shouldReclip(_CornerCircle old) => old.radius != radius;
}

/// Contactless rings expanding from the card's centre.
class _Ripples extends StatefulWidget {
  const _Ripples({required this.on});

  final bool on;

  @override
  State<_Ripples> createState() => _RipplesState();
}

class _RipplesState extends State<_Ripples>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  @override
  void didUpdateWidget(_Ripples old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  void _sync() {
    if (widget.on && !MoneyMotion.reduced(context)) {
      if (!_c.isAnimating) _c.repeat();
    } else {
      _c.stop();
      _c.value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.on) return const SizedBox.shrink();
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => CustomPaint(painter: _RipplePainter(_c.value)),
    );
  }
}

class _RipplePainter extends CustomPainter {
  const _RipplePainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    for (var k = 0; k < 3; k++) {
      final p = (t + k / 3) % 1;
      canvas.drawCircle(
        c,
        30 + p * size.width * 0.6,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = Colors.white.withValues(alpha: 0.55 * (1 - p)),
      );
    }
  }

  @override
  bool shouldRepaint(_RipplePainter old) => old.t != t;
}
