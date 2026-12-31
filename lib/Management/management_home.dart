import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'management_call.dart';
import 'management_model.dart';
import 'management_project.dart';
import 'management_schedule.dart';
import 'management_style.dart';
import 'management_transitions.dart';

/// The original Home: greeting, search, the welcome card and the grid of
/// ongoing projects, with a slim "next meeting" bar added under the card.
class HomeTab extends StatefulWidget {
  const HomeTab({super.key, required this.onProfile, required this.onMeetings});

  final VoidCallback onProfile;
  final VoidCallback onMeetings;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final TextEditingController _search = TextEditingController();
  bool _all = false;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(Project p, Rect origin) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      mgmtFlipRoute(
        ProjectPage(projectId: p.id),
        origin,
        ProjectCard(project: p, highlighted: _isFirst(p)),
      ),
    );
  }

  bool _isFirst(Project p) => MgmtStore.projects.value.first.id == p.id;

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final now = MgmtClock.now();
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: ListView(
        key: const ValueKey('mgmt-home-scroll'),
        padding: EdgeInsets.only(top: pad.top, bottom: pad.bottom + 110),
        physics: const BouncingScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          MgmtEntrance(
            offset: const Offset(0, -10),
            child: _Header(onProfile: widget.onProfile),
          ),
          const SizedBox(height: 6),
          const Padding(
            padding: EdgeInsets.only(left: 25),
            child: _RiseText(
              'Hi, Jennifer!',
              delay: 80,
              style: TextStyle(
                color: MgmtPalette.navy,
                fontSize: 25,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 25),
            child: _RiseText(
              greeting(now),
              delay: 160,
              style: const TextStyle(fontSize: 14, color: MgmtPalette.grey),
            ),
          ),
          MgmtEntrance(
            delay: const Duration(milliseconds: 220),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 15, 20, 0),
              child: _SearchField(controller: _search),
            ),
          ),
          MgmtEntrance(
            delay: const Duration(milliseconds: 300),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: _WelcomeCard(onSchedule: () => showScheduleSheet(context)),
            ),
          ),
          MgmtEntrance(
            delay: const Duration(milliseconds: 380),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: _NextMeeting(onOpen: widget.onMeetings),
            ),
          ),
          MgmtEntrance(
            delay: const Duration(milliseconds: 440),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 12, 6),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Ongoing Project',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: MgmtPalette.navy,
                      ),
                    ),
                  ),
                  if (_search.text.isEmpty)
                    TextButton(
                      key: const ValueKey('mgmt-see-all'),
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        setState(() => _all = !_all);
                      },
                      child: AnimatedSwitcher(
                        duration: MgmtMotion.of(context, MgmtMotion.quick),
                        child: Text(
                          _all ? 'Show less' : 'See all',
                          key: ValueKey(_all),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: MgmtPalette.navy,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          ValueListenableBuilder<List<Project>>(
            valueListenable: MgmtStore.projects,
            builder: (context, projects, _) {
              final q = _search.text.trim().toLowerCase();
              final list = q.isNotEmpty
                  ? [
                      for (final p in projects)
                        if (p.name.toLowerCase().contains(q)) p,
                    ]
                  : _all
                  ? projects
                  : projects.take(4).toList();
              return AnimatedSize(
                duration: MgmtMotion.size(context, MgmtMotion.medium),
                curve: MgmtMotion.emphasized,
                alignment: Alignment.topCenter,
                child: list.isEmpty
                    ? _NoProjects(query: _search.text.trim())
                    : _ProjectGrid(
                        projects: list,
                        firstId: projects.first.id,
                        onOpen: _open,
                      ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onProfile});

  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 8, 0),
      child: SizedBox(
        height: 48,
        child: Row(
          children: [
            MgmtPressable(
              key: const ValueKey('mgmt-avatar'),
              onTap: onProfile,
              child: const Avatar(person: me, size: 36),
            ),
            const Expanded(
              child: Center(
                child: Text(
                  'Home',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: MgmtPalette.navy,
                  ),
                ),
              ),
            ),
            const _Bell(),
          ],
        ),
      ),
    );
  }
}

/// The bell rings when tapped and drops the notifications panel.
class _Bell extends StatefulWidget {
  const _Bell();

  @override
  State<_Bell> createState() => _BellState();
}

class _BellState extends State<_Bell> with SingleTickerProviderStateMixin {
  late final AnimationController _ring = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  void _tap() {
    HapticFeedback.lightImpact();
    if (!MgmtMotion.reduced(context)) _ring.forward(from: 0);
    showNotifications(context);
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: const ValueKey('mgmt-bell'),
      onPressed: _tap,
      icon: AnimatedBuilder(
        animation: _ring,
        builder: (context, child) => Transform.rotate(
          alignment: Alignment.topCenter,
          angle: math.sin(_ring.value * math.pi * 6) * 0.45 * (1 - _ring.value),
          child: child,
        ),
        child: ValueListenableBuilder<Set<String>>(
          valueListenable: MgmtStore.read,
          builder: (context, _, _) {
            final n = MgmtStore.unread;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Icons.notifications_rounded,
                  color: MgmtPalette.navy,
                  size: 26,
                ),
                Positioned(
                  right: -3,
                  top: -3,
                  child: AnimatedScale(
                    scale: n == 0 ? 0 : 1,
                    duration: MgmtMotion.of(context, MgmtMotion.medium),
                    curve: Curves.easeOutBack,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 17),
                      height: 17,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: MgmtPalette.live,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Text(
                        '$n',
                        key: const ValueKey('mgmt-bell-count'),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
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
}

/// A line that rises out of a mask.
class _RiseText extends StatelessWidget {
  const _RiseText(this.text, {required this.delay, required this.style});

  final String text;
  final int delay;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: MgmtEntrance(
        delay: Duration(milliseconds: delay),
        offset: const Offset(0, 30),
        duration: const Duration(milliseconds: 700),
        child: Text(text, style: style),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: const ValueKey('mgmt-search'),
      controller: controller,
      cursorColor: MgmtPalette.navy,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: MgmtPalette.navy,
      ),
      decoration: InputDecoration(
        hintText: 'Search',
        hintStyle: const TextStyle(color: MgmtPalette.grey),
        filled: true,
        fillColor: MgmtPalette.field,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        suffixIcon: AnimatedSwitcher(
          duration: MgmtMotion.of(context, MgmtMotion.quick),
          transitionBuilder: (child, a) =>
              ScaleTransition(scale: a, child: child),
          child: controller.text.isEmpty
              ? const Icon(
                  Icons.search_rounded,
                  key: ValueKey('search'),
                  color: MgmtPalette.grey,
                )
              : IconButton(
                  key: const ValueKey('mgmt-search-clear'),
                  onPressed: controller.clear,
                  icon: const Icon(
                    Icons.close_rounded,
                    color: MgmtPalette.navy,
                  ),
                ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({required this.onSchedule});

  final VoidCallback onSchedule;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 10, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: MgmtPalette.navy),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: MgmtPalette.navy,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  "Let's schedule your project",
                  style: TextStyle(fontSize: 12, color: MgmtPalette.navy),
                ),
                const SizedBox(height: 14),
                MgmtPressable(
                  key: const ValueKey('mgmt-schedule'),
                  onTap: onSchedule,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: MgmtPalette.navy,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.event_available_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Schedule',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const ScheduleArt(size: 130),
        ],
      ),
    );
  }
}

/// The welcome illustration: a calendar whose picked day pulses, a clock
/// with a sweeping hand and two teammates bobbing beside it.
class ScheduleArt extends StatefulWidget {
  const ScheduleArt({super.key, this.size = 130});

  final double size;

  @override
  State<ScheduleArt> createState() => _ScheduleArtState();
}

class _ScheduleArtState extends State<ScheduleArt>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MgmtMotion.reduced(context)) {
      _c.stop();
      _c.value = 0.25;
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
    final s = widget.size;
    return SizedBox(
      width: s,
      height: s,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          final wave = math.sin(t * 2 * math.pi);
          final pulse = 1 + 0.12 * math.max(0, math.sin(t * 4 * math.pi));
          return Stack(
            clipBehavior: Clip.none,
            children: [
              // Calendar.
              Positioned(
                left: s * 0.14,
                top: s * 0.16,
                width: s * 0.7,
                height: s * 0.66,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: MgmtPalette.navy.withValues(alpha: 0.16),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        height: s * 0.14,
                        decoration: const BoxDecoration(
                          color: MgmtPalette.navy,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(12),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(s * 0.05),
                          child: GridView.count(
                            crossAxisCount: 4,
                            mainAxisSpacing: s * 0.03,
                            crossAxisSpacing: s * 0.03,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.zero,
                            children: [
                              for (var i = 0; i < 12; i++)
                                i == 6
                                    ? Transform.scale(
                                        scale: pulse,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: MgmtPalette.navy,
                                            borderRadius: BorderRadius.circular(
                                              3,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.check_rounded,
                                            size: s * 0.07,
                                            color: Colors.white,
                                          ),
                                        ),
                                      )
                                    : DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: MgmtPalette.tile,
                                          borderRadius: BorderRadius.circular(
                                            3,
                                          ),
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
              // Rings on the calendar top.
              for (final x in [0.3, 0.62])
                Positioned(
                  left: s * x,
                  top: s * 0.1,
                  child: Container(
                    width: s * 0.05,
                    height: s * 0.12,
                    decoration: BoxDecoration(
                      color: MgmtPalette.deep,
                      borderRadius: BorderRadius.circular(s),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
              // Clock.
              Positioned(
                left: s * 0.0,
                bottom: s * 0.02 + 3 * wave,
                child: _Clock(size: s * 0.32, turn: t),
              ),
              // Teammates.
              Positioned(
                right: s * 0.0,
                top: s * 0.02 - 4 * wave,
                child: Avatar(
                  person: personById('ethan'),
                  size: s * 0.25,
                  ring: Colors.white,
                ),
              ),
              Positioned(
                right: s * 0.02,
                bottom: s * 0.08 + 4 * wave,
                child: Avatar(
                  person: personById('marcus'),
                  size: s * 0.22,
                  ring: Colors.white,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Clock extends StatelessWidget {
  const _Clock({required this.size, required this.turn});

  final double size;
  final double turn;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: MgmtPalette.amber,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: MgmtPalette.amber.withValues(alpha: 0.4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: turn * 2 * math.pi,
            child: Align(
              alignment: Alignment.topCenter,
              child: Container(
                margin: EdgeInsets.only(top: size * 0.16),
                width: 2,
                height: size * 0.34,
                color: Colors.white,
              ),
            ),
          ),
          Container(
            width: size * 0.22,
            height: 2,
            margin: EdgeInsets.only(left: size * 0.22),
            color: Colors.white,
          ),
        ],
      ),
    );
  }
}

/// "Next · Design review · 11:00 AM · in 25 min" with a live countdown.
class _NextMeeting extends StatefulWidget {
  const _NextMeeting({required this.onOpen});

  final VoidCallback onOpen;

  @override
  State<_NextMeeting> createState() => _NextMeetingState();
}

class _NextMeetingState extends State<_NextMeeting> {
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

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<Meeting>>(
      valueListenable: MgmtStore.meetings,
      builder: (context, _, _) {
        final m = MgmtStore.next();
        final now = MgmtClock.now();
        final live = m != null && m.isLive(now);
        return MgmtPressable(
          key: const ValueKey('mgmt-next'),
          onTap: widget.onOpen,
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
            decoration: BoxDecoration(
              color: MgmtPalette.tile,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _LiveDot(live: live),
                const SizedBox(width: 10),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: live ? 'Now  ' : 'Next  ',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: live ? MgmtPalette.live : MgmtPalette.navy,
                          ),
                        ),
                        TextSpan(
                          text: m == null
                              ? 'No meetings coming up'
                              : '${m.title} · ${timeLabel(m.start)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: MgmtPalette.navy,
                          ),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12.5),
                  ),
                ),
                if (m != null)
                  Text(
                    countdown(m, now),
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: MgmtPalette.grey,
                    ),
                  ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: MgmtPalette.navy,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A dot that breathes while a meeting is live.
class _LiveDot extends StatefulWidget {
  const _LiveDot({required this.live});

  final bool live;

  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_LiveDot old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.live && !MgmtMotion.reduced(context)) {
      if (!_c.isAnimating) _c.repeat();
    } else {
      _c.stop();
      _c.value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.live ? MgmtPalette.live : MgmtPalette.navy;
    return SizedBox(
      width: 18,
      height: 18,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Stack(
          alignment: Alignment.center,
          children: [
            if (widget.live)
              Container(
                width: 8 + 10 * _c.value,
                height: 8 + 10 * _c.value,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.35 * (1 - _c.value)),
                ),
              ),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

/// `in 25 min`, `in 2 h`, `Live`, `Tomorrow`.
String countdown(Meeting m, DateTime now) {
  if (m.isLive(now)) return 'Live';
  final d = m.start.difference(now);
  if (!sameDay(m.start, now)) {
    final days = dateOnly(m.start).difference(dateOnly(now)).inDays;
    return days == 1 ? 'Tomorrow' : weekdayLabel(m.start);
  }
  if (d.inMinutes < 60) return 'in ${math.max(1, d.inMinutes)} min';
  return 'in ${d.inHours} h';
}

class _ProjectGrid extends StatelessWidget {
  const _ProjectGrid({
    required this.projects,
    required this.firstId,
    required this.onOpen,
  });

  final List<Project> projects;
  final String firstId;
  final void Function(Project p, Rect origin) onOpen;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        const gap = 10.0;
        final w = (box.maxWidth - 20 - gap) / 2;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final (i, p) in projects.indexed)
                MgmtEntrance(
                  key: ValueKey('grid-${p.id}'),
                  delay: Duration(milliseconds: 480 + 70 * math.min(i, 3)),
                  offset: const Offset(0, 30),
                  child: SizedBox(
                    width: w,
                    height: w * 1.02,
                    child: Builder(
                      builder: (cardContext) => MgmtPressable(
                        key: ValueKey('mgmt-project-${p.id}'),
                        onTap: () => onOpen(p, globalRect(cardContext)),
                        child: ProjectCard(
                          project: p,
                          highlighted: p.id == firstId,
                          onMore: () => showProjectActions(
                            context,
                            p,
                            onOpen: () => onOpen(p, globalRect(cardContext)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// The original project tile: date and menu, icon and name, then progress.
class ProjectCard extends StatelessWidget {
  const ProjectCard({
    super.key,
    required this.project,
    required this.highlighted,
    this.onMore,
  });

  final Project project;
  final bool highlighted;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final fg = highlighted ? Colors.white : MgmtPalette.navy;
    final p = project;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: highlighted ? MgmtPalette.navy : MgmtPalette.tile,
        boxShadow: highlighted
            ? [
                BoxShadow(
                  color: MgmtPalette.navy.withValues(alpha: 0.3),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      padding: const EdgeInsets.fromLTRB(12, 4, 0, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  dayLabel(p.due),
                  style: TextStyle(fontSize: 10, color: fg),
                ),
              ),
              IconButton(
                key: ValueKey('mgmt-more-${p.id}'),
                onPressed: onMore,
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.more_vert_rounded, color: fg),
              ),
            ],
          ),
          const Spacer(),
          Row(
            children: [
              Icon(p.icon, size: 30, color: fg),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: fg,
                      ),
                    ),
                    Text(
                      'Project',
                      style: TextStyle(
                        fontSize: 9,
                        color: fg.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Progress',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: fg),
                  ),
                ),
                CountUp(
                  value: p.progress * 100,
                  format: (v) => '${v.round()}%',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: MgmtProgressBar(
              value: p.progress,
              color: highlighted ? Colors.white : MgmtPalette.ink,
              track: highlighted
                  ? Colors.white.withValues(alpha: 0.25)
                  : MgmtPalette.track,
            ),
          ),
        ],
      ),
    );
  }
}

class _NoProjects extends StatelessWidget {
  const _NoProjects({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 12),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: MgmtPalette.tile,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off_rounded,
              color: MgmtPalette.navy,
              size: 28,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'No projects match “$query”',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: MgmtPalette.navy,
            ),
          ),
        ],
      ),
    );
  }
}

/// The notifications panel drops from the bell's corner.
Future<void> showNotifications(BuildContext context) => showGeneralDialog(
  context: context,
  barrierDismissible: true,
  barrierLabel: 'Notifications',
  barrierColor: MgmtPalette.callBg.withValues(alpha: 0.25),
  transitionDuration: MgmtMotion.of(context, const Duration(milliseconds: 380)),
  pageBuilder: (_, _, _) => const _NotesPanel(),
  transitionBuilder: (context, a, _, child) {
    final t = CurvedAnimation(
      parent: a,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: a,
      child: ScaleTransition(
        scale: Tween(begin: 0.6, end: 1.0).animate(t),
        alignment: Alignment.topRight,
        child: child,
      ),
    );
  },
);

class _NotesPanel extends StatelessWidget {
  const _NotesPanel();

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: EdgeInsets.fromLTRB(14, pad.top + 58, 14, 0),
        child: Material(
          key: const ValueKey('mgmt-notes'),
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          elevation: 0,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: MgmtPalette.navy.withValues(alpha: 0.18),
                  blurRadius: 30,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 10),
            child: ValueListenableBuilder<Set<String>>(
              valueListenable: MgmtStore.read,
              builder: (context, read, _) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Notifications',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: MgmtPalette.navy,
                          ),
                        ),
                      ),
                      TextButton(
                        key: const ValueKey('mgmt-read-all'),
                        onPressed: MgmtStore.unread == 0
                            ? null
                            : MgmtStore.markAllRead,
                        child: const Text(
                          'Mark all read',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  for (final (i, n) in notes.indexed)
                    MgmtEntrance(
                      delay: Duration(milliseconds: 120 + 60 * i),
                      offset: const Offset(0, 12),
                      child: _NoteRow(note: n, unread: !read.contains(n.id)),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NoteRow extends StatelessWidget {
  const _NoteRow({required this.note, required this.unread});

  final Note note;
  final bool unread;

  @override
  Widget build(BuildContext context) {
    final p = personById(note.personId);
    return MgmtPressable(
      key: ValueKey('mgmt-note-${note.id}'),
      onTap: () => MgmtStore.markRead(note.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Avatar(person: p, size: 38),
            const SizedBox(width: 12),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${p.name} ',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(text: note.text),
                  ],
                ),
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.3,
                  color: MgmtPalette.navy,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              note.ago,
              style: const TextStyle(fontSize: 11, color: MgmtPalette.grey),
            ),
            SizedBox(
              width: 20,
              child: Center(
                child: AnimatedScale(
                  scale: unread ? 1 : 0,
                  duration: MgmtMotion.of(context, MgmtMotion.quick),
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: MgmtPalette.live,
                      shape: BoxShape.circle,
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

/// Joins [m]: the call grows out of the button that was tapped.
void joinMeeting(BuildContext buttonContext, Meeting m) {
  HapticFeedback.mediumImpact();
  final r = globalRect(buttonContext);
  Navigator.of(buttonContext)
      .push(mgmtCircleRoute(CallPage(meetingId: m.id), r.center));
}
