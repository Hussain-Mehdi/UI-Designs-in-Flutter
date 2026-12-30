import 'package:flutter/material.dart';

import 'forge_model.dart';
import 'forge_style.dart';
import 'forge_transitions.dart';
import 'forge_workout.dart';

/// Program detail. Opens out of its card (see [forgeFrameRoute]); the photo
/// header drifts with scroll, stats count up and the session's blocks
/// cascade in. "Start" floods the screen into the live workout.
class ForgeProgramPage extends StatefulWidget {
  const ForgeProgramPage({super.key, required this.program});

  final Program program;

  @override
  State<ForgeProgramPage> createState() => _ForgeProgramPageState();
}

class _ForgeProgramPageState extends State<ForgeProgramPage> {
  final ScrollController _scroll = ScrollController();
  final GlobalKey _startKey = GlobalKey();

  Program get p => widget.program;

  static const double _headerHeight = 460;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _start() {
    final box = _startKey.currentContext!.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(box.size.center(Offset.zero));
    Navigator.of(context)
        .push(forgeFloodRoute<void>(ForgeWorkout(program: p), origin: origin));
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final session = p.sessionSeconds;
    return Scaffold(
      backgroundColor: ForgePalette.ink,
      body: Stack(
        children: [
          CustomScrollView(
            key: const ValueKey('forge-program-scroll'),
            controller: _scroll,
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _header(context)),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                sliver: SliverList.list(
                  children: [
                    ForgeEntrance(
                      delay: const Duration(milliseconds: 360),
                      child: _StatsRow(program: p),
                    ),
                    const SizedBox(height: 22),
                    ForgeEntrance(
                      delay: const Duration(milliseconds: 430),
                      child: Text(
                        p.about,
                        style: const TextStyle(
                          color: ForgePalette.muted,
                          fontSize: 14.5,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),
                    ForgeEntrance(
                      delay: const Duration(milliseconds: 480),
                      child: ForgeSectionHeader(
                        title: "Today's session",
                        trailing: Text(
                          '${p.exercises.length} blocks · '
                          '${forgeClock(session)}',
                          style: const TextStyle(color: ForgePalette.muted),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, pad.bottom + 110),
                sliver: SliverList.builder(
                  itemCount: p.exercises.length,
                  itemBuilder: (context, i) => ForgeEntrance(
                    delay: Duration(milliseconds: 540 + 80 * i),
                    offset: const Offset(0, 30),
                    child: _BlockRow(index: i, exercise: p.exercises[i]),
                  ),
                ),
              ),
            ],
          ),
          // Top bar: gains a solid backdrop and title once the photo is gone.
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: AnimatedBuilder(
              animation: _scroll,
              builder: (context, _) {
                final off = _scroll.hasClients ? _scroll.offset : 0.0;
                final solid = ((off - 260) / 120).clamp(0.0, 1.0);
                return Container(
                  padding: EdgeInsets.fromLTRB(16, pad.top + 6, 16, 10),
                  color: ForgePalette.ink.withValues(alpha: 0.94 * solid),
                  child: Row(
                    children: [
                      ForgeIconButton(
                        key: const ValueKey('forge-program-back'),
                        icon: Icons.arrow_back_rounded,
                        onTap: () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Opacity(
                          opacity: solid,
                          child: Text(
                            p.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: ForgePalette.text,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(20, 28, 20, pad.bottom + 16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x000A0B0D), ForgePalette.ink],
                  stops: [0, 0.45],
                ),
              ),
              child: ForgeEntrance(
                delay: const Duration(milliseconds: 620),
                offset: const Offset(0, 40),
                child: KeyedSubtree(
                  key: const ValueKey('forge-start'),
                  child: ForgeButton(
                    key: _startKey,
                    label: 'Start session',
                    icon: Icons.play_arrow_rounded,
                    onTap: _start,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    return SizedBox(
      height: _headerHeight,
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          AnimatedBuilder(
            animation: _scroll,
            builder: (context, child) {
              final off = _scroll.hasClients ? _scroll.offset : 0.0;
              // Scrolling up: the photo lags behind (parallax). Pulling
              // down: it stretches to fill the overscroll.
              final stretch = off < 0 ? 1 + (-off / _headerHeight) : 1.0;
              return Transform.translate(
                offset: Offset(0, off > 0 ? off * 0.45 : off),
                child: Transform.scale(
                  scale: stretch,
                  alignment: Alignment.bottomCenter,
                  child: child,
                ),
              );
            },
            child: Image(
              image: forgePhoto(p.photo),
              fit: BoxFit.cover,
              alignment: p.focal,
              gaplessPlayback: true,
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x660A0B0D),
                  Color(0x000A0B0D),
                  Color(0xB30A0B0D),
                  ForgePalette.ink,
                ],
                stops: [0, 0.25, 0.72, 1],
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ForgeEntrance(
                  delay: const Duration(milliseconds: 220),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      ForgeTag(p.focus.toUpperCase()),
                      ForgeTag(p.level.toUpperCase(), color: ForgePalette.text),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                ForgeEntrance(
                  delay: const Duration(milliseconds: 270),
                  child: Text(
                    p.title,
                    key: const ValueKey('forge-program-title'),
                    style: const TextStyle(
                      color: ForgePalette.text,
                      fontSize: 38,
                      height: 1.02,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ForgeEntrance(
                  delay: const Duration(milliseconds: 320),
                  child: Row(
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        decoration: const BoxDecoration(
                          color: ForgePalette.raised,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          p.coach.split(' ').map((w) => w[0]).join(),
                          style: const TextStyle(
                            color: ForgePalette.volt,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Coached by ${p.coach}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: ForgePalette.text,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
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

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.program});

  final Program program;

  @override
  Widget build(BuildContext context) {
    final p = program;
    final cells = [
      ('Weeks', p.weeks, ''),
      ('Per day', p.minutes, 'min'),
      ('Burn', p.kcal, 'kcal'),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: ForgePalette.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: ForgePalette.line),
      ),
      child: Row(
        children: [
          for (final (i, (label, value, unit)) in cells.indexed) ...[
            if (i > 0)
              Container(width: 1, height: 34, color: ForgePalette.line),
            Expanded(
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        ForgeCountUp(
                          value: value.toDouble(),
                          delay: const Duration(milliseconds: 420),
                          format: (v) => '${v.round()}',
                          style: const TextStyle(
                            color: ForgePalette.text,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        if (unit.isNotEmpty)
                          Text(
                            ' $unit',
                            style: const TextStyle(
                              color: ForgePalette.muted,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label.toUpperCase(),
                    style: const TextStyle(
                      color: ForgePalette.faint,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BlockRow extends StatelessWidget {
  const _BlockRow({required this.index, required this.exercise});

  final int index;
  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final e = exercise;
    return Container(
      key: ValueKey('forge-block-$index'),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ForgePalette.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ForgePalette.line),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: ForgePalette.raised,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(e.icon, color: ForgePalette.volt, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  e.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ForgePalette.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${e.target} · ${e.muscle}',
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
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${e.work}s',
                style: const TextStyle(
                  color: ForgePalette.text,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '${e.rest}s rest',
                style: const TextStyle(color: ForgePalette.faint, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
