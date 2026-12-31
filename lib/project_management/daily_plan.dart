import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'pm_model.dart';
import 'pm_sheets.dart';
import 'pm_style.dart';
import 'pm_transitions.dart';

/// The original "Messaging ID" screen, now a live daily plan for any project.
///
/// It opens with a colour wash from the tapped card: the card turns into the
/// project's pastel and fills the screen, then the white sheet rises. The
/// sheet can be dragged down by its handle to close.
class DailyPlan extends StatefulWidget {
  const DailyPlan({
    super.key,
    this.projectId = 'messaging',
    this.origin = Rect.zero,
    this.preview,
  });

  final String projectId;
  final Rect origin;
  final Widget? preview;

  @override
  State<DailyPlan> createState() => _DailyPlanState();
}

class _DailyPlanState extends State<DailyPlan>
    with SingleTickerProviderStateMixin {
  late final AnimationController _settle =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 380),
      )..addListener(
        () => setState(() => _drag = _settleFrom * (1 - _settle.value)),
      );

  double _drag = 0;
  double _settleFrom = 0;
  bool _closing = false;

  void _close() {
    if (_closing) return;
    _closing = true;
    Navigator.of(context).maybePop();
  }

  void _onDrag(DragUpdateDetails d) {
    if (_closing) return;
    _settle.stop();
    setState(() => _drag = math.max(0, _drag + d.delta.dy));
  }

  void _onDragEnd(DragEndDetails d) {
    if (_closing) return;
    final v = d.primaryVelocity ?? 0;
    if (_drag > 140 || v > 700) {
      _close();
      return;
    }
    _settleFrom = _drag;
    if (PmMotion.reduced(context)) {
      setState(() => _drag = 0);
    } else {
      _settle.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _settle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final animation =
        ModalRoute.of(context)?.animation ?? kAlwaysCompleteAnimation;
    final project = PmStore.byId(widget.projectId);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        var t = animation.value;
        if (PmMotion.reduced(context)) {
          t =
              animation.status == AnimationStatus.reverse ||
                  animation.status == AnimationStatus.dismissed
              ? 0
              : 1;
        }
        final ph = WashPhases(t);
        final media = MediaQuery.of(context);
        final top = media.padding.top;
        final sheetTop = top + 111;
        final travel = media.size.height - sheetTop;
        final sheetY = math.max(_drag, (1 - ph.sheet) * travel);
        // Dragging lets the pastel breathe back a little.
        final pull = (_drag / travel).clamp(0.0, 1.0);
        return Material(
          type: MaterialType.transparency,
          child: Stack(
            children: [
              Positioned.fill(
                child: WashStage(
                  phases: ph,
                  origin: widget.origin,
                  color: project.color,
                  preview: widget.preview,
                ),
              ),
              Positioned(
                top: top + 10,
                left: 10,
                right: 10,
                child: IgnorePointer(
                  ignoring: ph.chrome < 0.5,
                  child: Opacity(
                    opacity: ph.chrome * (1 - pull * 0.6),
                    child: Transform.translate(
                      offset: Offset(0, -12 * (1 - ph.chrome)),
                      child: _TopBar(
                        onClose: _close,
                        onMore: () => _more(project),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: sheetTop - 58 + sheetY,
                height: 58,
                child: Opacity(
                  opacity: ph.chrome,
                  child: GestureDetector(
                    key: const ValueKey('pm-plan-handle'),
                    behavior: HitTestBehavior.opaque,
                    onVerticalDragUpdate: _onDrag,
                    onVerticalDragEnd: _onDragEnd,
                    child: Align(
                      alignment: const Alignment(0, 0.45),
                      child: Container(
                        height: 3,
                        width: 100,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: const Color(0xFFA5A5A5),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: sheetTop + sheetY,
                height: travel,
                child: Opacity(
                  opacity: (ph.sheet * 3).clamp(0.0, 1.0),
                  child: _PlanSheet(
                    projectId: widget.projectId,
                    onDrag: _onDrag,
                    onDragEnd: _onDragEnd,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _more(PmProject project) async {
    final action = await showPlanActions(context, project.id);
    if (!mounted || action == null) return;
    switch (action) {
      case PlanAction.add:
        _PlanSheet.focusAdd.value++;
      case PlanAction.timer:
        PmStore.startStop(project.id);
      case PlanAction.complete:
        PmStore.completeAll(project.id);
    }
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onClose, required this.onMore});

  final VoidCallback onClose;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        PmPressable(
          key: const ValueKey('pm-plan-close'),
          onTap: onClose,
          scale: 0.88,
          child: Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.black12),
            ),
            child: const Icon(Icons.close, size: 20, color: PmPalette.ink),
          ),
        ),
        PmPressable(
          key: const ValueKey('pm-plan-more'),
          onTap: onMore,
          scale: 0.88,
          child: const SizedBox(
            height: 40,
            width: 40,
            child: Icon(Icons.more_horiz, size: 25, color: PmPalette.ink),
          ),
        ),
      ],
    );
  }
}

class _PlanSheet extends StatefulWidget {
  const _PlanSheet({
    required this.projectId,
    required this.onDrag,
    required this.onDragEnd,
  });

  final String projectId;
  final GestureDragUpdateCallback onDrag;
  final GestureDragEndCallback onDragEnd;

  /// Bumped by the "Add a plan" action in the more menu.
  static final ValueNotifier<int> focusAdd = ValueNotifier(0);

  @override
  State<_PlanSheet> createState() => _PlanSheetState();
}

class _PlanSheetState extends State<_PlanSheet> {
  bool _all = false;
  bool _adding = false;
  final _field = TextEditingController();
  final _focus = FocusNode();
  late List<String> _order;
  Timer? _tick;

  PmProject get _p => PmStore.byId(widget.projectId);

  @override
  void initState() {
    super.initState();
    _order = _sorted();
    PmStore.projects.addListener(_sync);
    PmStore.tracking.addListener(_syncTimer);
    _PlanSheet.focusAdd.addListener(_openAdd);
    _syncTimer();
  }

  /// Open tasks first; the order is fixed while the sheet is open so rows
  /// don't jump when ticked.
  List<String> _sorted() => [
    for (final t in _p.tasks)
      if (!t.done) t.id,
    for (final t in _p.tasks)
      if (t.done) t.id,
  ];

  void _sync() {
    final ids = _p.tasks.map((t) => t.id).toSet();
    final missing = ids.difference(_order.toSet());
    setState(() => _order = [..._order.where(ids.contains), ...missing]);
  }

  void _syncTimer() {
    final running = PmStore.tracking.value == widget.projectId;
    if (running && _tick == null) {
      _tick = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    } else if (!running) {
      _tick?.cancel();
      _tick = null;
    }
    if (mounted) setState(() {});
  }

  void _openAdd() {
    setState(() {
      _adding = true;
      _all = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  void _submit() {
    final title = _field.text.trim();
    if (title.isEmpty) return;
    PmStore.add(
      projectId: widget.projectId,
      title: title,
      dueInDays: 0,
      assignee: me.id,
      minutes: 30,
    );
    _field.clear();
    _focus.unfocus();
    setState(() {
      _adding = false;
      _all = true;
    });
  }

  @override
  void dispose() {
    PmStore.projects.removeListener(_sync);
    PmStore.tracking.removeListener(_syncTimer);
    _PlanSheet.focusAdd.removeListener(_openAdd);
    _tick?.cancel();
    _field.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Rows cascade in while the sheet rises; anything added later shows at
  /// once instead of waiting for its place in the cascade.
  final DateTime _openedAt = DateTime.now();

  Widget _stagger(int i, Widget child) => PmEntrance(
    delay: DateTime.now().difference(_openedAt).inMilliseconds > 1200
        ? Duration.zero
        : Duration(milliseconds: 360 + i * 70),
    offset: const Offset(0, 22),
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final p = _p;
    final byId = {for (final t in p.tasks) t.id: t};
    final rows = _order.map((id) => byId[id]!).toList();
    final shown = _all ? rows : rows.take(3).toList();
    final percent = (p.progress * 100).round();
    final complete = p.complete;
    final running = PmStore.tracking.value == p.id;
    final tracked = PmStore.trackedNow(p);

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.elliptical(30, 30),
          topRight: Radius.elliptical(30, 30),
        ),
        color: Colors.white,
      ),
      child: ListView(
        key: const ValueKey('pm-plan-scroll'),
        padding: EdgeInsets.fromLTRB(
          0,
          0,
          0,
          MediaQuery.paddingOf(context).bottom + 30,
        ),
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onVerticalDragUpdate: widget.onDrag,
            onVerticalDragEnd: widget.onDragEnd,
            child: Padding(
              padding: const EdgeInsets.only(
                top: 40,
                left: 30,
                right: 30,
                bottom: 5,
              ),
              child: _stagger(
                0,
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        p.name,
                        key: const ValueKey('pm-plan-title'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          color: PmPalette.ink,
                        ),
                      ),
                    ),
                    if (rows.length > 3)
                      PmPressable(
                        key: const ValueKey('pm-plan-see-all'),
                        onTap: () => setState(() => _all = !_all),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: AnimatedSwitcher(
                            duration: PmMotion.of(
                              context,
                              const Duration(milliseconds: 220),
                            ),
                            child: Text(
                              _all ? 'Show less' : 'See All',
                              key: ValueKey(_all),
                              style: const TextStyle(
                                fontSize: 14,
                                color: PmPalette.grey,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 20, top: 26, right: 20),
            child: _stagger(
              1,
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Your daily plans',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: PmPalette.ink,
                      ),
                    ),
                  ),
                  CountUp(
                    key: const ValueKey('pm-plan-percent'),
                    value: percent.toDouble(),
                    format: (v) => '${v.round()}%',
                    style: TextStyle(
                      fontSize: 14,
                      color: complete ? PmPalette.success : PmPalette.grey,
                      fontWeight: complete ? FontWeight.w700 : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 20, top: 10, right: 20),
            child: _stagger(
              1,
              TweenAnimationBuilder<Color?>(
                tween: ColorTween(
                  end: complete ? PmPalette.success : Colors.black,
                ),
                duration: PmMotion.of(
                  context,
                  const Duration(milliseconds: 400),
                ),
                builder: (context, c, _) =>
                    PmProgressBar(value: p.progress, color: c!),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 20, top: 15),
            child: _stagger(
              2,
              RollText(
                complete
                    ? 'All ${p.tasks.length} completed'
                    : '${p.done} of ${p.tasks.length} completed',
                style: TextStyle(
                  color: complete ? PmPalette.success : Colors.black26,
                  fontWeight: complete ? FontWeight.w600 : null,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          AnimatedSize(
            duration: PmMotion.size(context, const Duration(milliseconds: 420)),
            curve: PmMotion.emphasized,
            alignment: Alignment.topCenter,
            child: Column(
              children: [
                for (var i = 0; i < shown.length; i++)
                  _stagger(
                    3 + i,
                    _PlanRow(
                      key: ValueKey('pm-task-${shown[i].id}'),
                      task: shown[i],
                      onTap: () => PmStore.toggle(p.id, shown[i].id),
                    ),
                  ),
              ],
            ),
          ),
          _stagger(
            6,
            _AddPlan(
              open: _adding,
              field: _field,
              focus: _focus,
              onOpen: _openAdd,
              onSubmit: _submit,
              onCancel: () {
                _focus.unfocus();
                setState(() => _adding = false);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: _stagger(
              7,
              Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      key: const ValueKey('pm-finished'),
                      value: CountUp(
                        value: p.finished.toDouble(),
                        style: _statStyle,
                      ),
                      icon: Icons.assignment_turned_in_rounded,
                      label: 'Task Finished',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _StatTile(
                      key: const ValueKey('pm-timer'),
                      onTap: () => PmStore.startStop(p.id),
                      running: running,
                      value: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                trackedLabel(tracked),
                                key: const ValueKey('pm-tracked'),
                                style: _statStyle,
                              ),
                            ),
                          ),
                          if (running) ...[
                            const SizedBox(width: 4),
                            Text(
                              '${(tracked % 60).toString().padLeft(2, '0')}s',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: PmPalette.urgent,
                              ),
                            ),
                          ],
                        ],
                      ),
                      icon: running
                          ? Icons.pause_circle_filled_rounded
                          : Icons.access_time_filled,
                      label: running ? 'Tracking…' : 'Tracked Time',
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 20, top: 30, right: 20),
            child: _stagger(8, _Overview(text: p.overview)),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 20, top: 30, right: 20),
            child: _stagger(
              9,
              const Text(
                'Members Connected',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: PmPalette.ink,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 15, top: 10),
            child: SizedBox(height: 56, child: _Members(project: p)),
          ),
        ],
      ),
    );
  }
}

const TextStyle _statStyle = TextStyle(
  fontSize: 22,
  fontWeight: FontWeight.bold,
  color: PmPalette.ink,
);

/// One plan: a ring that fills and draws a check, and a title that strikes.
class _PlanRow extends StatelessWidget {
  const _PlanRow({super.key, required this.task, required this.onTap});

  final PlanTask task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final done = task.done;
    final urgent = !done && task.dueInDays <= 0;
    final ms = PmMotion.of(context, const Duration(milliseconds: 320));
    return ValueListenableBuilder<Set<String>>(
      valueListenable: PmStore.fresh,
      builder: (context, fresh, child) {
        final glow = fresh.contains(task.id);
        if (glow) {
          Future.delayed(const Duration(milliseconds: 1400), () {
            PmStore.seen(task.id);
          });
        }
        return AnimatedContainer(
          duration: PmMotion.of(context, const Duration(milliseconds: 600)),
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          decoration: BoxDecoration(
            color: glow ? PmPalette.tile.withValues(alpha: 0.55) : null,
            borderRadius: BorderRadius.circular(12),
          ),
          child: child,
        );
      },
      child: PmPressable(
        onTap: onTap,
        scale: 0.98,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(
            children: [
              _Check(done: done),
              const SizedBox(width: 12),
              Expanded(
                child: AnimatedDefaultTextStyle(
                  duration: ms,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: done ? PmPalette.grey : PmPalette.title,
                    decoration: done
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                    decorationColor: PmPalette.grey,
                  ),
                  child: Text(
                    task.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AnimatedOpacity(
                duration: ms,
                opacity: done ? 0.45 : 1,
                child: Text(
                  done ? 'Done' : dueShort(task.dueInDays),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: urgent ? PmPalette.urgent : PmPalette.soft,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Avatar(memberById(task.assignee), radius: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: done ? 1 : 0),
      duration: PmMotion.of(context, const Duration(milliseconds: 420)),
      curve: PmMotion.emphasized,
      builder: (context, v, _) {
        // A small overshoot as the ring fills.
        final pop = 1 + 0.18 * math.sin(v * math.pi);
        return Transform.scale(
          scale: pop,
          child: CustomPaint(
            size: const Size.square(22),
            painter: _CheckPainter(v),
          ),
        );
      },
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.t);

  final double t;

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
        ..color = Color.lerp(const Color(0xFFBDBDBD), Colors.black, t)!,
    );
    if (t <= 0) return;
    canvas.drawCircle(c, (r - 1) * t, Paint()..color = Colors.black);
    final draw = ((t - 0.35) / 0.65).clamp(0.0, 1.0);
    if (draw <= 0) return;
    final path = Path()
      ..moveTo(size.width * 0.28, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.67)
      ..lineTo(size.width * 0.73, size.height * 0.36);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * draw),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.t != t;
}

class _AddPlan extends StatelessWidget {
  const _AddPlan({
    required this.open,
    required this.field,
    required this.focus,
    required this.onOpen,
    required this.onSubmit,
    required this.onCancel,
  });

  final bool open;
  final TextEditingController field;
  final FocusNode focus;
  final VoidCallback onOpen;
  final VoidCallback onSubmit;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: AnimatedSwitcher(
        duration: PmMotion.of(context, const Duration(milliseconds: 300)),
        switchInCurve: PmMotion.emphasized,
        transitionBuilder: (child, a) => FadeTransition(
          opacity: a,
          child: SizeTransition(
            sizeFactor: a,
            alignment: Alignment.topCenter,
            child: child,
          ),
        ),
        child: open
            ? Container(
                key: const ValueKey('open'),
                padding: const EdgeInsets.only(left: 14, right: 6),
                decoration: BoxDecoration(
                  color: PmPalette.page,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const ValueKey('pm-plan-field'),
                        controller: field,
                        focusNode: focus,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => onSubmit(),
                        style: const TextStyle(fontSize: 14),
                        decoration: const InputDecoration(
                          hintText: 'What needs doing today?',
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('pm-plan-cancel'),
                      onPressed: onCancel,
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: PmPalette.grey,
                      ),
                    ),
                    PmPressable(
                      key: const ValueKey('pm-plan-submit'),
                      onTap: onSubmit,
                      scale: 0.9,
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: const BoxDecoration(
                          color: Colors.black,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_upward_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : PmPressable(
                key: const ValueKey('pm-plan-add'),
                onTap: onOpen,
                scale: 0.98,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Icon(Icons.add_rounded, size: 20, color: PmPalette.soft),
                      SizedBox(width: 12),
                      Text(
                        'Add a plan',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: PmPalette.soft,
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

/// The original butter-yellow tile. When [running], a soft ring pulses.
class _StatTile extends StatefulWidget {
  const _StatTile({
    super.key,
    required this.value,
    required this.icon,
    required this.label,
    this.onTap,
    this.running = false,
  });

  final Widget value;
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool running;

  @override
  State<_StatTile> createState() => _StatTileState();
}

class _StatTileState extends State<_StatTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_StatTile old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.running && !PmMotion.reduced(context)) {
      if (!_pulse.isAnimating) _pulse.repeat();
    } else {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PmPressable(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) {
          final p = _pulse.value;
          return Container(
            height: 90,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: PmPalette.tile,
              boxShadow: widget.running
                  ? [
                      BoxShadow(
                        color: const Color(0xFFF5B83A)
                            .withValues(alpha: 0.55 * (1 - p)),
                        spreadRadius: 6 * p,
                        blurRadius: 2,
                      ),
                    ]
                  : null,
            ),
            child: child,
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Row(
                children: [
                  Expanded(child: widget.value),
                  if (widget.onTap != null)
                    AnimatedSwitcher(
                      duration: PmMotion.of(
                        context,
                        const Duration(milliseconds: 260),
                      ),
                      transitionBuilder: (c, a) =>
                          ScaleTransition(scale: a, child: c),
                      child: Icon(
                        widget.running
                            ? Icons.stop_circle_outlined
                            : Icons.play_circle_outline_rounded,
                        key: ValueKey(widget.running),
                        size: 22,
                        color: PmPalette.title,
                      ),
                    ),
                ],
              ),
              Row(
                children: [
                  Icon(widget.icon, size: 14, color: PmPalette.title),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF747474),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Overview extends StatefulWidget {
  const _Overview({required this.text});

  final String text;

  @override
  State<_Overview> createState() => _OverviewState();
}

class _OverviewState extends State<_Overview> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Overview',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: PmPalette.ink,
          ),
        ),
        const SizedBox(height: 10),
        AnimatedSize(
          duration: PmMotion.size(context, const Duration(milliseconds: 360)),
          curve: PmMotion.emphasized,
          alignment: Alignment.topCenter,
          child: Text(
            widget.text,
            key: const ValueKey('pm-overview'),
            maxLines: _open ? null : 3,
            overflow: _open ? TextOverflow.visible : TextOverflow.ellipsis,
            style: const TextStyle(color: PmPalette.soft, height: 1.4),
          ),
        ),
        PmPressable(
          key: const ValueKey('pm-overview-more'),
          onTap: () => setState(() => _open = !_open),
          child: Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 2),
            child: Text(
              _open ? 'Show less' : 'Read more',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: PmPalette.ink,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Members extends StatelessWidget {
  const _Members({required this.project});

  final PmProject project;

  @override
  Widget build(BuildContext context) {
    final team = project.team.map(memberById).toList();
    final faces = team.take(4).toList();
    final extra = team.length - faces.length;
    return ListView(
      scrollDirection: Axis.horizontal,
      children: [
        for (var i = 0; i < faces.length; i++)
          PmEntrance(
            delay: Duration(milliseconds: 760 + i * 70),
            offset: Offset.zero,
            scale: 0.6,
            child: Padding(
              padding: const EdgeInsets.only(left: 5),
              child: PmPressable(
                key: ValueKey('pm-plan-member-${faces[i].id}'),
                onTap: () => showMemberSheet(context, faces[i].id),
                child: Avatar(faces[i], radius: 25, dot: true),
              ),
            ),
          ),
        if (extra > 0)
          PmEntrance(
            delay: Duration(milliseconds: 760 + faces.length * 70),
            offset: Offset.zero,
            scale: 0.6,
            child: Padding(
              padding: const EdgeInsets.only(left: 5),
              child: PmPressable(
                key: const ValueKey('pm-plan-members-more'),
                onTap: () =>
                    showTeamSheet(context, project.team, title: project.name),
                child: CircleAvatar(
                  backgroundColor: PmPalette.chip,
                  radius: 25,
                  child: Text(
                    '+$extra',
                    style: const TextStyle(color: PmPalette.ink),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
