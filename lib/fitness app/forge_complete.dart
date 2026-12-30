import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'forge_charts.dart';
import 'forge_model.dart';
import 'forge_style.dart';

/// Session summary: the day's rings sweep from where they were to where the
/// session left them (sparks fly as each one closes), a badge stamps down,
/// the stats count up and a shareable summary card finishes the screen.
class ForgeComplete extends StatelessWidget {
  const ForgeComplete({super.key, required this.result, required this.before});

  final SessionResult result;
  final DayStats before;

  /// When the rings finish sweeping and the badge lands.
  static const Duration _ringsIn = Duration(milliseconds: 300);
  static const Duration _ringsFor = Duration(milliseconds: 1700);
  static const Duration _stampAt = Duration(milliseconds: 1900);

  void _done(BuildContext context) =>
      Navigator.of(context).popUntil((r) => r.isFirst);

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final after = ForgeStore.today.value;
    final closed = after.move >= 1 && after.train >= 1 && after.walk >= 1;
    return Scaffold(
      backgroundColor: ForgePalette.ink,
      body: Stack(
        children: [
          // A volt glow behind the rings.
          const Positioned(
            left: -80,
            right: -80,
            top: -120,
            height: 520,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [Color(0x26D4FF3A), Color(0x000A0B0D)],
                ),
              ),
            ),
          ),
          ListView(
            key: const ValueKey('forge-complete-scroll'),
            padding: EdgeInsets.fromLTRB(20, pad.top + 18, 20, pad.bottom + 24),
            physics: const BouncingScrollPhysics(),
            children: [
              const ForgeEntrance(
                child: Center(
                  child: ForgeTag(
                    'SESSION COMPLETE',
                    icon: Icons.check_circle_rounded,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ForgeEntrance(
                delay: const Duration(milliseconds: 80),
                child: Text(
                  closed ? 'Rings closed.' : 'Workout forged.',
                  key: const ValueKey('forge-complete-title'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: ForgePalette.text,
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.2,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              ForgeEntrance(
                delay: const Duration(milliseconds: 140),
                child: Text(
                  '${result.program.title} · ${result.blocks} blocks',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: ForgePalette.muted,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(height: 26),
              SizedBox(
                height: 236,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    ForgeRings(
                      key: const ValueKey('forge-complete-rings'),
                      from: [before.move, before.train, before.walk],
                      values: [after.move, after.train, after.walk],
                      size: 220,
                      stroke: 22,
                      delay: _ringsIn,
                      duration: _ringsFor,
                      center: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ForgeCountUp(
                            key: const ValueKey('forge-complete-kcal'),
                            value: result.kcal.toDouble(),
                            delay: _ringsIn,
                            duration: _ringsFor,
                            format: (v) => '+${v.round()}',
                            style: const TextStyle(
                              color: ForgePalette.text,
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const Text(
                            'kcal',
                            style: TextStyle(
                              color: ForgePalette.muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: _Stamp(
                        delay: _stampAt,
                        label: closed
                            ? 'ALL RINGS'
                            : '${ForgeStore.streak.value}-DAY',
                        sub: closed ? 'CLOSED' : 'STREAK',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              ForgeEntrance(
                delay: const Duration(milliseconds: 500),
                child: _StatGrid(result: result),
              ),
              const SizedBox(height: 22),
              ForgeEntrance(
                delay: const Duration(milliseconds: 700),
                child: _ShareCard(result: result),
              ),
              const SizedBox(height: 18),
              ForgeEntrance(
                delay: const Duration(milliseconds: 820),
                child: Row(
                  children: [
                    const Expanded(child: _ShareButton()),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ForgeButton(
                        key: const ValueKey('forge-done'),
                        label: 'Done',
                        icon: Icons.check_rounded,
                        onTap: () => _done(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Outline button that flips to a volt "Saved" confirmation in place, so
/// feedback never covers the buttons below it.
class _ShareButton extends StatefulWidget {
  const _ShareButton();

  @override
  State<_ShareButton> createState() => _ShareButtonState();
}

class _ShareButtonState extends State<_ShareButton> {
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final d = ForgeMotion.of(context, ForgeMotion.medium);
    return ForgePressable(
      key: const ValueKey('forge-share'),
      onTap: () => setState(() => _saved = true),
      child: AnimatedContainer(
        duration: d,
        curve: ForgeMotion.emphasized,
        height: 58,
        decoration: BoxDecoration(
          color: _saved ? const Color(0x1FD4FF3A) : Colors.transparent,
          borderRadius: BorderRadius.circular(29),
          border: Border.all(
            color: _saved ? ForgePalette.volt : ForgePalette.line,
          ),
        ),
        alignment: Alignment.center,
        child: AnimatedSwitcher(
          duration: d,
          transitionBuilder: (child, a) => FadeTransition(
            opacity: a,
            child: ScaleTransition(
              scale: Tween(
                begin: 0.7,
                end: 1.0,
              ).animate(CurvedAnimation(parent: a, curve: ForgeMotion.snap)),
              child: child,
            ),
          ),
          child: Row(
            key: ValueKey(_saved),
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _saved ? Icons.check_circle_rounded : Icons.ios_share_rounded,
                color: _saved ? ForgePalette.volt : ForgePalette.text,
                size: 20,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  _saved ? 'Saved' : 'Share',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _saved ? ForgePalette.volt : ForgePalette.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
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

/// A badge that slams down at an angle once the rings have closed.
class _Stamp extends StatefulWidget {
  const _Stamp({required this.delay, required this.label, required this.sub});

  final Duration delay;
  final String label;
  final String sub;

  @override
  State<_Stamp> createState() => _StampState();
}

class _StampState extends State<_Stamp> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (ForgeMotion.reduced(context)) {
      _c.value = 1;
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = _c.value;
        if (t == 0) return const SizedBox.shrink();
        // Falls from big and tilted, lands with a small rebound.
        final land = Curves.easeInCubic.transform((t / 0.55).clamp(0.0, 1.0));
        final settle = t <= 0.55 ? 0.0 : (t - 0.55) / 0.45;
        final rebound = math.sin(settle * math.pi) * 0.06 * (1 - settle);
        final scale = 2.4 - 1.4 * land + rebound;
        return Opacity(
          opacity: land.clamp(0.0, 1.0),
          child: Transform.rotate(
            angle: -0.5 + 0.36 * land,
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
      child: Container(
        key: const ValueKey('forge-badge'),
        width: 92,
        height: 92,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: ForgePalette.volt,
          border: Border.all(color: ForgePalette.ink, width: 4),
          boxShadow: const [
            BoxShadow(color: Color(0x66D4FF3A), blurRadius: 24),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.workspace_premium_rounded,
              color: ForgePalette.ink,
              size: 24,
            ),
            FittedBox(
              child: Text(
                widget.label,
                style: const TextStyle(
                  color: ForgePalette.ink,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            Text(
              widget.sub,
              style: const TextStyle(
                color: ForgePalette.ink,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.result});

  final SessionResult result;

  @override
  Widget build(BuildContext context) {
    final r = result;
    final cells = [
      (
        'time',
        'Duration',
        r.seconds.toDouble(),
        Icons.timer_outlined,
        ForgePalette.text,
        (double v) => forgeClock(v.round()),
      ),
      (
        'kcal',
        'Calories',
        r.kcal.toDouble(),
        Icons.local_fire_department_rounded,
        ForgePalette.ember,
        (double v) => '${v.round()}',
      ),
      (
        'avg',
        'Avg heart',
        r.avgBpm.toDouble(),
        Icons.favorite_rounded,
        ForgePalette.ember,
        (double v) => '${v.round()}',
      ),
      (
        'peak',
        'Peak heart',
        r.peakBpm.toDouble(),
        Icons.show_chart_rounded,
        ForgePalette.volt,
        (double v) => '${v.round()}',
      ),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.7,
      children: [
        for (final (id, label, value, icon, color, format) in cells)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: ForgePalette.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: ForgePalette.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 16, color: color),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        label.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ForgePalette.muted,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                  ],
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: ForgeCountUp(
                    key: ValueKey('forge-stat-$id'),
                    value: value,
                    delay: const Duration(milliseconds: 600),
                    format: format,
                    style: const TextStyle(
                      color: ForgePalette.text,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Story-style summary to post: photo, brand mark and the headline numbers.
class _ShareCard extends StatelessWidget {
  const _ShareCard({required this.result});

  final SessionResult result;

  @override
  Widget build(BuildContext context) {
    final r = result;
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: SizedBox(
        height: 200,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image(
              image: forgePhoto(r.program.photo),
              fit: BoxFit.cover,
              alignment: r.program.focal,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0xF20A0B0D), Color(0x330A0B0D)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: ForgePalette.volt,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(
                          Icons.bolt_rounded,
                          size: 16,
                          color: ForgePalette.ink,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        forgeBrand,
                        style: TextStyle(
                          color: ForgePalette.text,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 3,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    r.program.title,
                    style: const TextStyle(
                      color: ForgePalette.text,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      children: [
                        _Mini('${r.minutes}', 'min'),
                        const SizedBox(width: 18),
                        _Mini('${r.kcal}', 'kcal'),
                        const SizedBox(width: 18),
                        _Mini('${r.avgBpm}', 'bpm'),
                      ],
                    ),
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

class _Mini extends StatelessWidget {
  const _Mini(this.value, this.unit);

  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: ForgePalette.volt,
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          ' $unit',
          style: const TextStyle(color: ForgePalette.muted, fontSize: 12),
        ),
      ],
    );
  }
}
