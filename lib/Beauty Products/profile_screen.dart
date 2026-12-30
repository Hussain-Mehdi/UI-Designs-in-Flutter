import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'beauty_style.dart';
import 'beauty_widgets.dart';
import 'product_model.dart';
import 'skin_quiz.dart';

const String profileHeroTag = 'beauty-profile-avatar';

class UserProfile extends StatefulWidget {
  const UserProfile({super.key});

  @override
  State<UserProfile> createState() => _UserProfileState();
}

class _UserProfileState extends State<UserProfile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ring = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (BeautyMotion.reduced(context)) {
      _ring.stop();
    } else if (!_ring.isAnimating) {
      _ring.repeat();
    }
  }

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  Future<void> _takeQuiz() async {
    final shop = await openSkinQuiz(context);
    // "Shop for my skin" goes straight back to the reshuffled catalog.
    if (shop && mounted) Navigator.of(context).maybePop();
  }

  static const _menu = [
    (Icons.shield_outlined, 'Privacy & Settings'),
    (Icons.notifications_none_rounded, 'Notifications'),
    (Icons.face_retouching_natural_outlined, 'Skin Type Quiz'),
    (Icons.receipt_long_outlined, 'Order History'),
    (Icons.location_on_outlined, 'Shipping Address'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BeautyPalette.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            18,
            10,
            18,
            24 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            Row(
              children: [
                BeautyIconButton(
                  key: const ValueKey('beauty-profile-back'),
                  icon: Icons.arrow_back_rounded,
                  semanticLabel: 'Back',
                  color: BeautyPalette.roseDeep,
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                const Expanded(
                  child: Text(
                    'My Profile',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: BeautyPalette.ink,
                    ),
                  ),
                ),
                BeautyBagButton(onTap: () => showBeautyBag(context)),
              ],
            ),
            const SizedBox(height: 22),
            Center(child: _buildAvatar()),
            const SizedBox(height: 16),
            const BeautyEntrance(
              delay: Duration(milliseconds: 200),
              child: Column(
                children: [
                  Text(
                    'Jelly Grande',
                    key: ValueKey('beauty-profile-name'),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: BeautyPalette.ink,
                      letterSpacing: -0.4,
                    ),
                  ),
                  SizedBox(height: 6),
                  _SkinPill(),
                ],
              ),
            ),
            const SizedBox(height: 22),
            BeautyEntrance(
              delay: const Duration(milliseconds: 280),
              child: _buildSkinStats(),
            ),
            const SizedBox(height: 14),
            BeautyEntrance(
              delay: const Duration(milliseconds: 340),
              child: _buildCounters(),
            ),
            const SizedBox(height: 20),
            for (final (i, item) in _menu.indexed)
              BeautyEntrance(
                delay: Duration(milliseconds: 400 + 60 * i),
                child: _MenuTile(
                  key: ValueKey('beauty-menu-$i'),
                  icon: item.$1,
                  label: item.$2,
                  onTap: () => i == 2
                      ? _takeQuiz()
                      : showBeautyToast(
                          context,
                          '${item.$2} opens in the full app',
                          icon: item.$1,
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return SizedBox(
      width: 196,
      height: 196,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _ring,
              builder: (context, _) => CustomPaint(
                painter: _AvatarRingPainter(_ring.value * 2 * math.pi),
              ),
            ),
          ),
          const Hero(
            tag: profileHeroTag,
            child: CircleAvatar(
              radius: 84,
              backgroundColor: BeautyPalette.blush,
              backgroundImage: beautyAvatar,
            ),
          ),
          Positioned(
            right: 16,
            bottom: 14,
            child: BeautyEntrance(
              delay: const Duration(milliseconds: 500),
              scaleFrom: 0.3,
              offset: 0,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: BeautyPalette.roseGradient,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: const Icon(
                  Icons.photo_camera_outlined,
                  size: 17,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkinStats() {
    return ValueListenableBuilder<SkinType>(
      valueListenable: BeautyStore.skin,
      builder: (context, skin, _) => _skinReport(skin),
    );
  }

  Widget _skinReport(SkinType skin) {
    final r = skin.report;
    final stats = [
      ('Hydration', r.$1, const Color(0xFF7FB7E8)),
      ('Oil balance', r.$2, const Color(0xFFF2B33D)),
      ('Sensitivity', r.$3, BeautyPalette.rose),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: BeautyPalette.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: BeautyPalette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Skin report',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: BeautyPalette.ink,
                  ),
                ),
              ),
              Text(
                'Updated today',
                style: TextStyle(fontSize: 12, color: BeautyPalette.muted),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final (i, s) in stats.indexed)
                Expanded(
                  child: _StatRing(
                    label: s.$1,
                    value: s.$2,
                    color: s.$3,
                    delay: Duration(milliseconds: 420 + 120 * i),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCounters() {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: BeautyStore.wishlist,
      builder: (context, wished, _) {
        final items = [
          ('Orders', 12.0),
          ('Wishlist', wished.length.toDouble()),
          ('Glow points', 1240.0),
        ];
        return Row(
          children: [
            for (final (i, item) in items.indexed) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: i == 1 ? BeautyPalette.blush : BeautyPalette.field,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      RollingNumber(
                        value: item.$2,
                        format: (v) {
                          final n = v.round();
                          return n >= 1000
                              ? '${n ~/ 1000},${(n % 1000).toString().padLeft(3, '0')}'
                              : '$n';
                        },
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: BeautyPalette.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.$1,
                        style: const TextStyle(
                          fontSize: 12,
                          color: BeautyPalette.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _SkinPill extends StatelessWidget {
  const _SkinPill();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<SkinType>(
      valueListenable: BeautyStore.skin,
      builder: (context, skin, _) => AnimatedSize(
        duration: BeautyMotion.medium,
        curve: BeautyMotion.emphasized,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: BeautyPalette.blush,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.water_drop_outlined,
                size: 14,
                color: BeautyPalette.roseDeep,
              ),
              const SizedBox(width: 5),
              Text(
                '${skin.label} Skin',
                key: const ValueKey('beauty-profile-skin'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: BeautyPalette.roseDeep,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatRing extends StatelessWidget {
  const _StatRing({
    required this.label,
    required this.value,
    required this.color,
    required this.delay,
  });

  final String label;
  final double value;
  final Color color;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final reduced = BeautyMotion.reduced(context);
    final total = delay + const Duration(milliseconds: 1200);
    return Column(
      children: [
        SizedBox(
          width: 70,
          height: 70,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value),
            duration: reduced ? Duration.zero : total,
            curve: Interval(
              reduced ? 0 : delay.inMilliseconds / total.inMilliseconds,
              1,
              curve: BeautyMotion.emphasized,
            ),
            builder: (context, v, _) => CustomPaint(
              painter: _GaugePainter(v, color),
              child: Center(
                child: Text(
                  '${(v * 100).round()}%',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: BeautyPalette.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: BeautyPalette.muted,
          ),
        ),
      ],
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.value, this.color);

  final double value;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = (Offset.zero & size).deflate(5);
    const start = math.pi * 0.75;
    const sweep = math.pi * 1.5;
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..color = BeautyPalette.field;
    canvas.drawArc(ring, start, sweep, false, base);
    if (value > 0) {
      canvas.drawArc(ring, start, sweep * value, false, base..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _GaugePainter old) =>
      old.value != value || old.color != color;
}

class _AvatarRingPainter extends CustomPainter {
  _AvatarRingPainter(this.angle);

  final double angle;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 3;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..shader = SweepGradient(
          transform: GradientRotation(angle),
          colors: const [
            Color(0xFFF7C6DA),
            BeautyPalette.rose,
            Color(0xFFFDD9C4),
            Color(0xFFD9C6F2),
            Color(0xFFF7C6DA),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    // A small orbiting sparkle.
    final p = c + Offset(math.cos(angle), math.sin(angle)) * r;
    canvas.drawCircle(p, 5, Paint()..color = Colors.white);
    canvas.drawCircle(p, 3, Paint()..color = BeautyPalette.rose);
  }

  @override
  bool shouldRepaint(covariant _AvatarRingPainter old) => old.angle != angle;
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: BeautyPressable(
        onTap: onTap,
        scale: 0.98,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
          decoration: BoxDecoration(
            color: BeautyPalette.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: BeautyPalette.line),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: BeautyPalette.blush,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: BeautyPalette.roseDeep),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: BeautyPalette.ink,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: BeautyPalette.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
