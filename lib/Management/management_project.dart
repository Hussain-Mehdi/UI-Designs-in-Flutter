import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'management_home.dart';
import 'management_model.dart';
import 'management_schedule.dart';
import 'management_style.dart';

/// A project: navy header with a progress ring, then team, tasks you can
/// tick off and the project's upcoming meetings.
class ProjectPage extends StatelessWidget {
  const ProjectPage({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: MgmtPalette.page,
      body: ValueListenableBuilder<List<Project>>(
        valueListenable: MgmtStore.projects,
        builder: (context, _, _) {
          final p = MgmtStore.project(projectId);
          return Column(
            children: [
              Expanded(
                child: ListView(
                  key: const ValueKey('mgmt-project-scroll'),
                  padding: EdgeInsets.zero,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _Header(project: p, top: pad.top),
                    const SizedBox(height: 22),
                    const _Title('Team', delay: 260),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 92,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          for (final (i, id) in p.team.indexed)
                            MgmtEntrance(
                              delay: Duration(milliseconds: 320 + 60 * i),
                              offset: const Offset(30, 0),
                              child: _Member(person: personById(id)),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _TasksHeader(project: p),
                    const SizedBox(height: 6),
                    for (final (i, t) in p.tasks.indexed)
                      MgmtEntrance(
                        delay: Duration(milliseconds: 420 + 60 * i),
                        child: _TaskRow(project: p, task: t),
                      ),
                    const SizedBox(height: 18),
                    const _Title('Meetings', delay: 520),
                    const SizedBox(height: 8),
                    ValueListenableBuilder<List<Meeting>>(
                      valueListenable: MgmtStore.meetings,
                      builder: (context, _, _) {
                        final list = MgmtStore.forProject(p.id);
                        if (list.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.fromLTRB(20, 4, 20, 0),
                            child: Text(
                              'No meetings scheduled yet.',
                              style: TextStyle(
                                fontSize: 13,
                                color: MgmtPalette.grey,
                              ),
                            ),
                          );
                        }
                        return Column(
                          children: [
                            for (final (i, m) in list.indexed)
                              MgmtEntrance(
                                key: ValueKey('pm-${m.id}'),
                                delay: Duration(milliseconds: 560 + 60 * i),
                                child: _MeetingRow(meeting: m),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  math.max(pad.bottom, 16),
                ),
                decoration: BoxDecoration(
                  color: MgmtPalette.page,
                  boxShadow: [
                    BoxShadow(
                      color: MgmtPalette.navy.withValues(alpha: 0.06),
                      blurRadius: 20,
                      offset: const Offset(0, -6),
                    ),
                  ],
                ),
                child: MgmtPressable(
                  key: const ValueKey('mgmt-project-schedule'),
                  onTap: () => showScheduleSheet(context, projectId: p.id),
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: MgmtPalette.navy,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.event_available_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Schedule meeting',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.project, required this.top});

  final Project project;
  final double top;

  @override
  Widget build(BuildContext context) {
    final p = project;
    final left = p.due.difference(dateOnly(MgmtClock.now())).inDays;
    return Container(
      padding: EdgeInsets.fromLTRB(8, top + 4, 20, 24),
      decoration: const BoxDecoration(
        color: MgmtPalette.deep,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                key: const ValueKey('mgmt-project-back'),
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              ),
              const Expanded(
                child: Center(
                  child: Text(
                    'Project',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              IconButton(
                key: const ValueKey('mgmt-project-more'),
                onPressed: () => showProjectActions(context, p),
                icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(p.icon, color: Colors.white, size: 26),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        p.name,
                        key: const ValueKey('mgmt-project-name'),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Due ${dayLabel(p.due)} · $left days left',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.75),
                        ),
                      ),
                      const SizedBox(height: 10),
                      AnimatedSwitcher(
                        duration: MgmtMotion.of(context, MgmtMotion.medium),
                        transitionBuilder: (child, a) => ScaleTransition(
                          scale: CurvedAnimation(
                            parent: a,
                            curve: Curves.easeOutBack,
                          ),
                          child: child,
                        ),
                        child: _StatusPill(
                          key: ValueKey(p.status),
                          status: p.status,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ProgressRing(value: p.progress, size: 96),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              p.summary,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: Colors.white.withValues(alpha: 0.82),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final done = status == 'Complete';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: done
            ? MgmtPalette.success
            : Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (done) ...[
            const Icon(Icons.check_rounded, size: 14, color: Colors.white),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              status,
              key: const ValueKey('mgmt-project-status'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A ring that sweeps to [value] with the percentage counting up inside.
class ProgressRing extends StatelessWidget {
  const ProgressRing({super.key, required this.value, this.size = 96});

  final double value;
  final double size;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: MgmtMotion.of(context, const Duration(milliseconds: 1100)),
      curve: MgmtMotion.emphasized,
      builder: (context, v, _) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RingPainter(v),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${(v * 100).round()}%',
                  key: const ValueKey('mgmt-project-percent'),
                  style: TextStyle(
                    fontSize: size * 0.22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'done',
                  style: TextStyle(
                    fontSize: size * 0.11,
                    color: Colors.white.withValues(alpha: 0.7),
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

class _RingPainter extends CustomPainter {
  const _RingPainter(this.v);

  final double v;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 8.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = Colors.white.withValues(alpha: 0.15),
    );
    if (v <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * v.clamp(0.0, 1.0),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = v >= 1 ? MgmtPalette.success : Colors.white,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.v != v;
}

class _Title extends StatelessWidget {
  const _Title(this.text, {required this.delay});

  final String text;
  final int delay;

  @override
  Widget build(BuildContext context) {
    return MgmtEntrance(
      delay: Duration(milliseconds: delay),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: MgmtPalette.navy,
          ),
        ),
      ),
    );
  }
}

class _Member extends StatelessWidget {
  const _Member({required this.person});

  final Person person;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      child: Column(
        children: [
          Avatar(person: person, size: 52),
          const SizedBox(height: 6),
          Text(
            person.first,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: MgmtPalette.navy,
            ),
          ),
          Text(
            person.role,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 10, color: MgmtPalette.grey),
          ),
        ],
      ),
    );
  }
}

class _TasksHeader extends StatelessWidget {
  const _TasksHeader({required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    return MgmtEntrance(
      delay: const Duration(milliseconds: 380),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            const Expanded(
              child: Text(
                'Tasks',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: MgmtPalette.navy,
                ),
              ),
            ),
            AnimatedSwitcher(
              duration: MgmtMotion.of(context, MgmtMotion.quick),
              transitionBuilder: (child, a) => FadeTransition(
                opacity: a,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, 0.5),
                    end: Offset.zero,
                  ).animate(a),
                  child: child,
                ),
              ),
              child: Text(
                '${project.doneCount}/${project.tasks.length}',
                key: ValueKey('tasks-${project.doneCount}'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: MgmtPalette.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({required this.project, required this.task});

  final Project project;
  final Task task;

  @override
  Widget build(BuildContext context) {
    final d = MgmtMotion.of(context, const Duration(milliseconds: 260));
    final done = task.done;
    return MgmtPressable(
      key: ValueKey('mgmt-task-${task.id}'),
      scale: 0.98,
      onTap: () {
        HapticFeedback.selectionClick();
        MgmtStore.toggleTask(project.id, task.id);
      },
      child: AnimatedContainer(
        duration: d,
        margin: const EdgeInsets.fromLTRB(16, 5, 16, 5),
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        decoration: BoxDecoration(
          color: done ? MgmtPalette.field : MgmtPalette.tile,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: d,
              curve: Curves.easeOutBack,
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? MgmtPalette.success : Colors.transparent,
                border: Border.all(
                  color: done ? MgmtPalette.success : MgmtPalette.navy,
                  width: 2,
                ),
              ),
              child: AnimatedScale(
                scale: done ? 1 : 0,
                duration: d,
                curve: Curves.easeOutBack,
                child: const Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AnimatedDefaultTextStyle(
                duration: d,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: done ? MgmtPalette.grey : MgmtPalette.navy,
                  decoration: done
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                  decorationColor: MgmtPalette.grey,
                ),
                child: Text(task.title),
              ),
            ),
            Avatar(person: personById(task.owner), size: 26),
          ],
        ),
      ),
    );
  }
}

class _MeetingRow extends StatelessWidget {
  const _MeetingRow({required this.meeting});

  final Meeting meeting;

  @override
  Widget build(BuildContext context) {
    final m = meeting;
    final now = MgmtClock.now();
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 5, 16, 5),
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: MgmtPalette.line, width: 1.5),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                weekdayLabel(m.start).toUpperCase(),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: MgmtPalette.grey,
                ),
              ),
              Text(
                '${m.start.day}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: MgmtPalette.navy,
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: MgmtPalette.navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${timeLabel(m.start)} · ${countdown(m, now)}',
                  style: const TextStyle(fontSize: 12, color: MgmtPalette.grey),
                ),
              ],
            ),
          ),
          Builder(
            builder: (b) => MgmtPressable(
              key: ValueKey('mgmt-project-join-${m.id}'),
              onTap: () => joinMeeting(b, m),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: MgmtPalette.navy,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Join',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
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

/// The ⋮ sheet for a project: open, schedule a meeting, mark complete.
Future<void> showProjectActions(
  BuildContext context,
  Project project, {
  VoidCallback? onOpen,
}) => showModalBottomSheet<void>(
  context: context,
  backgroundColor: Colors.transparent,
  barrierColor: MgmtPalette.callBg.withValues(alpha: 0.4),
  builder: (sheet) {
    final pad = MediaQuery.paddingOf(sheet);
    return ValueListenableBuilder<List<Project>>(
      valueListenable: MgmtStore.projects,
      builder: (sheet, _, _) {
        final p = MgmtStore.project(project.id);
        void then(VoidCallback f) {
          Navigator.of(sheet).pop();
          f();
        }

        return Container(
          key: const ValueKey('mgmt-actions'),
          padding: EdgeInsets.fromLTRB(16, 10, 16, math.max(pad.bottom, 16)),
          decoration: const BoxDecoration(
            color: MgmtPalette.page,
            borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: MgmtPalette.line,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: MgmtPalette.tile,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(p.icon, color: MgmtPalette.navy),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: MgmtPalette.navy,
                          ),
                        ),
                        const SizedBox(height: 6),
                        MgmtProgressBar(value: p.progress),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${(p.progress * 100).round()}%',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: MgmtPalette.navy,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (onOpen != null)
                _Action(
                  key: const ValueKey('mgmt-action-open'),
                  icon: Icons.open_in_full_rounded,
                  label: 'Open project',
                  onTap: () => then(onOpen),
                ),
              _Action(
                key: const ValueKey('mgmt-action-schedule'),
                icon: Icons.event_available_rounded,
                label: 'Schedule meeting',
                onTap: () =>
                    then(() => showScheduleSheet(context, projectId: p.id)),
              ),
              _Action(
                key: const ValueKey('mgmt-action-complete'),
                icon: p.complete
                    ? Icons.verified_rounded
                    : Icons.task_alt_rounded,
                label: p.complete ? 'Completed' : 'Mark as complete',
                color: MgmtPalette.success,
                onTap: p.complete
                    ? null
                    : () {
                        HapticFeedback.mediumImpact();
                        MgmtStore.complete(p.id);
                      },
              ),
            ],
          ),
        );
      },
    );
  },
);

class _Action extends StatelessWidget {
  const _Action({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = MgmtPalette.navy,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return MgmtPressable(
      onTap: onTap,
      child: AnimatedOpacity(
        opacity: onTap == null ? 0.6 : 1,
        duration: MgmtMotion.of(context, MgmtMotion.quick),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Row(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: 14),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: MgmtPalette.navy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
