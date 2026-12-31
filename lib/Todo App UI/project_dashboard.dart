import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import 'todo_model.dart';
import 'todo_sheets.dart';
import 'todo_style.dart';
import 'todo_transitions.dart';
import 'todo_widgets.dart';

/// The day planner: the original gradient header with back and settings, the
/// date and the day pills, over the day's task cards.
///
/// When opened from the home screen with an [origin], the header arrives as
/// a curtain lifted from the home Progress panel (see `tdCurtainRoute`).
class ProjectDashBoard extends StatefulWidget {
  const ProjectDashBoard({super.key, this.origin, this.focusId});

  final CurtainOrigin? origin;

  /// A task to open and scroll to once the planner has arrived.
  final String? focusId;

  @override
  State<ProjectDashBoard> createState() => _ProjectDashBoardState();
}

class _ProjectDashBoardState extends State<ProjectDashBoard> {
  static const double _pillsGap = 126;
  static const double _headerTail = 34;

  final DateTime _openedAt = DateTime.now();
  final Map<String, VoidCallback> _leaving = {};
  final GlobalKey _targetKey = GlobalKey();
  late String? _expanded = widget.focusId;
  String? _target;
  int _dir = 1;

  @override
  void initState() {
    super.initState();
    if (widget.focusId != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _reveal(widget.focusId!, after: 880),
      );
    }
  }

  bool get _early =>
      DateTime.now().difference(_openedAt) < const Duration(milliseconds: 1200);

  void _select(int d) {
    final current = TodoStore.day.value;
    if (d == current) return;
    setState(() {
      _dir = d > current ? 1 : -1;
      _expanded = null;
    });
    TodoStore.day.value = d;
  }

  /// Scrolls a card into view once it is built.
  void _reveal(String id, {int after = 520}) {
    if (!mounted) return;
    setState(() => _target = id);
    final reduced = TdMotion.reduced(context);
    Future.delayed(Duration(milliseconds: reduced ? 0 : after), () {
      final ctx = _targetKey.currentContext;
      if (ctx != null && ctx.mounted) {
        Scrollable.ensureVisible(
          ctx,
          alignment: 0.15,
          duration: reduced ? Duration.zero : const Duration(milliseconds: 620),
          curve: TdMotion.emphasized,
        );
      }
      if (mounted) setState(() => _target = null);
    });
  }

  void _toggle(String id) =>
      setState(() => _expanded = _expanded == id ? null : id);

  void _leave(String id, VoidCallback then) {
    setState(() {
      _leaving[id] = then;
      if (_expanded == id) _expanded = null;
    });
  }

  void _gone(String id) {
    final then = _leaving.remove(id);
    setState(() {});
    then?.call();
  }

  Future<void> _more(TodoItem item) async {
    final action = await showTaskActions(context, item);
    if (!mounted || action == null) return;
    switch (action) {
      case TaskAction.open:
        break;
      case TaskAction.toggle:
        TodoStore.toggleAll(item.id);
      case TaskAction.nextDay:
        final from = item.day;
        _leave(item.id, () {
          TodoStore.move(item.id, from + 1);
          showUndo(
            context,
            'Moved to ${weekdaysLong[from + 1]}',
            () => TodoStore.move(item.id, from),
          );
        });
      case TaskAction.delete:
        _leave(item.id, () {
          final undo = TodoStore.remove(item.id);
          if (undo == null) return;
          showUndo(context, 'Task deleted', () => TodoStore.restore(undo));
        });
    }
  }

  Future<void> _add() async {
    final item = await showNewTaskSheet(context, day: TodoStore.day.value);
    if (!mounted || item == null) return;
    _select(item.day);
    setState(() => _expanded = null);
    _reveal(item.id, after: 560);
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final topPad = mq.padding.top;
    final pillsTop = topPad + _pillsGap;
    final headerH = pillsTop + 92 + _headerTail;
    final animation = ModalRoute.of(context)?.animation;
    final reduced = TdMotion.reduced(context);
    final origin = widget.origin;
    final body = _Body(state: this, bottomPad: mq.padding.bottom);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AnimatedBuilder(
        animation: animation ?? kAlwaysCompleteAnimation,
        child: body,
        builder: (context, child) {
          final p = origin == null || animation == null || reduced
              ? CurtainPhases.done
              : CurtainPhases(animation.value);
          final size = mq.size;
          final target = Rect.fromLTWH(0, 0, size.width, headerH);
          final rect = Rect.lerp(origin?.panel ?? target, target, p.lift)!;
          final pillsY = lerpDouble(
            origin?.pillsTop ?? pillsTop,
            pillsTop,
            p.lift,
          )!;
          return Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: Opacity(
                    opacity: p.veil,
                    child: const ColoredBox(color: TdPalette.page),
                  ),
                ),
              ),
              Positioned(
                top: headerH,
                left: 0,
                right: 0,
                bottom: 0,
                child: IgnorePointer(
                  ignoring: p.body < 0.5,
                  child: Opacity(
                    opacity: p.body,
                    child: Transform.translate(
                      offset: Offset(0, 90 * (1 - p.body)),
                      child: child,
                    ),
                  ),
                ),
              ),
              Positioned.fromRect(
                rect: rect,
                child: _header(p, topPad, pillsY),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _header(CurtainPhases p, double topPad, double pillsY) {
    final chromeOffset = Offset(0, -14 * (1 - p.chrome));
    return ClipRRect(
      borderRadius: curtainRadius(p.lift),
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: TdPalette.gradient),
        child: Stack(
          children: [
            if (p.ghost > 0) ...[
              Positioned(
                top: 22,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Opacity(opacity: p.ghost, child: const PanelIntro()),
                ),
              ),
              Positioned(
                top: pillsY + 92 + 22,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Opacity(opacity: p.ghost, child: const TeamRow()),
                ),
              ),
            ],
            Positioned(
              top: topPad + 6,
              left: 16,
              right: 16,
              child: IgnorePointer(
                ignoring: p.chrome < 0.5,
                child: Opacity(
                  opacity: p.chrome,
                  child: Transform.translate(
                    offset: chromeOffset,
                    child: Row(
                      children: [
                        TdRoundButton(
                          key: const ValueKey('td-plan-back'),
                          icon: Icons.arrow_back_ios_new_rounded,
                          iconSize: 18,
                          onTap: () => Navigator.maybePop(context),
                        ),
                        const Spacer(),
                        TdRoundButton(
                          key: const ValueKey('td-plan-settings'),
                          icon: Icons.settings_outlined,
                          onTap: () => showSettingsSheet(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: topPad + 64,
              left: 26,
              right: 16,
              child: IgnorePointer(
                ignoring: p.chrome < 0.5,
                child: Opacity(
                  opacity: p.chrome,
                  child: Transform.translate(
                    offset: chromeOffset * 0.6,
                    child: ValueListenableBuilder<int>(
                      valueListenable: TodoStore.day,
                      builder: (context, day, _) => Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                RollText(
                                  dayName(day),
                                  key: const ValueKey('td-plan-dayname'),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: TdPalette.body,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                RollText(
                                  longDate(day),
                                  key: const ValueKey('td-plan-date'),
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xF8353535),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          TdRoundButton(
                            key: const ValueKey('td-plan-add'),
                            icon: Icons.add_rounded,
                            dark: true,
                            size: 42,
                            iconSize: 24,
                            onTap: _add,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: pillsY,
              left: 15,
              right: 15,
              child: ValueListenableBuilder<int>(
                valueListenable: TodoStore.day,
                builder: (context, day, _) => DayPills(
                  selected: day,
                  onSelect: _select,
                  keyPrefix: 'td-plan-day',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state, required this.bottomPad});

  final _ProjectDashBoardState state;
  final double bottomPad;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: TodoStore.day,
      builder: (context, day, _) => ValueListenableBuilder<bool>(
        valueListenable: TodoStore.hideDone,
        builder: (context, hide, _) => ValueListenableBuilder<List<TodoItem>>(
          valueListenable: TodoStore.items,
          builder: (context, items, _) {
            final all = TodoStore.forDay(day);
            final tasks = hide ? all.where((i) => !i.complete).toList() : all;
            final progress = TodoStore.dayProgress(day);
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 18, 22, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: RollText(
                          all.length == 1 ? '1 task' : '${all.length} tasks',
                          key: const ValueKey('td-plan-count'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: TdPalette.ink,
                          ),
                        ),
                      ),
                      CountUp(
                        key: const ValueKey('td-plan-percent'),
                        value: progress * 100,
                        format: (v) => '${v.round()}% done',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: progress >= 1
                              ? TdPalette.success
                              : TdPalette.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: TdMotion.of(
                      context,
                      const Duration(milliseconds: 480),
                    ),
                    switchInCurve: TdMotion.emphasized,
                    switchOutCurve: Curves.easeIn,
                    transitionBuilder: (child, a) {
                      final incoming = child.key == ValueKey('$day|$hide');
                      final dx = (incoming ? 0.14 : -0.14) * state._dir;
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
                      key: ValueKey('$day|$hide'),
                      child: tasks.isEmpty
                          ? _Empty(
                              day: day,
                              allDone: all.isNotEmpty,
                              onAdd: state._add,
                            )
                          : _list(context, tasks),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _list(BuildContext context, List<TodoItem> tasks) {
    final early = state._early;
    return SingleChildScrollView(
      key: const ValueKey('td-plan-scroll'),
      padding: EdgeInsets.fromLTRB(10, 4, 10, bottomPad + 40),
      child: Column(
        children: [
          for (var i = 0; i < tasks.length; i++)
            _card(
              tasks[i],
              Duration(milliseconds: (early ? 430 : 40) + i * 85),
            ),
        ],
      ),
    );
  }

  Widget _card(TodoItem item, Duration delay) {
    final s = state;
    final expanded = s._expanded == item.id;
    return Leaving(
      key: ValueKey('leave-${item.id}'),
      leaving: s._leaving.containsKey(item.id),
      onGone: () => s._gone(item.id),
      child: Padding(
        key: s._target == item.id ? s._targetKey : null,
        padding: const EdgeInsets.all(8),
        child: TdEntrance(
          delay: delay,
          offset: const Offset(0, 46),
          scale: 0.95,
          duration: const Duration(milliseconds: 720),
          child: TaskCard(
            key: ValueKey('td-task-${item.id}'),
            item: item,
            moreKey: ValueKey('td-task-more-${item.id}'),
            expanded: expanded,
            lineDelay: delay + const Duration(milliseconds: 280),
            onTap: () => s._toggle(item.id),
            onMore: () => s._more(item),
            onStep: (i) => TodoStore.toggleStep(item.id, i),
            onToggleAll: () => TodoStore.toggleAll(item.id),
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.day, required this.allDone, required this.onAdd});

  final int day;
  final bool allDone;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const ValueKey('td-plan-empty'),
      padding: const EdgeInsets.fromLTRB(40, 40, 40, 40),
      child: TdEntrance(
        offset: const Offset(0, 20),
        scale: 0.95,
        child: Column(
          children: [
            Container(
              width: 92,
              height: 92,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: TdPalette.gradient,
              ),
              child: Icon(
                allDone ? Icons.celebration_outlined : Icons.wb_sunny_outlined,
                size: 38,
                color: TdPalette.ink,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              allDone
                  ? 'Everything here is done'
                  : 'Nothing planned for ${weekdaysLong[day]}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: TdPalette.heading,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              allDone
                  ? 'Finished tasks are hidden. Turn them back on in Settings.'
                  : 'Keep it free, or plan something worth checking off.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: TdPalette.body),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 180,
              child: TdButton(
                key: const ValueKey('td-plan-empty-add'),
                label: 'Add a task',
                icon: Icons.add_rounded,
                onTap: onAdd,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
