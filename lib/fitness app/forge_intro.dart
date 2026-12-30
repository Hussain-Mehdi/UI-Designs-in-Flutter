import 'package:flutter/material.dart';

import 'forge_home.dart';
import 'forge_model.dart';
import 'forge_style.dart';

/// Opening screen: gym photos play full-bleed with a slow push-in and
/// cross-dissolve, the headline rises line by line, and the athlete picks a
/// goal that shapes the home screen.
class ForgeIntro extends StatefulWidget {
  const ForgeIntro({super.key});

  @override
  State<ForgeIntro> createState() => _ForgeIntroState();
}

class _ForgeIntroState extends State<ForgeIntro>
    with SingleTickerProviderStateMixin {
  static const List<(String, Alignment)> _slides = [
    ('images/fitness/fit1.jpg', Alignment(0.05, -0.2)),
    ('images/fitness/fit6.jpg', Alignment(0.1, -0.3)),
    ('images/fitness/fit5.jpg', Alignment(0.15, -0.1)),
  ];

  /// Each slide holds for one unit of this controller's cycle.
  late final AnimationController _show = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200 * 3),
  );

  ForgeGoal _goal = ForgeStore.goal.value;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ForgeMotion.reduced(context)) {
      _show.stop();
      _show.value = 0.2;
    } else if (!_show.isAnimating) {
      _show.repeat();
    }
  }

  @override
  void dispose() {
    _show.dispose();
    super.dispose();
  }

  void _start() {
    ForgeStore.goal.value = _goal;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 900),
        pageBuilder: (_, _, _) => const ForgeHome(),
        transitionsBuilder: (context, a, _, child) {
          // Push through the photo: the home screen rises out of the dark.
          final t = CurvedAnimation(parent: a, curve: ForgeMotion.emphasized);
          return FadeTransition(
            opacity: t,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, 0.08),
                end: Offset.zero,
              ).animate(t),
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
    return Scaffold(
      backgroundColor: ForgePalette.ink,
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: _show,
            builder: (context, _) => _Slides(t: _show.value, slides: _slides),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x990A0B0D),
                  Color(0x000A0B0D),
                  Color(0xCC0A0B0D),
                  ForgePalette.ink,
                ],
                stops: [0, 0.22, 0.5, 0.78],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(22, pad.top + 14, 22, pad.bottom + 20),
            // Fills the screen on tall phones; scrolls only if it must.
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ForgeEntrance(
                          child: Row(
                            children: [
                              const _Mark(),
                              const SizedBox(width: 10),
                              const Text(
                                forgeBrand,
                                key: ValueKey('forge-wordmark'),
                                style: TextStyle(
                                  color: ForgePalette.text,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 5,
                                ),
                              ),
                              const Spacer(),
                              AnimatedBuilder(
                                animation: _show,
                                builder: (context, _) => _Dots(
                                  t: _show.value,
                                  count: _slides.length,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        const _Headline(),
                        const SizedBox(height: 12),
                        const ForgeEntrance(
                          delay: Duration(milliseconds: 620),
                          child: Text(
                            'Coach-built programs, live sessions and progress that '
                            'keeps you coming back.',
                            style: TextStyle(
                              color: ForgePalette.muted,
                              fontSize: 15,
                              height: 1.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        ForgeEntrance(
                          delay: const Duration(milliseconds: 760),
                          child: Text(
                            'WHAT ARE YOU TRAINING FOR?',
                            style: TextStyle(
                              color: ForgePalette.text.withValues(alpha: 0.7),
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.6,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        for (final (i, g) in ForgeGoal.values.indexed) ...[
                          ForgeEntrance(
                            delay: Duration(milliseconds: 840 + 90 * i),
                            offset: const Offset(0, 22),
                            child: _GoalOption(
                              goal: g,
                              selected: g == _goal,
                              onTap: () => setState(() => _goal = g),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        const SizedBox(height: 10),
                        ForgeEntrance(
                          delay: const Duration(milliseconds: 1160),
                          child: ForgeButton(
                            key: const ValueKey('forge-begin'),
                            label: 'Start training',
                            onTap: _start,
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

/// Ken Burns slideshow: each photo pushes in slowly and dissolves into the
/// next one.
class _Slides extends StatelessWidget {
  const _Slides({required this.t, required this.slides});

  final double t;
  final List<(String, Alignment)> slides;

  @override
  Widget build(BuildContext context) {
    final n = slides.length;
    final pos = t * n;
    final index = pos.floor() % n;
    final local = pos - pos.floor();
    final next = (index + 1) % n;
    // Dissolve over the last 18% of each slide.
    final fade = ((local - 0.82) / 0.18).clamp(0.0, 1.0);
    return Stack(
      fit: StackFit.expand,
      children: [
        _photo(slides[index], local, 1),
        if (fade > 0) _photo(slides[next], local - 1, fade),
      ],
    );
  }

  Widget _photo((String, Alignment) slide, double local, double opacity) {
    // Scale 1.0 → 1.14 over a slide's life, drifting slightly upward.
    final life = (local + 1) / 2;
    final scale = 1.0 + 0.14 * life;
    return Opacity(
      opacity: opacity,
      child: Transform.scale(
        scale: scale,
        alignment: Alignment(slide.$2.x, -0.6),
        child: Image(
          image: forgePhoto(slide.$1),
          fit: BoxFit.cover,
          alignment: slide.$2,
          gaplessPlayback: true,
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.t, required this.count});

  final double t;
  final int count;

  @override
  Widget build(BuildContext context) {
    final active = (t * count).floor() % count;
    return Row(
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: ForgeMotion.of(context, ForgeMotion.medium),
            curve: ForgeMotion.emphasized,
            margin: const EdgeInsets.only(left: 5),
            width: i == active ? 22 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == active ? ForgePalette.volt : const Color(0x66FFFFFF),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
      ],
    );
  }
}

/// Brand mark: a volt square with a forged notch.
class _Mark extends StatelessWidget {
  const _Mark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: ForgePalette.volt,
        borderRadius: BorderRadius.circular(9),
      ),
      child: const Icon(Icons.bolt_rounded, color: ForgePalette.ink, size: 22),
    );
  }
}

/// Each line slides up from behind a mask, one after another.
class _Headline extends StatelessWidget {
  const _Headline();

  static const List<(String, Color)> _lines = [
    ('Train with', ForgePalette.text),
    ('intent.', ForgePalette.volt),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, (text, color)) in _lines.indexed)
          ClipRect(
            child: ForgeEntrance(
              delay: Duration(milliseconds: 260 + 140 * i),
              offset: const Offset(0, 56),
              duration: const Duration(milliseconds: 760),
              child: Text(
                text,
                style: TextStyle(
                  color: color,
                  fontSize: 46,
                  height: 1.04,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.6,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _GoalOption extends StatelessWidget {
  const _GoalOption({
    required this.goal,
    required this.selected,
    required this.onTap,
  });

  final ForgeGoal goal;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final d = ForgeMotion.of(context, ForgeMotion.medium);
    return ForgePressable(
      key: ValueKey('forge-goal-${goal.name}'),
      onTap: onTap,
      scale: 0.98,
      child: AnimatedContainer(
        duration: d,
        curve: ForgeMotion.emphasized,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: selected ? const Color(0x1FD4FF3A) : const Color(0x14FFFFFF),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? ForgePalette.volt : const Color(0x1FFFFFFF),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: d,
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: selected ? ForgePalette.volt : const Color(0x1AFFFFFF),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                goal.icon,
                size: 19,
                color: selected ? ForgePalette.ink : ForgePalette.text,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    goal.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ForgePalette.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    goal.blurb,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ForgePalette.muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedScale(
              scale: selected ? 1 : 0,
              duration: d,
              curve: ForgeMotion.snap,
              child: const Icon(
                Icons.check_circle_rounded,
                color: ForgePalette.volt,
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
