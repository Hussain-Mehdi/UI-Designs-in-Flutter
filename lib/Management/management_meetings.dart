import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'management_home.dart';
import 'management_model.dart';
import 'management_schedule.dart';
import 'management_style.dart';

/// The week of meetings: a day strip with a sliding pill, the up-next card
/// with a live countdown, and the day's timeline with a "now" line.
class MeetingsTab extends StatefulWidget {
  const MeetingsTab({super.key});

  @override
  State<MeetingsTab> createState() => _MeetingsTabState();
}

class _MeetingsTabState extends State<MeetingsTab> {
  int _day = 0;
  int _from = 0;
  String? _open;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  DateTime get _today => dateOnly(MgmtClock.now());
  DateTime _date(int i) => _today.add(Duration(days: i));

  void _pick(int i) {
    if (i == _day) return;
    HapticFeedback.selectionClick();
    setState(() {
      _from = _day;
      _day = i;
      _open = null;
    });
  }

  Future<void> _add() async {
    final m = await showScheduleSheet(context);
    if (m != null && mounted) {
      setState(() {
        _from = _day;
        _day = m.dayOffset;
        _open = m.id;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return ValueListenableBuilder<List<Meeting>>(
      valueListenable: MgmtStore.meetings,
      builder: (context, _, _) {
        final day = _date(_day);
        final list = MgmtStore.on(day);
        final forward = _day >= _from;
        return ListView(
          key: const ValueKey('mgmt-meet-scroll'),
          padding: EdgeInsets.only(top: pad.top, bottom: pad.bottom + 110),
          physics: const BouncingScrollPhysics(),
          children: [
            MgmtEntrance(
              offset: const Offset(0, -10),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 14, 16, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Meetings',
                            style: TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w700,
                              color: MgmtPalette.navy,
                            ),
                          ),
                          Text(
                            monthLabel(day),
                            style: const TextStyle(
                              fontSize: 14,
                              color: MgmtPalette.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    MgmtPressable(
                      key: const ValueKey('mgmt-meet-add'),
                      onTap: _add,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: MgmtPalette.navy,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: MgmtPalette.navy.withValues(alpha: 0.3),
                              blurRadius: 14,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.add_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            MgmtEntrance(
              delay: const Duration(milliseconds: 120),
              child: _WeekStrip(
                days: [for (var i = 0; i < 7; i++) _date(i)],
                selected: _day,
                onPick: _pick,
              ),
            ),
            const SizedBox(height: 18),
            AnimatedSwitcher(
              duration: MgmtMotion.of(context, MgmtMotion.medium),
              switchInCurve: MgmtMotion.emphasized,
              switchOutCurve: Curves.easeIn,
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.topCenter,
                children: [...previous, ?current],
              ),
              transitionBuilder: (child, a) {
                final incoming = child.key == ValueKey('day-$_day');
                final dx = (incoming == forward) ? 0.25 : -0.25;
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
              child: Column(
                key: ValueKey('day-$_day'),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _UpNext(
                      meetings: list,
                      isToday: _day == 0,
                      onAdd: _add,
                    ),
                  ),
                  const SizedBox(height: 22),
                  if (list.isNotEmpty)
                    _Timeline(
                      meetings: list,
                      isToday: _day == 0,
                      open: _open,
                      onToggle: (id) {
                        HapticFeedback.selectionClick();
                        setState(() => _open = _open == id ? null : id);
                      },
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.days,
    required this.selected,
    required this.onPick,
  });

  final List<DateTime> days;
  final int selected;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth / days.length;
          return SizedBox(
            height: 76,
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: MgmtMotion.of(context, MgmtMotion.medium),
                  curve: const Cubic(0.3, 1.25, 0.5, 1),
                  left: w * selected + 3,
                  width: w - 6,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: MgmtPalette.navy,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: MgmtPalette.navy.withValues(alpha: 0.3),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final (i, d) in days.indexed)
                      Expanded(
                        child: GestureDetector(
                          key: ValueKey('mgmt-day-$i'),
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onPick(i),
                          child: _DayCell(
                            day: d,
                            selected: i == selected,
                            busy: MgmtStore.on(d).isNotEmpty,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.selected,
    required this.busy,
  });

  final DateTime day;
  final bool selected;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final d = MgmtMotion.of(context, MgmtMotion.quick);
    final fg = selected ? Colors.white : MgmtPalette.navy;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedDefaultTextStyle(
          duration: d,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white70 : MgmtPalette.grey,
          ),
          child: Text(weekdayLabel(day)),
        ),
        const SizedBox(height: 4),
        AnimatedDefaultTextStyle(
          duration: d,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: fg,
          ),
          child: Text('${day.day}'),
        ),
        const SizedBox(height: 5),
        AnimatedContainer(
          duration: d,
          width: busy ? 5 : 0,
          height: 5,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected ? Colors.white : MgmtPalette.navy,
          ),
        ),
      ],
    );
  }
}

/// The navy card for the next meeting of the day, or a calm empty state.
class _UpNext extends StatelessWidget {
  const _UpNext({
    required this.meetings,
    required this.isToday,
    required this.onAdd,
  });

  final List<Meeting> meetings;
  final bool isToday;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final now = MgmtClock.now();
    final upcoming = [
      for (final m in meetings)
        if (!m.isOver(now)) m,
    ];
    if (upcoming.isEmpty) {
      return _EmptyDay(done: meetings.isNotEmpty, onAdd: onAdd);
    }
    final m = upcoming.first;
    final live = m.isLive(now);
    final elapsed = live
        ? now.difference(m.start).inSeconds / (m.minutes * 60)
        : 0.0;
    return Container(
      key: const ValueKey('mgmt-up-next'),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [MgmtPalette.navy, MgmtPalette.deep],
        ),
        boxShadow: [
          BoxShadow(
            color: MgmtPalette.navy.withValues(alpha: 0.3),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: live
                      ? MgmtPalette.live
                      : Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  live ? 'LIVE NOW' : 'UP NEXT',
                  style: const TextStyle(
                    fontSize: 10,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                isToday ? countdown(m, now) : weekdayLabel(m.start),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            m.title,
            key: const ValueKey('mgmt-up-next-title'),
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.schedule_rounded,
                size: 15,
                color: Colors.white.withValues(alpha: 0.75),
              ),
              const SizedBox(width: 5),
              Flexible(
                flex: 3,
                child: Text(
                  '${timeLabel(m.start)} – ${timeLabel(m.end)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                m.kind == MeetingKind.video
                    ? Icons.videocam_rounded
                    : Icons.meeting_room_rounded,
                size: 15,
                color: Colors.white.withValues(alpha: 0.75),
              ),
              const SizedBox(width: 5),
              Flexible(
                flex: 2,
                child: Text(
                  m.place,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ),
            ],
          ),
          if (live) ...[
            const SizedBox(height: 12),
            MgmtProgressBar(
              value: elapsed,
              color: Colors.white,
              track: Colors.white.withValues(alpha: 0.2),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              AvatarStack(
                ids: m.attendees,
                size: 30,
                max: 4,
                ring: MgmtPalette.navy,
              ),
              const Spacer(),
              Builder(
                builder: (b) => MgmtPressable(
                  key: const ValueKey('mgmt-hero-join'),
                  onTap: () => joinMeeting(b, m),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          m.kind == MeetingKind.video
                              ? Icons.videocam_rounded
                              : Icons.login_rounded,
                          size: 18,
                          color: MgmtPalette.navy,
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'Join',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: MgmtPalette.navy,
                          ),
                        ),
                      ],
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

class _EmptyDay extends StatelessWidget {
  const _EmptyDay({required this.done, required this.onAdd});

  final bool done;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('mgmt-empty-day'),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: BoxDecoration(
        color: MgmtPalette.tile,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(
              done ? Icons.task_alt_rounded : Icons.wb_sunny_outlined,
              color: MgmtPalette.navy,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  done ? 'All done for today' : 'No meetings',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: MgmtPalette.navy,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Enjoy the focus time.',
                  style: TextStyle(fontSize: 12.5, color: MgmtPalette.grey),
                ),
              ],
            ),
          ),
          MgmtPressable(
            key: const ValueKey('mgmt-meet-empty-add'),
            onTap: onAdd,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: MgmtPalette.navy,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Schedule',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({
    required this.meetings,
    required this.isToday,
    required this.open,
    required this.onToggle,
  });

  final List<Meeting> meetings;
  final bool isToday;
  final String? open;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final now = MgmtClock.now();
    // The "now" line sits before the first meeting that hasn't started.
    final nowIndex = isToday
        ? meetings.indexWhere((m) => m.start.isAfter(now))
        : -2;
    final rows = <Widget>[];
    for (final (i, m) in meetings.indexed) {
      if (i == nowIndex) rows.add(_NowLine(now: now));
      rows.add(
        MgmtEntrance(
          key: ValueKey('tl-${m.id}'),
          delay: Duration(milliseconds: 120 + 70 * math.min(i, 5)),
          child: _MeetingCard(
            meeting: m,
            open: open == m.id,
            onToggle: () => onToggle(m.id),
          ),
        ),
      );
    }
    if (nowIndex == -1 && meetings.every((m) => m.isOver(now))) {
      rows.add(_NowLine(now: now));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(22, 0, 22, 8),
          child: Text(
            'Schedule',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: MgmtPalette.navy,
            ),
          ),
        ),
        ...rows,
      ],
    );
  }
}

class _NowLine extends StatelessWidget {
  const _NowLine({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: const ValueKey('mgmt-now-line'),
      padding: const EdgeInsets.fromLTRB(16, 4, 20, 4),
      child: Row(
        children: [
          SizedBox(
            width: 62,
            child: Text(
              timeLabel(now),
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: MgmtPalette.live,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 9,
            height: 9,
            decoration: const BoxDecoration(
              color: MgmtPalette.live,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(child: Container(height: 1.5, color: MgmtPalette.live)),
        ],
      ),
    );
  }
}

class _MeetingCard extends StatelessWidget {
  const _MeetingCard({
    required this.meeting,
    required this.open,
    required this.onToggle,
  });

  final Meeting meeting;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final m = meeting;
    final now = MgmtClock.now();
    final over = m.isOver(now);
    final live = m.isLive(now);
    final project = m.projectId == null
        ? null
        : MgmtStore.project(m.projectId!);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 5, 20, 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 62,
            child: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(
                timeLabel(m.start),
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: over ? MgmtPalette.grey : MgmtPalette.navy,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _Fresh(
              id: m.id,
              child: MgmtPressable(
                key: ValueKey('mgmt-meeting-${m.id}'),
                scale: 0.98,
                onTap: onToggle,
                child: AnimatedOpacity(
                  duration: MgmtMotion.of(context, MgmtMotion.quick),
                  opacity: over && !open ? 0.55 : 1,
                  child: AnimatedContainer(
                    duration: MgmtMotion.of(context, MgmtMotion.medium),
                    curve: MgmtMotion.emphasized,
                    padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                    decoration: BoxDecoration(
                      color: open ? MgmtPalette.page : MgmtPalette.tile,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: live
                            ? MgmtPalette.live
                            : open
                            ? MgmtPalette.tileDeep
                            : MgmtPalette.tile,
                        width: 1.5,
                      ),
                      boxShadow: open
                          ? [
                              BoxShadow(
                                color: MgmtPalette.navy.withValues(alpha: 0.1),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                m.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: MgmtPalette.navy,
                                ),
                              ),
                            ),
                            if (over)
                              const Icon(
                                Icons.check_circle_rounded,
                                size: 18,
                                color: MgmtPalette.success,
                              )
                            else if (live)
                              const _LiveTag(),
                            AnimatedRotation(
                              turns: open ? 0.5 : 0,
                              duration: MgmtMotion.of(
                                context,
                                MgmtMotion.medium,
                              ),
                              child: const Icon(
                                Icons.expand_more_rounded,
                                color: MgmtPalette.navy,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${m.minutes} min · ${m.place}'
                          '${project == null ? '' : ' · ${project.name}'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: MgmtPalette.grey,
                          ),
                        ),
                        const SizedBox(height: 10),
                        AvatarStack(
                          ids: m.attendees,
                          size: 26,
                          max: 4,
                          ring: open ? MgmtPalette.page : MgmtPalette.tile,
                        ),
                        AnimatedSize(
                          duration: MgmtMotion.size(context, MgmtMotion.medium),
                          curve: MgmtMotion.emphasized,
                          alignment: Alignment.topCenter,
                          child: open
                              ? _Details(meeting: m)
                              : const SizedBox(width: double.infinity),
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

class _LiveTag extends StatelessWidget {
  const _LiveTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 4),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: MgmtPalette.live,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'LIVE',
        style: TextStyle(
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// A newly scheduled meeting glows once when it first appears.
class _Fresh extends StatefulWidget {
  const _Fresh({required this.id, required this.child});

  final String id;
  final Widget child;

  @override
  State<_Fresh> createState() => _FreshState();
}

class _FreshState extends State<_Fresh> {
  late final bool _glow = MgmtStore.fresh.value == widget.id;

  @override
  void initState() {
    super.initState();
    if (_glow) {
      Future.delayed(const Duration(milliseconds: 1800), () {
        if (MgmtStore.fresh.value == widget.id) MgmtStore.fresh.value = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_glow) return widget.child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: MgmtMotion.of(context, const Duration(milliseconds: 1800)),
      curve: Curves.easeIn,
      child: widget.child,
      builder: (context, t, child) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: MgmtPalette.navy.withValues(alpha: 0.45 * t),
              blurRadius: 24 * t,
              spreadRadius: 3 * t,
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.meeting});

  final Meeting meeting;

  @override
  Widget build(BuildContext context) {
    final m = meeting;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Agenda',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: MgmtPalette.grey,
            ),
          ),
          const SizedBox(height: 6),
          for (final (i, a) in m.agenda.indexed)
            MgmtEntrance(
              delay: Duration(milliseconds: 80 + 50 * i),
              offset: const Offset(0, 10),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: MgmtPalette.navy,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        a,
                        style: const TextStyle(
                          fontSize: 13,
                          color: MgmtPalette.navy,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 10),
          Text(
            m.attendees.map((id) => personById(id).first).join(', '),
            style: const TextStyle(fontSize: 12, color: MgmtPalette.grey),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: Builder(
                  builder: (b) => MgmtPressable(
                    key: ValueKey('mgmt-join-${m.id}'),
                    onTap: () => joinMeeting(b, m),
                    child: Container(
                      height: 42,
                      decoration: BoxDecoration(
                        color: MgmtPalette.navy,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.videocam_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                          SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Join',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(flex: 3, child: _RemindButton(meetingId: m.id)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Toggles a reminder; the bell swings and fills when turned on.
class _RemindButton extends StatelessWidget {
  const _RemindButton({required this.meetingId});

  final String meetingId;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: MgmtStore.reminders,
      builder: (context, set, _) {
        final on = set.contains(meetingId);
        return MgmtPressable(
          key: ValueKey('mgmt-remind-$meetingId'),
          onTap: () {
            HapticFeedback.selectionClick();
            MgmtStore.toggleReminder(meetingId);
          },
          child: AnimatedContainer(
            duration: MgmtMotion.of(context, MgmtMotion.quick),
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: on ? MgmtPalette.amber : MgmtPalette.tile,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  key: ValueKey(on),
                  tween: Tween(begin: on ? 0 : 1, end: 1),
                  duration: MgmtMotion.of(
                    context,
                    const Duration(milliseconds: 600),
                  ),
                  builder: (context, t, child) => Transform.rotate(
                    alignment: Alignment.topCenter,
                    angle: math.sin(t * math.pi * 5) * 0.4 * (1 - t),
                    child: child,
                  ),
                  child: Icon(
                    on
                        ? Icons.notifications_active_rounded
                        : Icons.notifications_none_rounded,
                    size: 18,
                    color: on ? Colors.white : MgmtPalette.navy,
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    on ? 'Reminder on' : 'Remind me',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: on ? Colors.white : MgmtPalette.navy,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
