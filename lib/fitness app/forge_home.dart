import 'package:flutter/material.dart';

import 'forge_charts.dart';
import 'forge_model.dart';
import 'forge_program.dart';
import 'forge_style.dart';
import 'forge_transitions.dart';

/// Today: rings, goal-driven program carousel, weekly minutes and the latest
/// session.
class ForgeHome extends StatelessWidget {
  const ForgeHome({super.key});

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: ForgePalette.ink,
      body: CustomScrollView(
        key: const ValueKey('forge-home-scroll'),
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20, pad.top + 12, 20, 0),
            sliver: const SliverList(
              delegate: SliverChildListDelegate.fixed([
                ForgeEntrance(child: _Header()),
                SizedBox(height: 22),
                ForgeEntrance(
                  delay: Duration(milliseconds: 80),
                  child: _TodayTitle(),
                ),
                SizedBox(height: 16),
                ForgeEntrance(
                  delay: Duration(milliseconds: 160),
                  child: _RingsCard(),
                ),
                SizedBox(height: 26),
              ]),
            ),
          ),
          const SliverToBoxAdapter(child: _Programs()),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20, 26, 20, pad.bottom + 30),
            sliver: const SliverList(
              delegate: SliverChildListDelegate.fixed([
                ForgeEntrance(
                  delay: Duration(milliseconds: 420),
                  child: _WeekCard(),
                ),
                _Latest(),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          padding: const EdgeInsets.all(2),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: SweepGradient(
              colors: [
                ForgePalette.volt,
                ForgePalette.aqua,
                ForgePalette.ember,
                ForgePalette.volt,
              ],
            ),
          ),
          child: Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: ForgePalette.raised,
            ),
            alignment: Alignment.center,
            child: const Text(
              ForgeStore.initials,
              style: TextStyle(
                color: ForgePalette.text,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back',
                style: TextStyle(color: ForgePalette.muted, fontSize: 12.5),
              ),
              SizedBox(height: 2),
              Text(
                ForgeStore.athlete,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: ForgePalette.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        ValueListenableBuilder<int>(
          valueListenable: ForgeStore.streak,
          builder: (context, streak, _) => Container(
            padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
            decoration: BoxDecoration(
              color: const Color(0x1FFF6B3D),
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: const Color(0x55FF6B3D)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _Flame(),
                const SizedBox(width: 4),
                AnimatedSwitcher(
                  duration: ForgeMotion.of(context, ForgeMotion.medium),
                  transitionBuilder: (child, a) => SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.8),
                      end: Offset.zero,
                    ).animate(a),
                    child: FadeTransition(opacity: a, child: child),
                  ),
                  child: Text(
                    '$streak',
                    key: const ValueKey('forge-streak'),
                    style: const TextStyle(
                      color: ForgePalette.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Streak flame with a gentle flicker.
class _Flame extends StatefulWidget {
  const _Flame();

  @override
  State<_Flame> createState() => _FlameState();
}

class _FlameState extends State<_Flame> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ForgeMotion.reduced(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: Tween(
        begin: 0.9,
        end: 1.08,
      ).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
      alignment: Alignment.bottomCenter,
      child: const Icon(
        Icons.local_fire_department_rounded,
        color: ForgePalette.ember,
        size: 19,
      ),
    );
  }
}

class _TodayTitle extends StatelessWidget {
  const _TodayTitle();

  static const _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${_days[now.weekday - 1]}, ${_months[now.month - 1]} ${now.day}'
              .toUpperCase(),
          style: const TextStyle(
            color: ForgePalette.muted,
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 4),
        const Text.rich(
          TextSpan(
            children: [
              TextSpan(text: 'Close your '),
              TextSpan(
                text: 'rings.',
                style: TextStyle(color: ForgePalette.volt),
              ),
            ],
          ),
          style: TextStyle(
            color: ForgePalette.text,
            fontSize: 32,
            fontWeight: FontWeight.w900,
            letterSpacing: -1,
          ),
        ),
      ],
    );
  }
}

class _RingsCard extends StatelessWidget {
  const _RingsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('forge-rings-card'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ForgePalette.card,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: ForgePalette.line),
      ),
      child: ValueListenableBuilder<DayStats>(
        valueListenable: ForgeStore.today,
        builder: (context, s, _) => Row(
          children: [
            ForgeRings(
              values: [s.move, s.train, s.walk],
              size: 138,
              stroke: 15,
              delay: const Duration(milliseconds: 380),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Legend(
                    keyName: 'move',
                    color: ForgePalette.volt,
                    label: 'Move',
                    value: s.kcal,
                    goal: DayStats.kcalGoal,
                    unit: 'kcal',
                  ),
                  const SizedBox(height: 12),
                  _Legend(
                    keyName: 'train',
                    color: ForgePalette.ember,
                    label: 'Train',
                    value: s.minutes,
                    goal: DayStats.minutesGoal,
                    unit: 'min',
                  ),
                  const SizedBox(height: 12),
                  _Legend(
                    keyName: 'steps',
                    color: ForgePalette.aqua,
                    label: 'Steps',
                    value: s.steps,
                    goal: DayStats.stepsGoal,
                    unit: '',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({
    required this.keyName,
    required this.color,
    required this.label,
    required this.value,
    required this.goal,
    required this.unit,
  });

  final String keyName;
  final Color color;
  final String label;
  final int value;
  final int goal;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final done = value >= goal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              label.toUpperCase(),
              style: const TextStyle(
                color: ForgePalette.muted,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
            if (done) ...[
              const SizedBox(width: 4),
              Icon(Icons.check_rounded, size: 13, color: color),
            ],
          ],
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              ForgeCountUp(
                key: ValueKey('forge-$keyName-value'),
                value: value.toDouble(),
                delay: const Duration(milliseconds: 380),
                format: (v) => forgeThousands(v),
                style: const TextStyle(
                  color: ForgePalette.text,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                ' / ${forgeThousands(goal)} $unit',
                style: const TextStyle(
                  color: ForgePalette.faint,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Goal chips over a carousel of program cards. Neighbouring cards sit back
/// slightly and their photos drift with the swipe for depth.
class _Programs extends StatefulWidget {
  const _Programs();

  @override
  State<_Programs> createState() => _ProgramsState();
}

class _ProgramsState extends State<_Programs> {
  PageController _pages = PageController(viewportFraction: 0.8);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  /// A new goal deals a fresh carousel, so it gets a fresh controller; the
  /// old one is released once the old carousel has left the tree.
  void _pick(ForgeGoal g) {
    if (g == ForgeStore.goal.value) return;
    final old = _pages;
    _pages = PageController(viewportFraction: 0.8);
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    ForgeStore.goal.value = g;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ForgeGoal>(
      valueListenable: ForgeStore.goal,
      builder: (context, goal, _) {
        final list = programsFor(goal);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ForgeEntrance(
                delay: const Duration(milliseconds: 240),
                child: ForgeSectionHeader(
                  title: 'Programs for you',
                  trailing: AnimatedSwitcher(
                    duration: ForgeMotion.of(context, ForgeMotion.quick),
                    child: Text(
                      '${list.length} plans',
                      key: ValueKey(list.length),
                      style: const TextStyle(color: ForgePalette.muted),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ForgeEntrance(
              delay: const Duration(milliseconds: 280),
              child: SizedBox(
                height: 40,
                child: ListView.separated(
                  key: const ValueKey('forge-goal-chips'),
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: ForgeGoal.values.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final g = ForgeGoal.values[i];
                    return _Chip(goal: g, on: g == goal, onTap: () => _pick(g));
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 400,
              child: PageView.builder(
                // A new goal re-deals the cards.
                key: ValueKey('forge-carousel-${goal.name}'),
                controller: _pages,
                padEnds: false,
                itemCount: list.length,
                itemBuilder: (context, i) => Padding(
                  padding: EdgeInsets.only(left: i == 0 ? 20 : 6, right: 6),
                  child: ForgeEntrance(
                    delay: Duration(milliseconds: 320 + 90 * i),
                    offset: const Offset(70, 0),
                    child: AnimatedBuilder(
                      animation: _pages,
                      builder: (context, _) {
                        final page =
                            _pages.hasClients && _pages.position.haveDimensions
                            ? _pages.page ?? 0
                            : 0.0;
                        return _ProgramCard(
                          program: list[i],
                          offset: (i - page).clamp(-1.0, 1.0),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.goal, required this.on, required this.onTap});

  final ForgeGoal goal;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ForgePressable(
      key: ValueKey('forge-chip-${goal.name}'),
      onTap: onTap,
      child: AnimatedContainer(
        duration: ForgeMotion.of(context, ForgeMotion.medium),
        curve: ForgeMotion.emphasized,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: on ? ForgePalette.volt : ForgePalette.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: on ? ForgePalette.volt : ForgePalette.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              goal.icon,
              size: 16,
              color: on ? ForgePalette.ink : ForgePalette.muted,
            ),
            const SizedBox(width: 6),
            Text(
              goal.label,
              style: TextStyle(
                color: on ? ForgePalette.ink : ForgePalette.muted,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgramCard extends StatelessWidget {
  const _ProgramCard({required this.program, required this.offset});

  final Program program;

  /// -1..1: how far this card is from the centred page.
  final double offset;

  @override
  Widget build(BuildContext context) {
    final p = program;
    final depth = offset.abs();
    return Transform.scale(
      scale: 1 - 0.06 * depth,
      alignment: offset < 0 ? Alignment.centerRight : Alignment.centerLeft,
      child: Builder(
        builder: (cardContext) => ForgePressable(
          key: ValueKey('forge-program-${p.id}'),
          scale: 0.97,
          onTap: () => Navigator.of(context).push(
            forgeFrameRoute<void>(
              ForgeProgramPage(program: p),
              from: forgeRectOf(cardContext),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // The photo moves slower than the card: parallax.
                Image(
                  image: forgePhoto(p.photo),
                  fit: BoxFit.cover,
                  alignment: Alignment(
                    (p.focal.x + offset * 0.8).clamp(-1.0, 1.0),
                    p.focal.y,
                  ),
                  gaplessPlayback: true,
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(gradient: ForgePalette.photoShade),
                ),
                // Neighbours dim so the centred card leads.
                IgnorePointer(
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: 0.35 * depth),
                  ),
                ),
                Positioned(
                  left: 16,
                  top: 16,
                  right: 16,
                  child: Row(
                    children: [
                      Flexible(child: ForgeTag(p.focus.toUpperCase())),
                      const SizedBox(width: 6),
                      ForgeTag('${p.weeks} WK', color: ForgePalette.text),
                    ],
                  ),
                ),
                Positioned(
                  left: 18,
                  right: 18,
                  bottom: 18,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ForgePalette.text,
                          fontSize: 26,
                          height: 1.05,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'with ${p.coach} · ${p.level}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ForgePalette.muted,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Row(
                                children: [
                                  _Stat(
                                    Icons.schedule_rounded,
                                    '${p.minutes} min',
                                  ),
                                  const SizedBox(width: 14),
                                  _Stat(
                                    Icons.local_fire_department_rounded,
                                    '${p.kcal} kcal',
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            width: 42,
                            height: 42,
                            decoration: const BoxDecoration(
                              color: ForgePalette.volt,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_outward_rounded,
                              color: ForgePalette.ink,
                              size: 20,
                            ),
                          ),
                        ],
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
}

class _Stat extends StatelessWidget {
  const _Stat(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: ForgePalette.volt),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            color: ForgePalette.text,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      decoration: BoxDecoration(
        color: ForgePalette.card,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: ForgePalette.line),
      ),
      child: ValueListenableBuilder<DayStats>(
        valueListenable: ForgeStore.today,
        builder: (context, _, _) {
          final week = ForgeStore.week;
          final total = week.fold<int>(0, (a, b) => a + b);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Expanded(
                    child: Text(
                      'This week',
                      style: TextStyle(
                        color: ForgePalette.text,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  ForgeCountUp(
                    key: const ValueKey('forge-week-total'),
                    value: total.toDouble(),
                    delay: const Duration(milliseconds: 420),
                    format: (v) => '${v.round()}',
                    style: const TextStyle(
                      color: ForgePalette.volt,
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Text(
                    ' min',
                    style: TextStyle(
                      color: ForgePalette.muted,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ForgeWeekBars(minutes: week),
            ],
          );
        },
      ),
    );
  }
}

class _Latest extends StatelessWidget {
  const _Latest();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<SessionResult>>(
      valueListenable: ForgeStore.history,
      builder: (context, history, _) {
        if (history.isEmpty) return const SizedBox.shrink();
        final r = history.first;
        return ForgeEntrance(
          key: ValueKey(history.length),
          child: Container(
            key: const ValueKey('forge-latest'),
            margin: const EdgeInsets.only(top: 14),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ForgePalette.card,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0x55D4FF3A)),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image(
                    image: forgePhoto(r.program.photo),
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    alignment: r.program.focal,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'LATEST SESSION',
                        style: TextStyle(
                          color: ForgePalette.volt,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.3,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        r.program.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ForgePalette.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${r.minutes} min · ${r.kcal} kcal · ${r.avgBpm} bpm avg',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ForgePalette.muted,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.verified_rounded,
                  color: ForgePalette.volt,
                  size: 22,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
