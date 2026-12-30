import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'money_home.dart';
import 'money_model.dart';
import 'money_style.dart';

/// Welcome screen: the illustration floats in with 3D icons drifting
/// around it, the headline rises word by word, then the calls to action.
class MoneyIntro extends StatefulWidget {
  const MoneyIntro({super.key});

  @override
  State<MoneyIntro> createState() => _MoneyIntroState();
}

class _MoneyIntroState extends State<MoneyIntro>
    with SingleTickerProviderStateMixin {
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MoneyMotion.reduced(context)) {
      _float.stop();
    } else if (!_float.isAnimating) {
      _float.repeat();
    }
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  void _enter() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 850),
        pageBuilder: (_, _, _) => const MoneyHome(),
        transitionsBuilder: (context, a, _, child) {
          final t = CurvedAnimation(parent: a, curve: MoneyMotion.emphasized);
          return FadeTransition(
            opacity: t,
            child: ScaleTransition(
              scale: Tween(begin: 0.92, end: 1.0).animate(t),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final size = MediaQuery.sizeOf(context);
    final art = math.min(size.width * 0.82, size.height * 0.4);
    return Scaffold(
      backgroundColor: MoneyPalette.night,
      body: Stack(
        children: [
          const Positioned(
            left: -120,
            top: -60,
            width: 380,
            height: 380,
            child: _Glow(MoneyPalette.violet),
          ),
          const Positioned(
            right: -140,
            top: 260,
            width: 340,
            height: 340,
            child: _Glow(Color(0xFF3E1FC4)),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(24, pad.top + 14, 24, pad.bottom + 18),
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        MoneyEntrance(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const ImageIcon(
                                AssetImage(moneyLogo),
                                color: MoneyPalette.violetSoft,
                                size: 30,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                moneyBrand.toUpperCase(),
                                key: const ValueKey('money-wordmark'),
                                style: const TextStyle(
                                  color: MoneyPalette.text,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 6,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: art + 40,
                          height: art,
                          child: AnimatedBuilder(
                            animation: _float,
                            builder: (context, _) =>
                                _Art(t: _float.value, size: art),
                          ),
                        ),
                        const Spacer(),
                        const _Headline(),
                        const SizedBox(height: 12),
                        const MoneyEntrance(
                          delay: Duration(milliseconds: 700),
                          child: Text(
                            'Cards, budgets and savings goals in one calm, '
                            'secure place.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: MoneyPalette.muted,
                              fontSize: 15,
                              height: 1.45,
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        MoneyEntrance(
                          delay: const Duration(milliseconds: 820),
                          child: MoneyButton(
                            key: const ValueKey('money-start'),
                            label: 'Get started',
                            icon: Icons.arrow_forward_rounded,
                            onTap: _enter,
                          ),
                        ),
                        const SizedBox(height: 12),
                        MoneyEntrance(
                          delay: const Duration(milliseconds: 900),
                          child: GestureDetector(
                            key: const ValueKey('money-login'),
                            behavior: HitTestBehavior.opaque,
                            onTap: _enter,
                            child: const Padding(
                              padding: EdgeInsets.all(8),
                              child: Text.rich(
                                TextSpan(
                                  text: 'Already a member? ',
                                  children: [
                                    TextSpan(
                                      text: 'Log in',
                                      style: TextStyle(
                                        color: MoneyPalette.text,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                                style: TextStyle(
                                  color: MoneyPalette.muted,
                                  fontSize: 14,
                                ),
                              ),
                            ),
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

class _Glow extends StatelessWidget {
  const _Glow(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: [color.withValues(alpha: 0.32), color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}

/// The illustration bobs gently; three 3D icons drift on their own orbits.
class _Art extends StatelessWidget {
  const _Art({required this.t, required this.size});

  final double t;
  final double size;

  static const List<(String, Alignment, double)> _icons = [
    ('images/moneymanagement/credit.png', Alignment(-1, -0.55), 0),
    ('images/moneymanagement/jar.png', Alignment(1, -0.85), 2.1),
    ('images/moneymanagement/wallet.png', Alignment(0.95, 0.65), 4.2),
  ];

  @override
  Widget build(BuildContext context) {
    final a = t * 2 * math.pi;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        MoneyEntrance(
          offset: const Offset(0, 40),
          duration: const Duration(milliseconds: 900),
          child: Transform.translate(
            offset: Offset(0, math.sin(a) * 6),
            child: Image.asset(
              moneyIllustration,
              width: size,
              height: size,
              fit: BoxFit.contain,
            ),
          ),
        ),
        for (final (i, (asset, align, phase)) in _icons.indexed)
          Align(
            alignment: align,
            child: MoneyEntrance(
              delay: Duration(milliseconds: 380 + 140 * i),
              offset: Offset(align.x * 40, 20),
              child: Transform.translate(
                offset: Offset(
                  math.cos(a + phase) * 5,
                  math.sin(a * 1 + phase) * 9,
                ),
                child: Transform.rotate(
                  angle: math.sin(a + phase) * 0.12,
                  child: Container(
                    width: 58,
                    height: 58,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: MoneyPalette.card.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: MoneyPalette.line),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x55000000),
                          blurRadius: 18,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Image.asset(asset),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Each word rises from behind a mask, one after another.
class _Headline extends StatelessWidget {
  const _Headline();

  static const List<List<(String, bool)>> _lines = [
    [('Manage', false), ('your', false), ('money', true)],
    [('on', false), ('the', false), ('go.', false)],
  ];

  @override
  Widget build(BuildContext context) {
    var k = 0;
    return Column(
      children: [
        for (final line in _lines)
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            children: [
              for (final (word, accent) in line)
                ClipRect(
                  child: MoneyEntrance(
                    delay: Duration(milliseconds: 300 + 70 * k++),
                    offset: const Offset(0, 44),
                    duration: const Duration(milliseconds: 700),
                    child: Text(
                      word,
                      style: TextStyle(
                        color: accent
                            ? MoneyPalette.violetSoft
                            : MoneyPalette.text,
                        fontSize: 36,
                        height: 1.15,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
