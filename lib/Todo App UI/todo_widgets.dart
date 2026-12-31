import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'todo_model.dart';
import 'todo_style.dart';

/// The original task card: an accent tab beside a bold title, a "…" menu, a
/// divider (now a progress line), stacked faces, and the time and task count.
class TaskCard extends StatefulWidget {
  const TaskCard({
    super.key,
    required this.item,
    required this.moreKey,
    this.onTap,
    this.onMore,
    this.onStep,
    this.onToggleAll,
    this.expanded = false,
    this.showDay = false,
    this.lineDelay = Duration.zero,
    this.stepKeyPrefix = 'td-step',
  });

  final TodoItem item;
  final Key moreKey;
  final VoidCallback? onTap;
  final VoidCallback? onMore;
  final ValueChanged<int>? onStep;
  final VoidCallback? onToggleAll;
  final bool expanded;
  final bool showDay;
  final Duration lineDelay;
  final String stepKeyPrefix;

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> with TickerProviderStateMixin {
  late final AnimationController _burst = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 760),
  );
  bool _glow = false;

  @override
  void initState() {
    super.initState();
    TodoStore.fresh.addListener(_checkFresh);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkFresh());
  }

  void _checkFresh() {
    if (!mounted || TodoStore.fresh.value != widget.item.id || _glow) return;
    setState(() => _glow = true);
    final reduced = TdMotion.reduced(context);
    Future.delayed(Duration(milliseconds: reduced ? 0 : 1900), () {
      TodoStore.seen(widget.item.id);
      if (mounted) setState(() => _glow = false);
    });
  }

  @override
  void didUpdateWidget(TaskCard old) {
    super.didUpdateWidget(old);
    if (widget.item.complete &&
        !old.item.complete &&
        !TdMotion.reduced(context)) {
      _burst.forward(from: 0);
    }
  }

  @override
  void dispose() {
    TodoStore.fresh.removeListener(_checkFresh);
    _burst.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final done = item.complete;
    final tab = done ? TdPalette.success : item.color;
    final ms = TdMotion.of;
    return TdPressable(
      onTap: widget.onTap,
      scale: 0.975,
      child: AnimatedContainer(
        duration: ms(context, const Duration(milliseconds: 420)),
        curve: TdMotion.emphasized,
        padding: const EdgeInsets.only(top: 18, bottom: 16),
        decoration: BoxDecoration(
          color: TdPalette.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _glow
                ? item.color.withValues(alpha: 0.6)
                : Colors.white.withValues(alpha: 0),
            width: 1.4,
          ),
          boxShadow: [
            BoxShadow(
              color: _glow
                  ? item.color.withValues(alpha: 0.28)
                  : TdPalette.shadow,
              blurRadius: _glow ? 22 : 12,
              spreadRadius: _glow ? 2 : 5,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AnimatedContainer(
                  duration: ms(context, const Duration(milliseconds: 420)),
                  width: 7,
                  height: 40,
                  decoration: BoxDecoration(
                    color: tab,
                    borderRadius: const BorderRadius.horizontal(
                      right: Radius.circular(5),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: tab.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(2, 0),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: AnimatedDefaultTextStyle(
                    duration: ms(context, const Duration(milliseconds: 320)),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      height: 1.25,
                      color: done ? TdPalette.muted : TdPalette.ink,
                    ),
                    child: Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                TdPressable(
                  key: widget.moreKey,
                  onTap: widget.onMore,
                  scale: 0.85,
                  child: const Padding(
                    padding: EdgeInsets.fromLTRB(10, 6, 14, 6),
                    child: Icon(Icons.more_horiz, color: TdPalette.ink),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: TdProgressLine(
                value: item.progress,
                color: item.color,
                delay: widget.lineDelay,
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  TdAvatarStack(item.members),
                  const SizedBox(width: 10),
                  const Spacer(),
                  Flexible(flex: 6, child: _meta(item, done)),
                ],
              ),
            ),
            AnimatedSize(
              duration: TdMotion.size(
                context,
                const Duration(milliseconds: 460),
              ),
              curve: TdMotion.emphasized,
              alignment: Alignment.topCenter,
              child: widget.expanded
                  ? _Steps(
                      item: item,
                      onStep: widget.onStep,
                      onToggleAll: widget.onToggleAll,
                      keyPrefix: widget.stepKeyPrefix,
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }

  Widget _meta(TodoItem item, bool done) {
    const meta = TextStyle(fontSize: 12, color: TdPalette.meta);
    final when = widget.showDay
        ? '${weekdaysShort[item.day]} · ${timeLabel(item.start)}'
        : timeLabel(item.start);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.watch_later_outlined,
              size: 17,
              color: TdPalette.meta,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                when,
                style: meta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 17,
              height: 17,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Positioned(
                    left: -18,
                    top: -18,
                    right: -18,
                    bottom: -18,
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: BurstPainter(_burst, TdPalette.success),
                      ),
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: TdMotion.of(
                      context,
                      const Duration(milliseconds: 320),
                    ),
                    transitionBuilder: (c, a) =>
                        ScaleTransition(scale: a, child: c),
                    child: Icon(
                      done
                          ? Icons.check_circle_rounded
                          : Icons.checklist_rounded,
                      key: ValueKey(done),
                      size: 17,
                      color: done ? TdPalette.success : TdPalette.meta,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: RollText(
                done
                    ? 'All done'
                    : '${item.doneCount}/${item.steps.length} tasks',
                style: done
                    ? meta.copyWith(
                        color: TdPalette.success,
                        fontWeight: FontWeight.w700,
                      )
                    : meta,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps({
    required this.item,
    required this.onStep,
    required this.onToggleAll,
    required this.keyPrefix,
  });

  final TodoItem item;
  final ValueChanged<int>? onStep;
  final VoidCallback? onToggleAll;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < item.steps.length; i++)
            TdEntrance(
              delay: Duration(milliseconds: 30 + i * 45),
              offset: const Offset(0, 10),
              duration: const Duration(milliseconds: 460),
              child: _StepRow(
                key: ValueKey('$keyPrefix-${item.id}-$i'),
                text: item.steps[i],
                done: item.done.contains(i),
                color: item.color,
                onTap: onStep == null ? null : () => onStep!(i),
              ),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: RollText(
                  item.complete
                      ? 'Every step is done'
                      : '${item.steps.length - item.doneCount} steps to go',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: TdPalette.muted,
                  ),
                ),
              ),
              TdPressable(
                key: ValueKey('td-task-all-${item.id}'),
                onTap: onToggleAll,
                child: AnimatedContainer(
                  duration: TdMotion.of(
                    context,
                    const Duration(milliseconds: 300),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: item.complete ? TdPalette.chip : TdPalette.ink,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    item.complete ? 'Reopen' : 'Mark all done',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: item.complete ? TdPalette.ink : Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    super.key,
    required this.text,
    required this.done,
    required this.color,
    this.onTap,
  });

  final String text;
  final bool done;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            CheckDot(done: done, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: done ? 1 : 0),
                duration: TdMotion.of(
                  context,
                  const Duration(milliseconds: 360),
                ),
                curve: TdMotion.emphasized,
                builder: (context, t, _) => CustomPaint(
                  foregroundPainter: _StrikePainter(t),
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color.lerp(TdPalette.ink, TdPalette.meta, t),
                    ),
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

/// Draws a strike-through from left to right.
class _StrikePainter extends CustomPainter {
  _StrikePainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final y = size.height / 2 + 1;
    canvas.drawLine(
      Offset(0, y),
      Offset(math.min(size.width, 400) * t, y),
      Paint()
        ..color = TdPalette.meta
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(_StrikePainter old) => old.t != t;
}

/// A round check that fills with colour and draws its tick.
class CheckDot extends StatelessWidget {
  const CheckDot({
    super.key,
    required this.done,
    required this.color,
    this.size = 22,
  });

  final bool done;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: done ? 1 : 0),
      duration: TdMotion.of(context, const Duration(milliseconds: 420)),
      curve: TdMotion.emphasized,
      builder: (context, t, _) => Transform.scale(
        scale: 1 + math.sin(t * math.pi) * 0.14,
        child: CustomPaint(
          size: Size.square(size),
          painter: _CheckPainter(t, color),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.t, this.color);

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    canvas.drawCircle(
      c,
      r - 1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = Color.lerp(const Color(0xFFCFCFCF), color, t)!,
    );
    if (t <= 0) return;
    canvas.drawCircle(c, (r - 1) * t, Paint()..color = color);
    final path = Path()
      ..moveTo(size.width * 0.28, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.67)
      ..lineTo(size.width * 0.73, size.height * 0.36);
    final drawT = ((t - 0.35) / 0.65).clamp(0.0, 1.0);
    if (drawT <= 0) return;
    for (final m in path.computeMetrics()) {
      canvas.drawPath(
        m.extractPath(0, m.length * drawT),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.t != t || old.color != color;
}

/// A ring of dots that bursts outwards once, for a finished task.
class BurstPainter extends CustomPainter {
  BurstPainter(this.animation, this.color) : super(repaint: animation);

  final Animation<double> animation;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    if (t <= 0 || t >= 1) return;
    final c = size.center(Offset.zero);
    final e = Curves.easeOutCubic.transform(t);
    final fade = 1 - Curves.easeIn.transform(t);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * fade
      ..color = color.withValues(alpha: 0.5 * fade);
    canvas.drawCircle(c, 6 + 14 * e, ring);
    final palette = [color, amber.color, ocean.color, rose.color];
    for (var i = 0; i < 10; i++) {
      final a = i / 10 * math.pi * 2 + 0.3;
      final d = 8 + 18 * e;
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a)) * d,
        2.2 * fade,
        Paint()..color = palette[i % palette.length].withValues(alpha: fade),
      );
    }
  }

  @override
  bool shouldRepaint(BurstPainter old) => false;
}

/// The original white day pills (day name, divider, date), all seven fitted
/// across so they can travel between screens without scrolling.
class DayPills extends StatelessWidget {
  const DayPills({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.keyPrefix,
  });

  final int selected;
  final ValueChanged<int> onSelect;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<TodoItem>>(
      valueListenable: TodoStore.items,
      builder: (context, items, _) => Row(
        children: [
          for (var d = 0; d < 7; d++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: _DayPill(
                  key: ValueKey('$keyPrefix-$d'),
                  day: d,
                  selected: d == selected,
                  onTap: () => onSelect(d),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DayPill extends StatelessWidget {
  const _DayPill({
    super.key,
    required this.day,
    required this.selected,
    required this.onTap,
  });

  final int day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ms = TdMotion.of;
    final today = day == todayIndex();
    final items = TodoStore.forDay(day);
    final allDone = items.isNotEmpty && items.every((i) => i.complete);
    return TdPressable(
      onTap: onTap,
      scale: 0.92,
      child: AnimatedScale(
        scale: selected ? 1.06 : 1,
        duration: ms(context, const Duration(milliseconds: 380)),
        curve: TdMotion.emphasized,
        child: AnimatedContainer(
          duration: ms(context, const Duration(milliseconds: 380)),
          curve: TdMotion.emphasized,
          height: 92,
          decoration: BoxDecoration(
            color: selected ? TdPalette.ink : Colors.white,
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: today && !selected
                  ? TdPalette.ink.withValues(alpha: 0.55)
                  : Colors.white.withValues(alpha: 0),
              width: 1.3,
            ),
            boxShadow: [
              BoxShadow(
                color: selected
                    ? Colors.black.withValues(alpha: 0.24)
                    : TdPalette.shadow.withValues(alpha: 0.7),
                blurRadius: selected ? 16 : 10,
                spreadRadius: selected ? 0 : 2,
                offset: Offset(0, selected ? 8 : 0),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AnimatedDefaultTextStyle(
                    duration: ms(context, const Duration(milliseconds: 300)),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: selected
                          ? Colors.white.withValues(alpha: 0.7)
                          : const Color(0xFF555555),
                    ),
                    child: Text(weekdaysShort[day]),
                  ),
                ),
                const SizedBox(height: 7),
                AnimatedContainer(
                  duration: ms(context, const Duration(milliseconds: 300)),
                  height: 1,
                  width: 22,
                  color: selected
                      ? Colors.white.withValues(alpha: 0.22)
                      : TdPalette.line,
                ),
                const SizedBox(height: 7),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AnimatedDefaultTextStyle(
                    duration: ms(context, const Duration(milliseconds: 300)),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: selected ? Colors.white : Colors.black,
                    ),
                    child: Text('${dayDate(day).day}'),
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 8,
                  child: AnimatedSwitcher(
                    duration: ms(context, const Duration(milliseconds: 280)),
                    transitionBuilder: (c, a) =>
                        ScaleTransition(scale: a, child: c),
                    child: allDone
                        ? Icon(
                            Icons.check_rounded,
                            key: const ValueKey('done'),
                            size: 9,
                            color: selected
                                ? const Color(0xFF7EE2B0)
                                : TdPalette.success,
                          )
                        : Row(
                            key: ValueKey(
                              items.map((i) => i.color.toARGB32()).join(),
                            ),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final i in items.take(3))
                                Container(
                                  width: 4.5,
                                  height: 4.5,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 1.2,
                                  ),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: i.complete
                                        ? (selected
                                              ? Colors.white38
                                              : TdPalette.line)
                                        : i.color,
                                  ),
                                ),
                            ],
                          ),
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

/// Collapses, fades and shrinks its child away once [leaving] turns true,
/// then calls [onGone].
class Leaving extends StatefulWidget {
  const Leaving({
    super.key,
    required this.child,
    required this.leaving,
    required this.onGone,
    this.axis = Axis.vertical,
  });

  final Widget child;
  final bool leaving;
  final VoidCallback onGone;
  final Axis axis;

  @override
  State<Leaving> createState() => _LeavingState();
}

class _LeavingState extends State<Leaving> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    value: 1,
  );

  @override
  void didUpdateWidget(Leaving old) {
    super.didUpdateWidget(old);
    if (widget.leaving && !old.leaving) _go();
  }

  Future<void> _go() async {
    if (TdMotion.reduced(context)) {
      _c.value = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onGone();
      });
      return;
    } else {
      await _c.animateBack(
        0,
        duration: const Duration(milliseconds: 480),
        curve: Curves.easeInOutCubic,
      );
    }
    if (mounted) widget.onGone();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizeTransition(
      sizeFactor: CurvedAnimation(parent: _c, curve: const Interval(0, 0.75)),
      axis: widget.axis,
      alignment: widget.axis == Axis.vertical
          ? Alignment.topCenter
          : Alignment.centerLeft,
      child: FadeTransition(
        opacity: CurvedAnimation(parent: _c, curve: const Interval(0.45, 1)),
        child: ScaleTransition(
          scale: Tween(
            begin: 0.88,
            end: 1.0,
          ).animate(CurvedAnimation(parent: _c, curve: const Interval(0.3, 1))),
          child: widget.child,
        ),
      ),
    );
  }
}

/// The home panel's heading: title, subtitle and the week's progress line
/// (where the original drew a divider).
class PanelIntro extends StatelessWidget {
  const PanelIntro({super.key, this.lineDelay = Duration.zero});

  final Duration lineDelay;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<TodoItem>>(
      valueListenable: TodoStore.items,
      builder: (context, _, _) {
        final week = TodoStore.weekProgress();
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Create and Check Daily Task',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: TdPalette.heading,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'You can control the execution of a task by command in the '
                'application',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14, color: TdPalette.body),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TdProgressLine(
                      value: week,
                      color: TdPalette.ink,
                      track: Colors.white.withValues(alpha: 0.7),
                      height: 4,
                      delay: lineDelay,
                    ),
                  ),
                  const SizedBox(width: 12),
                  CountUp(
                    key: const ValueKey('td-week-percent'),
                    value: week * 100,
                    format: (v) => '${v.round()}% this week',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: TdPalette.ink,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The original row of four team faces under the day pills.
class TeamRow extends StatelessWidget {
  const TeamRow({super.key, this.onTap, this.keyPrefix = 'td-team'});

  final ValueChanged<Member>? onTap;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final m in team)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: TdPressable(
              key: ValueKey('$keyPrefix-${m.id}'),
              onTap: onTap == null ? null : () => onTap!(m),
              scale: 0.88,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF8F7FB0).withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TdAvatar(m, size: 46),
              ),
            ),
          ),
      ],
    );
  }
}

/// The floating dark toast with an Undo action.
void showUndo(BuildContext context, String message, VoidCallback onUndo) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      key: const ValueKey('td-toast'),
      behavior: SnackBarBehavior.floating,
      backgroundColor: TdPalette.ink,
      elevation: 0,
      margin: const EdgeInsets.fromLTRB(18, 0, 18, 22),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      duration: const Duration(seconds: 3),
      content: Text(
        message,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      action: SnackBarAction(
        key: const ValueKey('td-undo'),
        label: 'Undo',
        textColor: TdPalette.gradA,
        onPressed: onUndo,
      ),
    ),
  );
}
