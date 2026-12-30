import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'money_charts.dart';
import 'money_model.dart';
import 'money_style.dart';

/// Goals: liquid jars that fill as money is moved in from checking. Each
/// deposit drops a coin into the jar and sloshes the liquid up.
class GoalsTab extends StatelessWidget {
  const GoalsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return ValueListenableBuilder<List<Goal>>(
      valueListenable: MoneyStore.goals,
      builder: (context, goals, _) {
        final saved = goals.fold(0.0, (s, g) => s + g.saved);
        final target = goals.fold(0.0, (s, g) => s + g.target);
        return ListView(
          key: const ValueKey('money-goals-scroll'),
          padding: EdgeInsets.fromLTRB(20, pad.top + 10, 20, pad.bottom + 110),
          physics: const BouncingScrollPhysics(),
          children: [
            const MoneyEntrance(child: _Title()),
            const SizedBox(height: 18),
            MoneyEntrance(
              delay: const Duration(milliseconds: 80),
              child: _Summary(
                saved: saved,
                target: target,
                count: goals.length,
              ),
            ),
            const SizedBox(height: 22),
            MoneyEntrance(
              delay: const Duration(milliseconds: 160),
              child: MoneySectionHeader(
                title: 'Your goals',
                trailing: ValueListenableBuilder<Map<String, double>>(
                  valueListenable: MoneyStore.balances,
                  builder: (context, _, _) => Text(
                    'From checking · ${usd(MoneyStore.balance('checking'), cents: false)}',
                    style: const TextStyle(
                      color: MoneyPalette.muted,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            for (final (i, g) in goals.indexed)
              MoneyEntrance(
                delay: Duration(milliseconds: 240 + 90 * i),
                child: _GoalCard(key: ValueKey('money-goal-${g.id}'), goal: g),
              ),
          ],
        );
      },
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        ImageIcon(
          AssetImage(moneyLogo),
          color: MoneyPalette.violetSoft,
          size: 30,
        ),
        SizedBox(width: 10),
        Text(
          'Goals',
          style: TextStyle(
            color: MoneyPalette.text,
            fontSize: 22,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.4,
          ),
        ),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.saved,
    required this.target,
    required this.count,
  });

  final double saved;
  final double target;
  final int count;

  @override
  Widget build(BuildContext context) {
    final p = (saved / target).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: MoneyPalette.violetGradient,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: MoneyPalette.violet.withValues(alpha: 0.35),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Saved across $count goals',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: MoneyCountUp(
                    key: const ValueKey('money-goals-total'),
                    value: saved,
                    cents: false,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'of ${usd(target, cents: false)} planned',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _Ring(progress: p),
        ],
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress),
      duration: MoneyMotion.of(context, const Duration(milliseconds: 1200)),
      curve: MoneyMotion.emphasized,
      builder: (context, v, _) => SizedBox(
        width: 72,
        height: 72,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CircularProgressIndicator(
              value: v,
              strokeWidth: 7,
              strokeCap: StrokeCap.round,
              color: Colors.white,
              backgroundColor: Colors.white.withValues(alpha: 0.18),
            ),
            Center(
              child: Text(
                '${(v * 100).round()}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalCard extends StatefulWidget {
  const _GoalCard({super.key, required this.goal});

  final Goal goal;

  @override
  State<_GoalCard> createState() => _GoalCardState();
}

class _GoalCardState extends State<_GoalCard> {
  static const double step = 50;
  int _drops = 0;

  void _add() {
    if (widget.goal.reached) return;
    setState(() => _drops++);
    MoneyStore.addToGoal(widget.goal.id, step);
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.goal;
    final reduced = MoneyMotion.reduced(context);
    final d = MoneyMotion.of(context, MoneyMotion.medium);
    return AnimatedContainer(
      duration: d,
      curve: MoneyMotion.emphasized,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MoneyPalette.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: g.reached ? g.color.withValues(alpha: 0.8) : MoneyPalette.line,
        ),
        boxShadow: [
          if (g.reached)
            BoxShadow(
              color: g.color.withValues(alpha: 0.22),
              blurRadius: 26,
              offset: const Offset(0, 10),
            ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 92,
            height: 150,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                LiquidJar(level: g.progress, color: g.color),
                if (!reduced && _drops > 0)
                  _CoinDrop(key: ValueKey(_drops), color: g.color),
                if (g.reached && !reduced) _Sparkles(color: g.color),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(g.icon, color: g.color, size: 18),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        g.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: MoneyPalette.text,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Target ${g.due}',
                  style: const TextStyle(
                    color: MoneyPalette.muted,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 10),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      MoneyCountUp(
                        key: ValueKey('money-goal-saved-${g.id}'),
                        value: g.saved,
                        cents: false,
                        style: const TextStyle(
                          color: MoneyPalette.text,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        '  / ${usd(g.target, cents: false)}',
                        style: const TextStyle(
                          color: MoneyPalette.faint,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                AnimatedSwitcher(
                  duration: d,
                  switchInCurve: const Interval(
                    0.4,
                    1,
                    curve: MoneyMotion.spring,
                  ),
                  switchOutCurve: const Interval(0.6, 1),
                  transitionBuilder: (child, a) => FadeTransition(
                    opacity: a,
                    child: ScaleTransition(scale: a, child: child),
                  ),
                  child: g.reached
                      ? _ReachedBadge(key: const ValueKey('reached'), goal: g)
                      : _AddButton(
                          key: const ValueKey('add'),
                          buttonKey: ValueKey('money-goal-add-${g.id}'),
                          color: g.color,
                          left: g.target - g.saved,
                          onTap: _add,
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({
    super.key,
    required this.buttonKey,
    required this.color,
    required this.left,
    required this.onTap,
  });

  final Key buttonKey;
  final Color color;
  final double left;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        MoneyPressable(
          key: buttonKey,
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: color.withValues(alpha: 0.5)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add_rounded, size: 16, color: color),
                const SizedBox(width: 4),
                Text(
                  'Add \$50',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            '${usd(left, cents: false)} to go',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: MoneyPalette.muted, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _ReachedBadge extends StatelessWidget {
  const _ReachedBadge({super.key, required this.goal});

  final Goal goal;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey('money-goal-reached-${goal.id}'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: goal.color,
        borderRadius: BorderRadius.circular(99),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified_rounded, size: 16, color: MoneyPalette.night),
          SizedBox(width: 6),
          Text(
            'Goal reached',
            style: TextStyle(
              color: MoneyPalette.night,
              fontWeight: FontWeight.w900,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

/// A coin that falls from above the jar, spins and splashes into it.
class _CoinDrop extends StatelessWidget {
  const _CoinDrop({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      builder: (context, t, _) {
        if (t >= 1) return const SizedBox.shrink();
        final fall = Curves.easeInQuad.transform((t / 0.7).clamp(0.0, 1.0));
        final splash = ((t - 0.62) / 0.38).clamp(0.0, 1.0);
        return Positioned.fill(
          child: IgnorePointer(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                if (fall < 1)
                  Positioned(
                    left: 46 - 13,
                    top: -40 + fall * 110,
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.rotationY(t * math.pi * 4),
                      child: Opacity(
                        opacity: (1 - splash * 2).clamp(0.0, 1.0),
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFE08A), MoneyPalette.amber],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: MoneyPalette.amber.withValues(
                                  alpha: 0.6,
                                ),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Text(
                              '\$',
                              style: TextStyle(
                                color: Color(0xFF7A4A00),
                                fontWeight: FontWeight.w900,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (splash > 0)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 70,
                    child: Center(
                      child: Opacity(
                        opacity: 1 - splash,
                        child: Container(
                          width: 20 + splash * 70,
                          height: 8 + splash * 18,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: color.withValues(alpha: 0.9),
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: -14 - splash * 26,
                  child: Opacity(
                    opacity: splash == 0 ? 0 : (1 - splash),
                    child: Text(
                      '+\$50',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Twinkling stars around a completed jar.
class _Sparkles extends StatefulWidget {
  const _Sparkles({required this.color});

  final Color color;

  @override
  State<_Sparkles> createState() => _SparklesState();
}

class _SparklesState extends State<_Sparkles>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  static const _spots = [
    Offset(6, 18),
    Offset(78, 8),
    Offset(84, 70),
    Offset(2, 96),
    Offset(46, -6),
  ];

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => Stack(
            clipBehavior: Clip.none,
            children: [
              for (final (i, s) in _spots.indexed)
                Positioned(
                  left: s.dx,
                  top: s.dy,
                  child: Transform.scale(
                    scale:
                        0.4 +
                        0.6 *
                            (0.5 +
                                0.5 *
                                    math.sin(
                                      (_c.value + i / _spots.length) *
                                          2 *
                                          math.pi,
                                    )),
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      size: 14,
                      color: widget.color,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
