import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'pm_model.dart';
import 'pm_style.dart';

/// A white sheet with the app's handle and a staggered entrance.
Future<T?> showPmSheet<T>(
  BuildContext context, {
  required Key key,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    barrierColor: Colors.black.withValues(alpha: 0.28),
    sheetAnimationStyle: AnimationStyle(
      duration: const Duration(milliseconds: 520),
      reverseDuration: const Duration(milliseconds: 320),
      curve: PmMotion.emphasized,
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.elliptical(30, 30)),
    ),
    builder: (context) => KeyedSubtree(
      key: key,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            height: 3,
            width: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: const Color(0xFFA5A5A5),
            ),
          ),
          Flexible(child: builder(context)),
        ],
      ),
    ),
  );
}

Widget _rise(int i, Widget child) => PmEntrance(
  delay: Duration(milliseconds: 80 + i * 55),
  offset: const Offset(0, 18),
  child: child,
);

class _SheetTitle extends StatelessWidget {
  const _SheetTitle(this.title, {this.subtitle, this.trailing});

  final String title;
  final Widget? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: PmPalette.ink,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  DefaultTextStyle.merge(
                    style: const TextStyle(
                      fontSize: 13,
                      color: PmPalette.soft,
                      fontWeight: FontWeight.w600,
                    ),
                    child: subtitle!,
                  ),
                ],
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// A black pill button that can morph into a confirmation.
class PmButton extends StatelessWidget {
  const PmButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.dark = true,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final fg = dark ? Colors.white : PmPalette.ink;
    return PmPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: PmMotion.of(context, const Duration(milliseconds: 260)),
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: dark
              ? (enabled ? Colors.black : const Color(0xFFBDBDBD))
              : PmPalette.chip,
          borderRadius: BorderRadius.circular(14),
        ),
        child: AnimatedSwitcher(
          duration: PmMotion.of(context, const Duration(milliseconds: 260)),
          transitionBuilder: (c, a) => FadeTransition(
            opacity: a,
            child: ScaleTransition(
              scale: Tween(begin: 0.8, end: 1.0).animate(a),
              child: c,
            ),
          ),
          child: Row(
            key: ValueKey(label),
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: fg,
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

// ---------------------------------------------------------------------------
// Plan actions (the "…" button on a daily plan)

enum PlanAction { add, timer, complete }

Future<PlanAction?> showPlanActions(BuildContext context, String projectId) {
  final p = PmStore.byId(projectId);
  final running = PmStore.tracking.value == projectId;
  Widget row(int i, PlanAction a, IconData icon, String label, String sub) =>
      _rise(
        i,
        PmPressable(
          key: ValueKey('pm-action-${a.name}'),
          scale: 0.98,
          onTap: () => Navigator.of(context).pop(a),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: p.color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 22, color: PmPalette.title),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: PmPalette.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: PmPalette.soft,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: PmPalette.grey),
              ],
            ),
          ),
        ),
      );
  return showPmSheet<PlanAction>(
    context,
    key: const ValueKey('pm-actions'),
    builder: (context) => SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SheetTitle(p.name, subtitle: Text(p.client)),
          const SizedBox(height: 6),
          row(
            0,
            PlanAction.add,
            Icons.add_task_rounded,
            'Add a plan',
            'Due today, assigned to you',
          ),
          row(
            1,
            PlanAction.timer,
            running ? Icons.stop_circle_outlined : Icons.timer_outlined,
            running ? 'Stop timer' : 'Start timer',
            running
                ? 'Save time to this project'
                : 'Track time on this project',
          ),
          row(
            2,
            PlanAction.complete,
            Icons.done_all_rounded,
            'Mark all complete',
            '${p.tasks.length - p.done} plans left',
          ),
          const SizedBox(height: 16),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Members

Future<void> showMemberSheet(BuildContext context, String id) => showPmSheet(
  context,
  key: const ValueKey('pm-member-sheet'),
  builder: (context) => _TeamView(ids: [id], start: id),
);

Future<void> showTeamSheet(
  BuildContext context,
  List<String> ids, {
  String title = 'Team',
}) => showPmSheet(
  context,
  key: const ValueKey('pm-team-sheet'),
  builder: (context) => _TeamView(ids: ids, title: title),
);

/// The team grid, and a member's card that slides in over it.
class _TeamView extends StatefulWidget {
  const _TeamView({required this.ids, this.start, this.title = 'Team'});

  final List<String> ids;
  final String? start;
  final String title;

  @override
  State<_TeamView> createState() => _TeamViewState();
}

class _TeamViewState extends State<_TeamView> {
  late String? _open = widget.start;
  final Set<String> _nudged = {};

  @override
  Widget build(BuildContext context) {
    final forward = _open != null;
    return AnimatedSize(
      duration: PmMotion.size(context, const Duration(milliseconds: 380)),
      curve: PmMotion.emphasized,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: PmMotion.of(context, const Duration(milliseconds: 380)),
        switchInCurve: PmMotion.emphasized,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, a) {
          final incoming = child.key == ValueKey(_open ?? 'grid');
          final dx = (forward ? 1 : -1) * (incoming ? 0.25 : -0.25);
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
        child: _open == null
            ? KeyedSubtree(key: const ValueKey('grid'), child: _grid())
            : KeyedSubtree(key: ValueKey(_open), child: _member(_open!)),
      ),
    );
  }

  Widget _grid() {
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SheetTitle(
            widget.title,
            subtitle: Text('${widget.ids.length} members'),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            child: Wrap(
              spacing: 4,
              runSpacing: 14,
              children: [
                for (var i = 0; i < widget.ids.length; i++)
                  PmEntrance(
                    delay: Duration(milliseconds: 60 + i * 40),
                    offset: Offset.zero,
                    scale: 0.7,
                    child: PmPressable(
                      key: ValueKey('pm-team-${widget.ids[i]}'),
                      onTap: () => setState(() => _open = widget.ids[i]),
                      child: SizedBox(
                        width: 84,
                        child: Column(
                          children: [
                            Avatar(
                              memberById(widget.ids[i]),
                              radius: 28,
                              dot: true,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              memberById(widget.ids[i]).first,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: PmPalette.ink,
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
        ],
      ),
    );
  }

  Widget _member(String id) {
    final m = memberById(id);
    final work = PmStore.forMember(id);
    final open = work.where((w) => !w.$2.done).toList();
    final projects = {for (final w in work) w.$1.id}.length;
    final nudged = _nudged.contains(id);
    final canGoBack = widget.ids.length > 1;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (canGoBack)
                  PmPressable(
                    key: const ValueKey('pm-member-back'),
                    onTap: () => setState(() => _open = null),
                    child: const Padding(
                      padding: EdgeInsets.only(right: 10),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                        color: PmPalette.ink,
                      ),
                    ),
                  ),
                PmEntrance(
                  offset: Offset.zero,
                  scale: 0.7,
                  child: Avatar(m, radius: 30, dot: true),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m.name,
                        key: const ValueKey('pm-member-name'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: PmPalette.ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        m.online ? '${m.role} · Online' : m.role,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: PmPalette.soft,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _rise(
              0,
              Text(
                '${open.length} open ${open.length == 1 ? 'plan' : 'plans'} '
                'across $projects ${projects == 1 ? 'project' : 'projects'}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: PmPalette.body,
                ),
              ),
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < math.min(open.length, 4); i++)
              _rise(
                1 + i,
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: open[i].$1.color,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.black12),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          open[i].$2.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            color: PmPalette.title,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        dueShort(open[i].$2.dueInDays),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: open[i].$2.dueInDays <= 0
                              ? PmPalette.urgent
                              : PmPalette.soft,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (open.isEmpty)
              _rise(
                1,
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'All caught up.',
                    style: TextStyle(color: PmPalette.soft),
                  ),
                ),
              ),
            const SizedBox(height: 18),
            _rise(
              5,
              PmButton(
                key: const ValueKey('pm-nudge'),
                label: nudged ? 'Nudge sent' : 'Nudge ${m.first}',
                icon: nudged
                    ? Icons.check_circle_rounded
                    : Icons.notifications_active_outlined,
                dark: !nudged,
                onTap: nudged ? null : () => setState(() => _nudged.add(id)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Today

Future<void> showTodaySheet(BuildContext context) => showPmSheet(
  context,
  key: const ValueKey('pm-today-sheet'),
  builder: (context) => const _TodayView(),
);

class _TodayView extends StatefulWidget {
  const _TodayView();

  @override
  State<_TodayView> createState() => _TodayViewState();
}

class _TodayViewState extends State<_TodayView> {
  /// The rows stay put while the sheet is open, even once ticked.
  late final List<(PmProject, PlanTask)> _rows = PmStore.today();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<PmProject>>(
      valueListenable: PmStore.projects,
      builder: (context, _, _) {
        final left = _rows.where((r) => !r.$2.done).length;
        return SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SheetTitle(
                'Task for Today',
                subtitle: RollText(
                  left == 0
                      ? 'Everything is done'
                      : '$left of ${_rows.length} left',
                  style: const TextStyle(
                    fontSize: 13,
                    color: PmPalette.soft,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: TweenAnimationBuilder<double>(
                  tween: Tween(
                    end: _rows.isEmpty ? 1 : 1 - left / _rows.length,
                  ),
                  duration: PmMotion.of(
                    context,
                    const Duration(milliseconds: 700),
                  ),
                  curve: PmMotion.emphasized,
                  builder: (context, v, _) => SizedBox(
                    width: 44,
                    height: 44,
                    child: CustomPaint(painter: _RingPainter(v)),
                  ),
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
                  children: [
                    for (var i = 0; i < _rows.length; i++)
                      _rise(i, _TodayRow(row: _rows[i])),
                    if (_rows.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Nothing due today.',
                          style: TextStyle(color: PmPalette.soft),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TodayRow extends StatelessWidget {
  const _TodayRow({required this.row});

  final (PmProject, PlanTask) row;

  @override
  Widget build(BuildContext context) {
    final (p, t) = row;
    final ms = PmMotion.of(context, const Duration(milliseconds: 320));
    return PmPressable(
      key: ValueKey('pm-today-${t.id}'),
      scale: 0.98,
      onTap: () => PmStore.toggle(p.id, t.id),
      child: AnimatedContainer(
        duration: ms,
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: t.done
              ? const Color(0xFFF7F7F7)
              : p.color.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: ms,
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: t.done ? Colors.black : Colors.white,
                border: Border.all(
                  color: t.done ? Colors.black : const Color(0xFFBDBDBD),
                  width: 1.6,
                ),
              ),
              child: AnimatedScale(
                duration: ms,
                curve: Curves.easeOutBack,
                scale: t.done ? 1 : 0,
                child: const Icon(Icons.check, size: 14, color: Colors.white),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: ms,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: t.done ? PmPalette.grey : PmPalette.title,
                      decoration: t.done
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      decorationColor: PmPalette.grey,
                    ),
                    child: Text(
                      t.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    p.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: PmPalette.soft),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              hoursLabel(t.minutes),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: PmPalette.soft,
              ),
            ),
            const SizedBox(width: 10),
            Avatar(memberById(t.assignee), radius: 12),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(3);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..color = PmPalette.chip;
    canvas.drawArc(rect, 0, math.pi * 2, false, track);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * t,
      false,
      track
        ..color = t >= 1 ? PmPalette.success : PmPalette.star
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.t != t;
}

// ---------------------------------------------------------------------------
// New task

Future<void> showNewTaskSheet(BuildContext context, {String? projectId}) =>
    showPmSheet(
      context,
      key: const ValueKey('pm-new-sheet'),
      builder: (context) => _NewTask(projectId: projectId),
    );

class _NewTask extends StatefulWidget {
  const _NewTask({this.projectId});

  final String? projectId;

  @override
  State<_NewTask> createState() => _NewTaskState();
}

class _NewTaskState extends State<_NewTask> {
  final _title = TextEditingController();
  late String _project = widget.projectId ?? PmStore.projects.value.first.id;
  int _due = 0;
  String _who = me.id;
  int _minutes = 60;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _add() {
    PmStore.add(
      projectId: _project,
      title: _title.text.trim(),
      dueInDays: _due,
      assignee: _who,
      minutes: _minutes,
    );
    FocusScope.of(context).unfocus();
    setState(() => _done = true);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: PmMotion.size(context, const Duration(milliseconds: 420)),
      curve: PmMotion.emphasized,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: PmMotion.of(context, const Duration(milliseconds: 360)),
        transitionBuilder: (c, a) => FadeTransition(
          opacity: a,
          child: ScaleTransition(
            scale: Tween(begin: 0.96, end: 1.0).animate(a),
            child: c,
          ),
        ),
        child: _done ? _doneView() : _form(),
      ),
    );
  }

  Widget _label(String s) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 18, 24, 10),
    child: Text(
      s,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: PmPalette.body,
      ),
    ),
  );

  Widget _form() {
    final projects = PmStore.projects.value;
    final project = PmStore.byId(_project);
    final team = [me.id, ...project.team];
    final ready = _title.text.trim().isNotEmpty;
    return SafeArea(
      key: const ValueKey('form'),
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          key: const ValueKey('pm-new-scroll'),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SheetTitle('New task'),
              _rise(
                0,
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                  child: TextField(
                    key: const ValueKey('pm-new-title'),
                    controller: _title,
                    textInputAction: TextInputAction.done,
                    style: const TextStyle(fontSize: 15),
                    decoration: InputDecoration(
                      hintText: 'Task name',
                      filled: true,
                      fillColor: PmPalette.page,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ),
              _rise(1, _label('Project')),
              _rise(
                1,
                SizedBox(
                  height: 40,
                  child: ListView(
                    key: const ValueKey('pm-new-projects'),
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      for (final p in projects)
                        _Chip(
                          key: ValueKey('pm-new-project-${p.id}'),
                          selected: p.id == _project,
                          dot: p.color,
                          label: p.name,
                          onTap: () => setState(() {
                            _project = p.id;
                            if (_who != me.id && !p.team.contains(_who)) {
                              _who = me.id;
                            }
                          }),
                        ),
                    ],
                  ),
                ),
              ),
              _rise(2, _label('Due')),
              _rise(
                2,
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      for (final d in const [0, 1, 2, 3, 4])
                        _Chip(
                          key: ValueKey('pm-new-due-$d'),
                          selected: d == _due,
                          label: dueShort(d),
                          onTap: () => setState(() => _due = d),
                        ),
                    ],
                  ),
                ),
              ),
              _rise(3, _label('Estimate')),
              _rise(
                3,
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: _Segmented(
                    values: const [30, 60, 120, 240],
                    value: _minutes,
                    label: (m) => m < 60 ? '${m}m' : '${m ~/ 60}h',
                    onChanged: (m) => setState(() => _minutes = m),
                  ),
                ),
              ),
              _rise(4, _label('Assign to')),
              _rise(
                4,
                SizedBox(
                  height: 62,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      for (final id in team)
                        PmPressable(
                          key: ValueKey('pm-new-who-$id'),
                          onTap: () => setState(() => _who = id),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: AnimatedContainer(
                              duration: PmMotion.of(
                                context,
                                const Duration(milliseconds: 240),
                              ),
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: id == _who
                                      ? Colors.black
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: AnimatedScale(
                                duration: PmMotion.of(
                                  context,
                                  const Duration(milliseconds: 240),
                                ),
                                scale: id == _who ? 1 : 0.88,
                                child: Avatar(memberById(id), radius: 23),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
                child: _rise(
                  5,
                  PmButton(
                    key: const ValueKey('pm-new-add'),
                    label: ready ? 'Add to ${project.name}' : 'Name your task',
                    icon: ready ? Icons.add_rounded : null,
                    onTap: ready ? _add : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _doneView() {
    final project = PmStore.byId(_project);
    final who = memberById(_who);
    return SafeArea(
      key: const ValueKey('pm-new-done'),
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 30, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: PmMotion.of(context, const Duration(milliseconds: 900)),
              builder: (context, v, _) => SizedBox(
                width: 84,
                height: 84,
                child: CustomPaint(painter: _DonePainter(v, project.color)),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Task added',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: PmPalette.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${project.name} · ${dueShort(_due)} · ${who.id == me.id ? 'You' : who.first}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: PmPalette.soft),
            ),
            const SizedBox(height: 24),
            PmButton(
              key: const ValueKey('pm-new-close'),
              label: 'Done',
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _DonePainter extends CustomPainter {
  _DonePainter(this.t, this.color);

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final grow = Curves.easeOutBack.transform((t / 0.45).clamp(0.0, 1.0));
    canvas.drawCircle(c, r * grow, Paint()..color = color);
    canvas.drawCircle(c, (r - 12) * grow, Paint()..color = Colors.black);
    final draw = ((t - 0.4) / 0.6).clamp(0.0, 1.0);
    if (draw <= 0) return;
    final path = Path()
      ..moveTo(size.width * 0.34, size.height * 0.52)
      ..lineTo(size.width * 0.46, size.height * 0.63)
      ..lineTo(size.width * 0.68, size.height * 0.4);
    final m = path.computeMetrics().first;
    canvas.drawPath(
      m.extractPath(0, m.length * Curves.easeOut.transform(draw)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_DonePainter old) => old.t != t;
}

class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.selected,
    required this.label,
    required this.onTap,
    this.dot,
  });

  final bool selected;
  final String label;
  final VoidCallback onTap;
  final Color? dot;

  @override
  Widget build(BuildContext context) {
    final ms = PmMotion.of(context, const Duration(milliseconds: 240));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: PmPressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: ms,
          curve: PmMotion.emphasized,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? Colors.black : PmPalette.page,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (dot != null) ...[
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
              ],
              AnimatedDefaultTextStyle(
                duration: ms,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : PmPalette.title,
                ),
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A segmented control with a sliding black thumb.
class _Segmented extends StatelessWidget {
  const _Segmented({
    required this.values,
    required this.value,
    required this.label,
    required this.onChanged,
  });

  final List<int> values;
  final int value;
  final String Function(int) label;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final i = values.indexOf(value);
    return Container(
      height: 42,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: PmPalette.page,
        borderRadius: BorderRadius.circular(12),
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth / values.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: PmMotion.of(
                  context,
                  const Duration(milliseconds: 360),
                ),
                curve: const Cubic(0.3, 1.3, 0.5, 1),
                left: w * i,
                top: 0,
                bottom: 0,
                width: w,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
              ),
              Row(
                children: [
                  for (final v in values)
                    Expanded(
                      child: GestureDetector(
                        key: ValueKey('pm-new-est-$v'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onChanged(v),
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: PmMotion.of(
                              context,
                              const Duration(milliseconds: 240),
                            ),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: v == value
                                  ? Colors.white
                                  : PmPalette.title,
                            ),
                            child: Text(label(v)),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Profile

Future<void> showProfileSheet(BuildContext context) => showPmSheet(
  context,
  key: const ValueKey('pm-profile-sheet'),
  builder: (context) => const _Profile(),
);

class _Profile extends StatelessWidget {
  const _Profile();

  static const _week = [3.5, 5.0, 4.2, 6.1, 2.4, 0.0, 0.0];
  static const _days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final projects = PmStore.projects.value;
    final done = projects.fold(0, (s, p) => s + p.done);
    final hours = projects.fold(0, (s, p) => s + PmStore.trackedNow(p)) / 3600;
    final today = PmClock.now().weekday - 1;
    final maxH = _week.reduce(math.max);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                PmEntrance(
                  offset: Offset.zero,
                  scale: 0.7,
                  child: Avatar(me, radius: 30, dot: true),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        me.name,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: PmPalette.ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        me.role,
                        style: const TextStyle(
                          fontSize: 13,
                          color: PmPalette.soft,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _rise(
              0,
              Row(
                children: [
                  _Stat(value: projects.length.toDouble(), label: 'Projects'),
                  _Stat(value: done.toDouble(), label: 'Plans done'),
                  _Stat(
                    value: hours,
                    label: 'Hours tracked',
                    format: (v) => v.toStringAsFixed(1),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _rise(
              1,
              const Text(
                'This week',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: PmPalette.ink,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 120,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: _week[i] / maxH),
                            duration: PmMotion.of(
                              context,
                              Duration(milliseconds: 700 + i * 90),
                            ),
                            curve: PmMotion.emphasized,
                            builder: (context, v, _) => Container(
                              width: 22,
                              height: math.max(4, 88 * v),
                              decoration: BoxDecoration(
                                color: i == today
                                    ? Colors.black
                                    : (i < today
                                          ? PmPalette.tile
                                          : PmPalette.chip),
                                borderRadius: BorderRadius.circular(7),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _days[i],
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: i == today
                                  ? PmPalette.ink
                                  : PmPalette.grey,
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
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, this.format});

  final double value;
  final String label;
  final String Function(double)? format;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: PmPalette.tile,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CountUp(
              value: value,
              format: format,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: PmPalette.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: Color(0xFF747474)),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Notifications

/// A panel that drops from the bell, scaling out of the top-right corner.
Future<void> showNotifications(BuildContext context) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Notifications',
    barrierColor: Colors.black.withValues(alpha: 0.18),
    transitionDuration: PmMotion.of(context, const Duration(milliseconds: 460)),
    pageBuilder: (context, a, b) => const _NotesPanel(),
    transitionBuilder: (context, a, b, child) {
      final t = CurvedAnimation(
        parent: a,
        curve: PmMotion.emphasized,
        reverseCurve: Curves.easeIn,
      );
      return FadeTransition(
        opacity: t,
        child: ScaleTransition(
          alignment: const Alignment(0.88, -0.92),
          scale: Tween(begin: 0.6, end: 1.0).animate(t),
          child: child,
        ),
      );
    },
  );
}

class _NotesPanel extends StatelessWidget {
  const _NotesPanel();

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Stack(
      children: [
        Positioned(
          top: top + 62,
          right: 14,
          left: 14,
          child: Material(
            key: const ValueKey('pm-notes'),
            color: Colors.white,
            elevation: 18,
            shadowColor: Colors.black26,
            borderRadius: BorderRadius.circular(20),
            child: ValueListenableBuilder<Set<String>>(
              valueListenable: PmStore.read,
              builder: (context, read, _) => Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Notifications',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: PmPalette.ink,
                            ),
                          ),
                        ),
                        PmPressable(
                          key: const ValueKey('pm-read-all'),
                          onTap: PmStore.markAllRead,
                          child: AnimatedOpacity(
                            duration: PmMotion.of(
                              context,
                              const Duration(milliseconds: 200),
                            ),
                            opacity: PmStore.unread() == 0 ? 0.4 : 1,
                            child: const Padding(
                              padding: EdgeInsets.all(4),
                              child: Text(
                                'Mark all read',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: PmPalette.grey,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    for (var i = 0; i < notes.length; i++)
                      PmEntrance(
                        delay: Duration(milliseconds: 120 + i * 60),
                        offset: const Offset(0, 12),
                        child: _NoteRow(
                          note: notes[i],
                          read: read.contains(notes[i].id),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NoteRow extends StatelessWidget {
  const _NoteRow({required this.note, required this.read});

  final PmNote note;
  final bool read;

  @override
  Widget build(BuildContext context) {
    final who = memberById(note.who);
    final project = note.projectId == null
        ? null
        : PmStore.byId(note.projectId!);
    final ms = PmMotion.of(context, const Duration(milliseconds: 260));
    return PmPressable(
      key: ValueKey('pm-note-${note.id}'),
      scale: 0.98,
      onTap: () => PmStore.markRead(note.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Avatar(who, radius: 19),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: ms,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.3,
                      color: read ? PmPalette.soft : PmPalette.title,
                    ),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${who.first} ',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(text: note.text),
                        ],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    project == null
                        ? note.ago
                        : '${project.name} · ${note.ago}',
                    style: const TextStyle(fontSize: 11, color: PmPalette.grey),
                  ),
                ],
              ),
            ),
            AnimatedScale(
              duration: ms,
              scale: read ? 0 : 1,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: PmPalette.urgent,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
