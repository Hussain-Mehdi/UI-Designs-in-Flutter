import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'forge_charts.dart';
import 'forge_complete.dart';
import 'forge_model.dart';
import 'forge_style.dart';

enum _Kind { ready, work, rest }

class _Phase {
  const _Phase(this.kind, this.seconds, this.block);

  final _Kind kind;
  final int seconds;

  /// Index of the exercise this phase belongs to (the next one for "ready").
  final int block;
}

/// Live session player. A 3-2-1 count-in, then timed work and rest blocks.
/// Work shows a volt timer ring and a rising heart rate; rest washes the
/// screen blue from the bottom and previews what's next. "Set done" credits
/// the full block, so the session can be driven at any pace.
class ForgeWorkout extends StatefulWidget {
  const ForgeWorkout({super.key, required this.program});

  final Program program;

  @override
  State<ForgeWorkout> createState() => _ForgeWorkoutState();
}

class _ForgeWorkoutState extends State<ForgeWorkout>
    with TickerProviderStateMixin {
  late final List<_Phase> _phases = [
    const _Phase(_Kind.ready, 3, 0),
    for (final (i, e) in p.exercises.indexed) ...[
      _Phase(_Kind.work, e.work, i),
      if (i < p.exercises.length - 1) _Phase(_Kind.rest, e.rest, i + 1),
    ],
  ];

  late final AnimationController _clock = AnimationController(vsync: this)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) _advance();
    });

  /// Rest wash: 0 = none, 1 = the screen is blue.
  late final AnimationController _wash = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );

  late final Ticker _ticker = createTicker(_tick);
  Duration _lastTick = Duration.zero;

  int _index = 0;
  bool _paused = false;
  bool _finished = false;

  /// Seconds credited from finished phases (work counts in full).
  int _creditedSeconds = 0;
  double _kcal = 0;
  double _bpm = 92;
  double _beats = 0;
  double _bpmSum = 0;
  double _bpmTime = 0;
  double _peak = 0;

  Program get p => widget.program;
  _Phase get _phase => _phases[_index];
  Exercise get _exercise => p.exercises[_phase.block];

  int get _workBlocks => p.exercises.length;

  double get _rate => p.kcal / (p.minutes * 60);

  @override
  void initState() {
    super.initState();
    _begin();
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _clock.dispose();
    _wash.dispose();
    super.dispose();
  }

  void _begin() {
    _clock.duration = Duration(seconds: _phase.seconds);
    _clock.forward(from: 0);
  }

  /// Per frame: heart rate eases toward the phase's target, beats advance,
  /// and calories accrue at a phase-dependent rate.
  void _tick(Duration elapsed) {
    final dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    if (_paused || _finished || dt <= 0 || dt > 0.5) return;
    final target = switch (_phase.kind) {
      _Kind.ready => 98.0,
      _Kind.work => math.min(176.0, 146.0 + 6 * _phase.block),
      _Kind.rest => 118.0,
    };
    // Climbs faster than it recovers, like a real heart.
    final tau = target > _bpm ? 5.0 : 9.0;
    _bpm += (target - _bpm) * (1 - math.exp(-dt / tau));
    _beats += dt * _bpm / 60;
    if (_phase.kind != _Kind.ready) {
      _bpmSum += _bpm * dt;
      _bpmTime += dt;
      _peak = math.max(_peak, _bpm);
      _kcal += dt * _rate * (_phase.kind == _Kind.work ? 1.6 : 0.5);
    }
    setState(() {});
  }

  void _advance() {
    if (_finished) return;
    final done = _phase;
    if (done.kind == _Kind.work) {
      // "Set done" early still credits the whole block.
      final left = done.seconds * (1 - _clock.value);
      _kcal += left * _rate * 1.6;
      _creditedSeconds += done.seconds;
    } else if (done.kind == _Kind.rest) {
      _creditedSeconds += (done.seconds * _clock.value).round();
    }
    if (_index == _phases.length - 1) {
      _finish();
      return;
    }
    setState(() => _index++);
    if (_phase.kind == _Kind.rest) {
      _wash.forward();
    } else {
      _wash.reverse();
    }
    _begin();
    if (_paused) _clock.stop();
  }

  void _skip() {
    if (_clock.isCompleted) return;
    _clock.stop();
    _advance();
  }

  void _togglePause() {
    setState(() => _paused = !_paused);
    if (_paused) {
      _clock.stop();
    } else {
      _clock.forward();
    }
  }

  void _finish() {
    _finished = true;
    _clock.stop();
    final avg = _bpmTime == 0 ? _bpm : _bpmSum / _bpmTime;
    final result = SessionResult(
      program: p,
      seconds: _creditedSeconds,
      kcal: _kcal.round(),
      avgBpm: avg.round(),
      peakBpm: math.max(_peak, _bpm).round(),
      blocks: _workBlocks,
    );
    final before = ForgeStore.today.value;
    ForgeStore.complete(result);
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 700),
        pageBuilder: (_, _, _) => ForgeComplete(result: result, before: before),
        transitionsBuilder: (context, a, _, child) {
          final t = CurvedAnimation(parent: a, curve: ForgeMotion.emphasized);
          return FadeTransition(
            opacity: t,
            child: ScaleTransition(
              scale: Tween(begin: 1.08, end: 1.0).animate(t),
              child: child,
            ),
          );
        },
      ),
    );
  }

  int get _remaining =>
      (_phase.seconds * (1 - _clock.value)).ceil().clamp(0, _phase.seconds);

  int get _elapsed {
    final live = switch (_phase.kind) {
      _Kind.ready => 0,
      _ => (_phase.seconds * _clock.value).floor(),
    };
    return _creditedSeconds + live;
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final reduced = ForgeMotion.reduced(context);
    final kind = _phase.kind;
    return Scaffold(
      backgroundColor: ForgePalette.ink,
      body: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
              child: Image(
                image: forgePhoto(p.photo),
                fit: BoxFit.cover,
                alignment: p.focal,
              ),
            ),
          ),
          const ColoredBox(color: Color(0xC70A0B0D)),
          // Rest wash rises from the bottom with a bright leading edge.
          AnimatedBuilder(
            animation: _wash,
            builder: (context, _) {
              final v = ForgeMotion.emphasized.transform(_wash.value);
              if (v <= 0) return const SizedBox.shrink();
              return Align(
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  heightFactor: v,
                  widthFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xE62F6BFF), Color(0xF2142A6B)],
                      ),
                      border: Border(
                        top: BorderSide(
                          color: Colors.white.withValues(alpha: 0.6 * (1 - v)),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, pad.top + 8, 20, pad.bottom + 18),
            child: Column(
              children: [
                _topBar(),
                const SizedBox(height: 14),
                _Segments(
                  phases: _phases,
                  index: _index,
                  progress: _clock.value,
                ),
                // The dial scales down on short screens rather than
                // pushing the controls off the bottom.
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) => Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SizedBox(
                          width: box.maxWidth,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _PhaseLabel(kind: kind),
                              const SizedBox(height: 14),
                              _TimerRing(
                                progress: kind == _Kind.ready
                                    ? 0
                                    : 1 - _clock.value,
                                color: kind == _Kind.rest
                                    ? Colors.white
                                    : ForgePalette.volt,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      forgeClock(_remaining),
                                      key: const ValueKey('forge-timer'),
                                      style: const TextStyle(
                                        color: ForgePalette.text,
                                        fontSize: 58,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -2,
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      kind == _Kind.rest
                                          ? 'Breathe · recover'
                                          : _exercise.target,
                                      style: const TextStyle(
                                        color: ForgePalette.muted,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 22),
                              _ExerciseTitle(
                                key: const ValueKey('forge-exercise'),
                                exercise: kind == _Kind.rest ? null : _exercise,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                AnimatedSize(
                  duration: ForgeMotion.size(context, ForgeMotion.medium),
                  curve: ForgeMotion.emphasized,
                  child: kind == _Kind.rest
                      ? Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _UpNext(exercise: _exercise),
                        )
                      : const SizedBox(width: double.infinity),
                ),
                _HeartCard(bpm: _bpm, beats: reduced ? 0 : _beats),
                const SizedBox(height: 14),
                _controls(kind),
              ],
            ),
          ),
          if (kind == _Kind.ready) _CountIn(clock: _clock),
          if (kind == _Kind.work && _phase.block == 0 && _index == 1)
            _GoFlash(clock: _clock, seconds: _phase.seconds),
        ],
      ),
    );
  }

  Widget _topBar() {
    final block = math.min(_phase.block + 1, _workBlocks);
    return Row(
      children: [
        ForgeIconButton(
          key: const ValueKey('forge-end'),
          icon: Icons.close_rounded,
          onTap: () => Navigator.of(context).maybePop(),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: ForgePalette.text,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'Block $block of $_workBlocks',
                key: const ValueKey('forge-block-label'),
                style: const TextStyle(color: ForgePalette.muted, fontSize: 12),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0x26000000),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: const Color(0x33FFFFFF)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.timer_outlined,
                size: 15,
                color: ForgePalette.muted,
              ),
              const SizedBox(width: 5),
              Text(
                forgeClock(_elapsed),
                key: const ValueKey('forge-elapsed'),
                style: const TextStyle(
                  color: ForgePalette.text,
                  fontWeight: FontWeight.w800,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _controls(_Kind kind) {
    final label = switch (kind) {
      _Kind.ready => 'Skip count-in',
      _Kind.work => _index == _phases.length - 1 ? 'Finish' : 'Set done',
      _Kind.rest => 'Skip rest',
    };
    final icon = switch (kind) {
      _Kind.ready => Icons.fast_forward_rounded,
      _Kind.work => Icons.check_rounded,
      _Kind.rest => Icons.skip_next_rounded,
    };
    return Row(
      children: [
        ForgePressable(
          key: const ValueKey('forge-pause'),
          onTap: _togglePause,
          scale: 0.9,
          child: Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0x1FFFFFFF),
              border: Border.all(color: const Color(0x40FFFFFF)),
            ),
            child: AnimatedSwitcher(
              duration: ForgeMotion.of(context, ForgeMotion.quick),
              transitionBuilder: (child, a) =>
                  ScaleTransition(scale: a, child: child),
              child: Icon(
                _paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                key: ValueKey(_paused),
                color: ForgePalette.text,
                size: 28,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ForgeButton(
            key: const ValueKey('forge-next'),
            label: label,
            icon: icon,
            onTap: _skip,
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 58,
          child: Column(
            children: [
              const Icon(
                Icons.local_fire_department_rounded,
                color: ForgePalette.ember,
                size: 20,
              ),
              FittedBox(
                child: Text(
                  '${_kcal.round()}',
                  key: const ValueKey('forge-kcal'),
                  style: const TextStyle(
                    color: ForgePalette.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Text(
                'kcal',
                style: TextStyle(color: ForgePalette.muted, fontSize: 10.5),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One segment per work block; the current one fills with the clock.
class _Segments extends StatelessWidget {
  const _Segments({
    required this.phases,
    required this.index,
    required this.progress,
  });

  final List<_Phase> phases;
  final int index;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final current = phases[index];
    final blocks = phases.where((p) => p.kind == _Kind.work).length;
    return Row(
      children: [
        for (var b = 0; b < blocks; b++) ...[
          if (b > 0) const SizedBox(width: 5),
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0x26FFFFFF),
                borderRadius: BorderRadius.circular(2),
              ),
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: _fill(b, current),
                child: Container(
                  decoration: BoxDecoration(
                    color: ForgePalette.volt,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  double _fill(int b, _Phase current) {
    if (b < current.block) return 1;
    if (b > current.block) return 0;
    return switch (current.kind) {
      _Kind.work => progress,
      // Resting before block b, or counting in: not started yet.
      _ => 0,
    };
  }
}

class _PhaseLabel extends StatelessWidget {
  const _PhaseLabel({required this.kind});

  final _Kind kind;

  @override
  Widget build(BuildContext context) {
    final (text, color) = switch (kind) {
      _Kind.ready => ('GET READY', ForgePalette.muted),
      _Kind.work => ('WORK', ForgePalette.volt),
      _Kind.rest => ('REST', Colors.white),
    };
    return AnimatedSwitcher(
      duration: ForgeMotion.of(context, ForgeMotion.medium),
      transitionBuilder: (child, a) => FadeTransition(
        opacity: a,
        child: ScaleTransition(
          scale: Tween(
            begin: 0.6,
            end: 1.0,
          ).animate(CurvedAnimation(parent: a, curve: ForgeMotion.snap)),
          child: child,
        ),
      ),
      child: Container(
        key: ValueKey(kind),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Text(
          text,
          key: const ValueKey('forge-phase'),
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w900,
            letterSpacing: 2.4,
          ),
        ),
      ),
    );
  }
}

class _TimerRing extends StatelessWidget {
  const _TimerRing({
    required this.progress,
    required this.color,
    required this.child,
  });

  final double progress;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 236,
      child: TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: color),
        duration: ForgeMotion.of(context, ForgeMotion.medium),
        builder: (context, c, child) => CustomPaint(
          painter: _TimerPainter(progress, c ?? color),
          child: child,
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _TimerPainter extends CustomPainter {
  const _TimerPainter(this.progress, this.color);

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 12.0;
    final c = size.center(Offset.zero);
    final r = size.width / 2 - stroke;
    // Minute ticks around the dial.
    for (var i = 0; i < 60; i++) {
      final a = 2 * math.pi * i / 60 - math.pi / 2;
      final major = i % 5 == 0;
      final inner = r + stroke / 2 + (major ? 5 : 7);
      final outer = r + stroke / 2 + 11;
      canvas.drawLine(
        c + Offset(math.cos(a), math.sin(a)) * inner,
        c + Offset(math.cos(a), math.sin(a)) * outer,
        Paint()
          ..color = Colors.white.withValues(alpha: major ? 0.35 : 0.14)
          ..strokeWidth = major ? 2 : 1,
      );
    }
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = Colors.white.withValues(alpha: 0.1),
    );
    if (progress <= 0) return;
    final sweep = 2 * math.pi * progress;
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke + 10
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
    final tip = -math.pi / 2 + sweep;
    canvas.drawCircle(
      c + Offset(math.cos(tip), math.sin(tip)) * r,
      stroke * 0.32,
      Paint()..color = ForgePalette.ink,
    );
  }

  @override
  bool shouldRepaint(_TimerPainter old) =>
      old.progress != progress || old.color != color;
}

/// Exercise name and muscle group; rolls up when the block changes.
class _ExerciseTitle extends StatelessWidget {
  const _ExerciseTitle({super.key, required this.exercise});

  /// Null while resting.
  final Exercise? exercise;

  @override
  Widget build(BuildContext context) {
    final e = exercise;
    return SizedBox(
      height: 84,
      child: AnimatedSwitcher(
        duration: ForgeMotion.of(context, ForgeMotion.medium),
        // The old title is gone (out runs in reverse) before the new one
        // rolls up, so the two never overlap.
        switchInCurve: const Interval(0.4, 1, curve: ForgeMotion.emphasized),
        switchOutCurve: const Interval(0.6, 1),
        transitionBuilder: (child, a) => ClipRect(
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.6),
              end: Offset.zero,
            ).animate(a),
            child: FadeTransition(opacity: a, child: child),
          ),
        ),
        child: Column(
          key: ValueKey(e?.name ?? 'rest'),
          children: [
            Text(
              e?.name ?? 'Recover',
              key: const ValueKey('forge-exercise-name'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: ForgePalette.text,
                fontSize: 28,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              e?.muscle ?? 'Shake it out, sip water',
              style: const TextStyle(color: ForgePalette.muted, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpNext extends StatelessWidget {
  const _UpNext({required this.exercise});

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('forge-up-next'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0x26FFFFFF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x40FFFFFF)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(exercise.icon, color: ForgePalette.rest, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'UP NEXT',
                  style: TextStyle(
                    color: Color(0xCCFFFFFF),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                  ),
                ),
                Text(
                  exercise.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${exercise.target} · ${exercise.work}s',
            style: const TextStyle(
              color: Color(0xDDFFFFFF),
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeartCard extends StatelessWidget {
  const _HeartCard({required this.bpm, required this.beats});

  final double bpm;
  final double beats;

  /// Heart-rate zone for a 30-year-old (max ≈ 190).
  static (String, Color) _zone(double bpm) {
    final pct = bpm / 190;
    if (pct < 0.6) return ('Zone 1 · Warm-up', ForgePalette.aqua);
    if (pct < 0.7) return ('Zone 2 · Easy', ForgePalette.aqua);
    if (pct < 0.8) return ('Zone 3 · Aerobic', ForgePalette.volt);
    if (pct < 0.9) return ('Zone 4 · Threshold', ForgePalette.ember);
    return ('Zone 5 · Max', ForgePalette.ember);
  }

  @override
  Widget build(BuildContext context) {
    final (zone, color) = _zone(bpm);
    // The heart swells on each beat.
    final beat = beats % 1;
    final swell = beat < 0.15 ? math.sin(beat / 0.15 * math.pi) : 0.0;
    return Container(
      height: 78,
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      decoration: BoxDecoration(
        color: const Color(0x1AFFFFFF),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0x26FFFFFF)),
      ),
      child: Row(
        children: [
          Transform.scale(
            scale: 1 + 0.2 * swell,
            child: const Icon(
              Icons.favorite_rounded,
              color: ForgePalette.ember,
              size: 26,
            ),
          ),
          const SizedBox(width: 10),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '${bpm.round()}',
                    key: const ValueKey('forge-bpm'),
                    style: const TextStyle(
                      color: ForgePalette.text,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const Text(
                    ' bpm',
                    style: TextStyle(color: ForgePalette.muted, fontSize: 12),
                  ),
                ],
              ),
              AnimatedDefaultTextStyle(
                duration: ForgeMotion.of(context, ForgeMotion.medium),
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
                child: Text(zone),
              ),
            ],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ForgeHeartLine(phase: beats, color: color),
          ),
        ],
      ),
    );
  }
}

/// Count-in: each number punches in large and settles, then fades.
class _CountIn extends StatelessWidget {
  const _CountIn({required this.clock});

  final Animation<double> clock;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: clock,
        builder: (context, _) {
          final pos = clock.value * 3;
          final n = 3 - pos.floor().clamp(0, 2);
          final local = pos - pos.floor();
          final punch = Curves.easeOutBack.transform(
            (local / 0.35).clamp(0.0, 1.0),
          );
          final fade = local < 0.75 ? 1.0 : 1 - (local - 0.75) / 0.25;
          return ColoredBox(
            color: ForgePalette.ink.withValues(alpha: 0.78),
            child: Center(
              child: Opacity(
                opacity: fade.clamp(0.0, 1.0),
                child: Transform.scale(
                  scale: 1.8 - 0.8 * punch,
                  child: Text(
                    '$n',
                    key: const ValueKey('forge-countin'),
                    style: const TextStyle(
                      color: ForgePalette.volt,
                      fontSize: 180,
                      fontWeight: FontWeight.w900,
                      height: 1,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// "GO" bursts and fades over the first moment of the first block.
class _GoFlash extends StatelessWidget {
  const _GoFlash({required this.clock, required this.seconds});

  final Animation<double> clock;
  final int seconds;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: clock,
        builder: (context, _) {
          final t = (clock.value * seconds / 0.8).clamp(0.0, 1.0);
          if (t >= 1) return const SizedBox.shrink();
          return Center(
            child: Opacity(
              opacity: 1 - t,
              child: Transform.scale(
                scale: 1 + 1.2 * Curves.easeOutCubic.transform(t),
                child: const Text(
                  'GO',
                  style: TextStyle(
                    color: ForgePalette.volt,
                    fontSize: 120,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -4,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
