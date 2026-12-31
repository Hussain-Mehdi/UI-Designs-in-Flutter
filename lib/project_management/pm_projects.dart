import 'package:flutter/material.dart';

import 'pm_model.dart';
import 'pm_style.dart';
import 'pm_transitions.dart';

enum ProjectFilter {
  all('All'),
  active('Active'),
  soon('Due soon'),
  done('Done');

  const ProjectFilter(this.label);

  final String label;

  bool test(PmProject p) => switch (this) {
    ProjectFilter.all => true,
    ProjectFilter.active => !p.complete,
    ProjectFilter.soon => !p.complete && p.dueInDays <= 3,
    ProjectFilter.done => p.complete,
  };
}

/// The original white sheet with elliptical shoulders, holding the
/// "Active Projects" header, a filter bar and the project cards.
class ActiveProjects extends StatefulWidget {
  const ActiveProjects({
    super.key,
    required this.projects,
    required this.query,
    required this.all,
    required this.onToggleAll,
    required this.onOpen,
  });

  /// Projects that match the search, before filtering.
  final List<PmProject> projects;
  final String query;
  final bool all;
  final VoidCallback onToggleAll;
  final void Function(PmProject project, Rect origin) onOpen;

  @override
  State<ActiveProjects> createState() => _ActiveProjectsState();
}

class _ActiveProjectsState extends State<ActiveProjects> {
  ProjectFilter _filter = ProjectFilter.all;
  int _direction = 1;
  final DateTime _shownAt = DateTime.now();

  void _pick(ProjectFilter f) {
    if (f == _filter) return;
    setState(() {
      _direction = f.index > _filter.index ? 1 : -1;
      _filter = f;
    });
  }

  /// Cards wait for the sheet to land on first show; later lists deal in
  /// straight away.
  Duration get _base =>
      DateTime.now().difference(_shownAt).inMilliseconds < 1200
      ? const Duration(milliseconds: 460)
      : const Duration(milliseconds: 40);

  @override
  Widget build(BuildContext context) {
    final searching = widget.query.isNotEmpty;
    final filtered = widget.projects.where(_filter.test).toList();
    final shown = searching || widget.all
        ? filtered
        : filtered.take(4).toList();
    final listKey = '${_filter.name}|${widget.query}';
    final base = _base;

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.elliptical(50, 50),
          topRight: Radius.elliptical(50, 50),
        ),
        color: Colors.white,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(
              top: 18,
              left: 30,
              right: 30,
              bottom: 2,
            ),
            child: PmSectionHeader(
              title: searching ? 'Results' : 'Active Projects',
              action: widget.all ? 'Show less' : 'See All',
              actionKey: const ValueKey('pm-projects-all'),
              onAction: searching ? null : widget.onToggleAll,
            ),
          ),
          _FilterBar(
            value: _filter,
            counts: {
              for (final f in ProjectFilter.values)
                f: widget.projects.where(f.test).length,
            },
            onPick: _pick,
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: PmMotion.of(context, const Duration(milliseconds: 420)),
              switchInCurve: PmMotion.emphasized,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, a) {
                final incoming = child.key == ValueKey(listKey);
                final dx = _direction * (incoming ? 0.08 : -0.08);
                return FadeTransition(
                  opacity: a,
                  child: SlideTransition(
                    position: Tween(
                      begin: Offset(dx, 0),
                      end: Offset.zero,
                    ).animate(a),
                    child: child,
                  ),
                );
              },
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.topCenter,
                children: [...previous, ?current],
              ),
              child: KeyedSubtree(
                key: ValueKey(listKey),
                child: shown.isEmpty
                    ? _Empty(filter: _filter, query: widget.query)
                    : ListView(
                        key: const ValueKey('pm-projects-scroll'),
                        padding: EdgeInsets.only(
                          top: 4,
                          bottom: MediaQuery.paddingOf(context).bottom + 16,
                        ),
                        children: [
                          for (var i = 0; i < shown.length; i++)
                            ProjectCard(
                              key: ValueKey('pm-project-${shown[i].id}'),
                              project: shown[i],
                              delay:
                                  base +
                                  Duration(milliseconds: 85 * i.clamp(0, 4)),
                              onOpen: (rect) => widget.onOpen(shown[i], rect),
                            ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.value,
    required this.counts,
    required this.onPick,
  });

  final ProjectFilter value;
  final Map<ProjectFilter, int> counts;
  final ValueChanged<ProjectFilter> onPick;

  @override
  Widget build(BuildContext context) {
    final ms = PmMotion.of(context, const Duration(milliseconds: 280));
    return SizedBox(
      height: 50,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
        child: Row(
          children: [
            for (final f in ProjectFilter.values)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: PmPressable(
                  key: ValueKey('pm-filter-${f.name}'),
                  onTap: () => onPick(f),
                  scale: 0.92,
                  child: AnimatedContainer(
                    duration: ms,
                    curve: PmMotion.emphasized,
                    padding: const EdgeInsets.only(left: 13, right: 5),
                    decoration: BoxDecoration(
                      color: f == value
                          ? PmPalette.ink
                          : const Color(0xFFF6F3F1),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: f == value
                          ? [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.16),
                                blurRadius: 12,
                                offset: const Offset(0, 5),
                              ),
                            ]
                          : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedDefaultTextStyle(
                          duration: ms,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: f == value ? Colors.white : PmPalette.body,
                          ),
                          child: Text(f.label),
                        ),
                        const SizedBox(width: 6),
                        AnimatedContainer(
                          duration: ms,
                          constraints: const BoxConstraints(minWidth: 22),
                          height: 22,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: f == value
                                ? Colors.white.withValues(alpha: 0.18)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: RollText(
                            '${counts[f] ?? 0}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: f == value ? Colors.white : PmPalette.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.filter, required this.query});

  final ProjectFilter filter;
  final String query;

  @override
  Widget build(BuildContext context) {
    final (icon, title, sub) = query.isNotEmpty
        ? (
            Icons.search_off_rounded,
            'No projects match “$query”',
            'Try a client, project or task name.',
          )
        : switch (filter) {
            ProjectFilter.done => (
              Icons.flag_outlined,
              'Nothing finished yet',
              'Tick every plan in a project to close it.',
            ),
            ProjectFilter.soon => (
              Icons.event_available_rounded,
              'Nothing due soon',
              'No deadlines in the next three days.',
            ),
            _ => (
              Icons.celebration_outlined,
              'All projects complete',
              'Every plan is done.',
            ),
          };
    return PmEntrance(
      offset: const Offset(0, 14),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(30, 28, 30, 0),
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: Color(0xFFF6F3F1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 28, color: PmPalette.soft),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              key: const ValueKey('pm-empty'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: PmPalette.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              sub,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: PmPalette.soft),
            ),
          ],
        ),
      ),
    );
  }
}

/// A project card: pastel icon tile, client and title, an accent progress
/// bar that fills once the card lands, a deadline chip and the team.
class ProjectCard extends StatelessWidget {
  const ProjectCard({
    super.key,
    required this.project,
    this.onOpen,
    this.still = false,
    this.delay = Duration.zero,
  });

  final PmProject project;
  final ValueChanged<Rect>? onOpen;

  /// A static copy, without its own surface, used inside the open transition.
  final bool still;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final content = _CardContent(project: project, still: still, delay: delay);
    if (still) return content;
    return PmEntrance(
      delay: delay,
      offset: const Offset(0, 44),
      scale: 0.94,
      duration: const Duration(milliseconds: 720),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
        child: Builder(
          builder: (inner) => _CardSurface(
            project: project,
            onTap: onOpen == null ? null : () => onOpen!(globalRect(inner)),
            child: content,
          ),
        ),
      ),
    );
  }
}

class _CardSurface extends StatefulWidget {
  const _CardSurface({
    required this.project,
    required this.onTap,
    required this.child,
  });

  final PmProject project;
  final VoidCallback? onTap;
  final Widget child;

  @override
  State<_CardSurface> createState() => _CardSurfaceState();
}

class _CardSurfaceState extends State<_CardSurface> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.project;
    final ms = PmMotion.of(context, const Duration(milliseconds: 160));
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.975 : 1,
        duration: ms,
        curve: Curves.easeOut,
        child: ValueListenableBuilder<Set<String>>(
          valueListenable: PmStore.fresh,
          builder: (context, fresh, child) {
            final glow = fresh.contains(p.id);
            if (glow) {
              Future.delayed(const Duration(milliseconds: 1600), () {
                PmStore.seen(p.id);
              });
            }
            return AnimatedContainer(
              duration: PmMotion.of(context, const Duration(milliseconds: 420)),
              decoration: BoxDecoration(
                color: glow
                    ? Color.lerp(Colors.white, p.color, 0.35)
                    : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: glow ? p.accent : const Color(0xFFEFEAE7),
                  width: glow ? 1.4 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF3D3733)
                        .withValues(alpha: _down ? 0.04 : 0.07),
                    blurRadius: _down ? 8 : 22,
                    offset: Offset(0, _down ? 3 : 10),
                  ),
                ],
              ),
              child: child,
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}

class _CardContent extends StatelessWidget {
  const _CardContent({
    required this.project,
    required this.still,
    required this.delay,
  });

  final PmProject project;
  final bool still;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final p = project;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: p.color,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(p.icon, color: p.accent, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.client,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: PmPalette.grey,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      p.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: PmPalette.title,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _HoursPill(project: p, still: still),
            ],
          ),
          const SizedBox(height: 16),
          _Armed(
            delay: still
                ? Duration.zero
                : delay + const Duration(milliseconds: 320),
            instant: still,
            builder: (context, armed) {
              final value = armed ? p.progress : 0.0;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Progress',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: PmPalette.soft,
                        ),
                      ),
                      const Spacer(),
                      CountUp(
                        value: value * 100,
                        duration: still
                            ? Duration.zero
                            : const Duration(milliseconds: 1000),
                        format: (v) => '${v.round()}%',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: p.complete ? PmPalette.success : PmPalette.ink,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _AccentBar(
                    value: value,
                    color: p.complete ? PmPalette.success : p.accent,
                    track: p.color.withValues(alpha: 0.7),
                    instant: still,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Flexible(
                flex: 4,
                child: _DueChip(project: p, still: still),
              ),
              const SizedBox(width: 10),
              const Icon(
                Icons.task_alt_rounded,
                size: 15,
                color: PmPalette.grey,
              ),
              const SizedBox(width: 4),
              Text(
                '${p.done}/${p.tasks.length}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: PmPalette.soft,
                ),
              ),
              const Spacer(),
              AvatarStack(p.team, radius: 11, max: 3),
            ],
          ),
        ],
      ),
    );
  }
}

/// Flips from false to true after [delay], so a value can animate in once
/// its card has landed.
class _Armed extends StatefulWidget {
  const _Armed({
    required this.delay,
    required this.builder,
    this.instant = false,
  });

  final Duration delay;
  final bool instant;
  final Widget Function(BuildContext context, bool armed) builder;

  @override
  State<_Armed> createState() => _ArmedState();
}

class _ArmedState extends State<_Armed> {
  bool _armed = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (widget.instant || PmMotion.reduced(context)) {
      _armed = true;
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) setState(() => _armed = true);
      });
    }
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _armed);
}

class _AccentBar extends StatelessWidget {
  const _AccentBar({
    required this.value,
    required this.color,
    required this.track,
    this.instant = false,
  });

  final double value;
  final Color color;
  final Color track;
  final bool instant;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value.clamp(0.0, 1.0)),
      duration: instant
          ? Duration.zero
          : PmMotion.of(context, const Duration(milliseconds: 1000)),
      curve: PmMotion.emphasized,
      builder: (context, v, _) => SizedBox(
        height: 6,
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: track,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
            FractionallySizedBox(
              widthFactor: v,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color.withValues(alpha: 0.65), color],
                  ),
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.35),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Remaining hours in a soft pill, or a pulsing "Live" while tracking.
class _HoursPill extends StatelessWidget {
  const _HoursPill({required this.project, required this.still});

  final PmProject project;
  final bool still;

  @override
  Widget build(BuildContext context) {
    Widget pill(bool live) => AnimatedContainer(
      duration: PmMotion.of(context, const Duration(milliseconds: 260)),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: live
            ? PmPalette.urgent.withValues(alpha: 0.1)
            : const Color(0xFFF6F3F1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: AnimatedSwitcher(
        duration: PmMotion.of(context, const Duration(milliseconds: 260)),
        child: live
            ? const Row(
                key: ValueKey('live'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  PmPulseDot(),
                  SizedBox(width: 5),
                  Text(
                    'Live',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: PmPalette.urgent,
                    ),
                  ),
                ],
              )
            : Row(
                key: const ValueKey('hours'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    size: 13,
                    color: PmPalette.soft,
                  ),
                  const SizedBox(width: 4),
                  RollText(
                    hoursLabel(project.remainingMinutes),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: PmPalette.body,
                    ),
                  ),
                ],
              ),
      ),
    );
    if (still) return pill(false);
    return ValueListenableBuilder<String?>(
      valueListenable: PmStore.tracking,
      builder: (context, tracking, _) => pill(tracking == project.id),
    );
  }
}

class _DueChip extends StatelessWidget {
  const _DueChip({required this.project, required this.still});

  final PmProject project;
  final bool still;

  @override
  Widget build(BuildContext context) {
    final p = project;
    final urgent = !p.complete && p.dueInDays <= 0;
    final (Color bg, Color fg, IconData icon) = p.complete
        ? (
            PmPalette.success.withValues(alpha: 0.1),
            PmPalette.success,
            Icons.check_circle_rounded,
          )
        : urgent
        ? (
            PmPalette.urgent.withValues(alpha: 0.1),
            PmPalette.urgent,
            Icons.error_outline_rounded,
          )
        : (const Color(0xFFF6F3F1), PmPalette.title, Icons.event_rounded);
    return AnimatedContainer(
      duration: PmMotion.of(context, const Duration(milliseconds: 300)),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (urgent && !still) ...[
            const PmPulseDot(),
            const SizedBox(width: 5),
          ] else ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              p.complete ? 'Completed' : dueLabel(p.dueInDays),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A red dot with a soft ring that breathes outwards.
class PmPulseDot extends StatefulWidget {
  const PmPulseDot({super.key});

  @override
  State<PmPulseDot> createState() => _PmPulseDotState();
}

class _PmPulseDotState extends State<PmPulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (PmMotion.reduced(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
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
      builder: (context, _) => SizedBox(
        width: 14,
        height: 14,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 6 + 8 * _c.value,
              height: 6 + 8 * _c.value,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: PmPalette.urgent.withValues(
                  alpha: 0.35 * (1 - _c.value),
                ),
              ),
            ),
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: PmPalette.urgent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
