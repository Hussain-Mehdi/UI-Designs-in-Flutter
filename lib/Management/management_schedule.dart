import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'management_model.dart';
import 'management_style.dart';

/// Schedule a meeting: title, project, day, a free time slot, length,
/// attendees and where. Resolves to the new meeting, or null if dismissed.
Future<Meeting?> showScheduleSheet(BuildContext context, {String? projectId}) =>
    showModalBottomSheet<Meeting>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: MgmtPalette.callBg.withValues(alpha: 0.45),
      builder: (_) => _ScheduleSheet(projectId: projectId),
    );

const List<int> _durations = [15, 30, 45, 60];

class _ScheduleSheet extends StatefulWidget {
  const _ScheduleSheet({this.projectId});

  final String? projectId;

  @override
  State<_ScheduleSheet> createState() => _ScheduleSheetState();
}

class _ScheduleSheetState extends State<_ScheduleSheet> {
  late final TextEditingController _title;
  late String? _project = widget.projectId;
  int _day = 0;
  int? _slot; // minutes after midnight
  int _minutes = 30;
  late Set<String> _people;
  MeetingKind _kind = MeetingKind.video;
  Meeting? _done;

  @override
  void initState() {
    super.initState();
    final p = _project == null ? null : MgmtStore.project(_project!);
    _title = TextEditingController(
      text: p == null ? 'Team sync' : '${p.name} sync',
    );
    _title.addListener(() => setState(() {}));
    _people = {
      ...?p?.team.where((id) => id != me.id).take(3),
      if (p == null) 'ethan',
    };
    if (_slots(0).every((s) => !_free(0, s))) _day = 1;
    _slot = _firstFree();
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  List<int> _slots(int day) => [for (var m = 9 * 60; m <= 17 * 60; m += 30) m];

  DateTime _at(int day, int minutes) {
    final d = dateOnly(MgmtClock.now()).add(Duration(days: day));
    return DateTime(d.year, d.month, d.day, minutes ~/ 60, minutes % 60);
  }

  bool _free(int day, int slot) {
    final start = _at(day, slot);
    final end = start.add(Duration(minutes: _minutes));
    if (start.isBefore(MgmtClock.now())) return false;
    for (final m in MgmtStore.on(start)) {
      if (start.isBefore(m.end) && end.isAfter(m.start)) return false;
    }
    return true;
  }

  int? _firstFree() {
    for (final s in _slots(_day)) {
      if (_free(_day, s)) return s;
    }
    return null;
  }

  void _pickDay(int d) {
    HapticFeedback.selectionClick();
    setState(() {
      _day = d;
      if (_slot == null || !_free(d, _slot!)) _slot = _firstFree();
    });
  }

  void _pickMinutes(int m) {
    HapticFeedback.selectionClick();
    setState(() {
      _minutes = m;
      if (_slot != null && !_free(_day, _slot!)) _slot = _firstFree();
    });
  }

  bool get _ready => _slot != null && _title.text.trim().isNotEmpty;

  void _confirm() {
    if (!_ready) return;
    HapticFeedback.mediumImpact();
    final m = Meeting(
      id: 'new-${MgmtStore.meetings.value.length}-$_day-$_slot',
      title: _title.text.trim(),
      dayOffset: _day,
      hour: _slot! ~/ 60,
      minute: _slot! % 60,
      minutes: _minutes,
      attendees: [me.id, ..._people],
      projectId: _project,
      kind: _kind,
      agenda: const ['Goals for this meeting', 'Next steps'],
    );
    MgmtStore.add(m);
    FocusScope.of(context).unfocus();
    setState(() => _done = m);
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    final maxH = MediaQuery.sizeOf(context).height * 0.9;
    return Padding(
      padding: EdgeInsets.only(bottom: inset),
      child: Container(
        key: const ValueKey('mgmt-schedule-sheet'),
        constraints: BoxConstraints(maxHeight: maxH),
        decoration: const BoxDecoration(
          color: MgmtPalette.page,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: AnimatedSize(
          duration: MgmtMotion.size(context, MgmtMotion.medium),
          curve: MgmtMotion.emphasized,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: MgmtMotion.of(context, MgmtMotion.medium),
            switchInCurve: const Interval(0.35, 1),
            switchOutCurve: const Interval(0.5, 1),
            child: _done != null
                ? _Done(
                    key: const ValueKey('done'),
                    meeting: _done!,
                    bottom: math.max(pad.bottom, 16),
                  )
                : _form(context, math.max(pad.bottom, 16)),
          ),
        ),
      ),
    );
  }

  Widget _form(BuildContext context, double bottom) {
    final days = [
      for (var i = 0; i < 7; i++)
        dateOnly(MgmtClock.now()).add(Duration(days: i)),
    ];
    return Column(
      key: const ValueKey('form'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 10),
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: MgmtPalette.line,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 14, 20, 4),
          child: Text(
            'Schedule a meeting',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: MgmtPalette.navy,
            ),
          ),
        ),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            physics: const BouncingScrollPhysics(),
            children: [
              _Field(controller: _title),
              const _Label('Project'),
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _Chip(
                      key: const ValueKey('mgmt-sch-project-none'),
                      label: 'None',
                      selected: _project == null,
                      onTap: () => setState(() => _project = null),
                    ),
                    for (final p in MgmtStore.projects.value)
                      _Chip(
                        key: ValueKey('mgmt-sch-project-${p.id}'),
                        label: p.name,
                        icon: p.icon,
                        selected: _project == p.id,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _project = p.id);
                        },
                      ),
                  ],
                ),
              ),
              const _Label('Day'),
              SizedBox(
                height: 70,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final (i, d) in days.indexed)
                      _DayChip(
                        key: ValueKey('mgmt-sch-day-$i'),
                        day: d,
                        today: i == 0,
                        selected: _day == i,
                        onTap: () => _pickDay(i),
                      ),
                  ],
                ),
              ),
              const _Label('Time'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in _slots(_day))
                    _TimeChip(
                      key: ValueKey(
                        'mgmt-sch-time-${(s ~/ 60).toString().padLeft(2, '0')}'
                        '${(s % 60).toString().padLeft(2, '0')}',
                      ),
                      label: timeLabel(_at(_day, s)),
                      selected: _slot == s,
                      enabled: _free(_day, s),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _slot = s);
                      },
                    ),
                ],
              ),
              const _Label('Length'),
              _Segmented(selected: _minutes, onPick: _pickMinutes),
              const _Label('Attendees'),
              SizedBox(
                height: 76,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final p in people)
                      if (p.id != me.id)
                        _PersonToggle(
                          key: ValueKey('mgmt-sch-person-${p.id}'),
                          person: p,
                          selected: _people.contains(p.id),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              if (!_people.remove(p.id)) _people.add(p.id);
                            });
                          },
                        ),
                  ],
                ),
              ),
              const _Label('Where'),
              Row(
                children: [
                  Expanded(
                    child: _KindChip(
                      key: const ValueKey('mgmt-sch-kind-video'),
                      icon: Icons.videocam_rounded,
                      label: 'Video call',
                      selected: _kind == MeetingKind.video,
                      onTap: () => setState(() => _kind = MeetingKind.video),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _KindChip(
                      key: const ValueKey('mgmt-sch-kind-room'),
                      icon: Icons.meeting_room_rounded,
                      label: 'In person',
                      selected: _kind == MeetingKind.room,
                      onTap: () => setState(() => _kind = MeetingKind.room),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 10, 20, bottom),
          child: MgmtPressable(
            key: const ValueKey('mgmt-sch-confirm'),
            onTap: _ready ? _confirm : null,
            child: AnimatedContainer(
              duration: MgmtMotion.of(context, MgmtMotion.quick),
              height: 54,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _ready ? MgmtPalette.navy : MgmtPalette.line,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                _slot == null
                    ? 'No free slots this day'
                    : 'Schedule · ${timeLabel(_at(_day, _slot!))}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _ready ? Colors.white : MgmtPalette.grey,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18, bottom: 10),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: MgmtPalette.grey,
      ),
    ),
  );
}

class _Field extends StatelessWidget {
  const _Field({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: const ValueKey('mgmt-sch-title'),
      controller: controller,
      cursorColor: MgmtPalette.navy,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: MgmtPalette.navy,
      ),
      decoration: InputDecoration(
        hintText: 'Meeting title',
        filled: true,
        fillColor: MgmtPalette.field,
        prefixIcon: const Icon(Icons.edit_rounded, color: MgmtPalette.navy),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : MgmtPalette.navy;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: MgmtPressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: MgmtMotion.of(context, MgmtMotion.quick),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? MgmtPalette.navy : MgmtPalette.tile,
            borderRadius: BorderRadius.circular(19),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: fg),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    super.key,
    required this.day,
    required this.today,
    required this.selected,
    required this.onTap,
  });

  final DateTime day;
  final bool today;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : MgmtPalette.navy;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: MgmtPressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: MgmtMotion.of(context, MgmtMotion.quick),
          curve: Curves.easeOut,
          width: 54,
          decoration: BoxDecoration(
            color: selected ? MgmtPalette.navy : MgmtPalette.tile,
            borderRadius: BorderRadius.circular(16),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: MgmtPalette.navy.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                today ? 'Today' : weekdayLabel(day),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: fg.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${day.day}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeChip extends StatelessWidget {
  const _TimeChip({
    super.key,
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MgmtPressable(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: MgmtMotion.of(context, MgmtMotion.quick),
        width: 88,
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? MgmtPalette.navy
              : enabled
              ? MgmtPalette.page
              : MgmtPalette.field,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? MgmtPalette.navy
                : enabled
                ? MgmtPalette.tileDeep
                : MgmtPalette.field,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected
                ? Colors.white
                : enabled
                ? MgmtPalette.navy
                : MgmtPalette.grey.withValues(alpha: 0.6),
            decoration: enabled ? null : TextDecoration.lineThrough,
            decorationColor: MgmtPalette.grey,
          ),
        ),
      ),
    );
  }
}

/// 15 / 30 / 45 / 60 with a highlight that slides between them.
class _Segmented extends StatelessWidget {
  const _Segmented({required this.selected, required this.onPick});

  final int selected;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final i = _durations.indexOf(selected);
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: MgmtPalette.tile,
        borderRadius: BorderRadius.circular(14),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth / _durations.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: MgmtMotion.of(context, MgmtMotion.medium),
                curve: MgmtMotion.emphasized,
                left: w * i,
                top: 0,
                bottom: 0,
                width: w,
                child: Container(
                  decoration: BoxDecoration(
                    color: MgmtPalette.navy,
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
              ),
              Row(
                children: [
                  for (final d in _durations)
                    Expanded(
                      child: GestureDetector(
                        key: ValueKey('mgmt-sch-dur-$d'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onPick(d),
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: MgmtMotion.of(context, MgmtMotion.quick),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: d == selected
                                  ? Colors.white
                                  : MgmtPalette.navy,
                            ),
                            child: Text('$d min'),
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

class _PersonToggle extends StatelessWidget {
  const _PersonToggle({
    super.key,
    required this.person,
    required this.selected,
    required this.onTap,
  });

  final Person person;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final d = MgmtMotion.of(context, MgmtMotion.quick);
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: MgmtPressable(
        onTap: onTap,
        child: SizedBox(
          width: 58,
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedContainer(
                    duration: d,
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? MgmtPalette.navy : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: AnimatedOpacity(
                      duration: d,
                      opacity: selected ? 1 : 0.55,
                      child: Avatar(person: person, size: 42),
                    ),
                  ),
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: AnimatedScale(
                      scale: selected ? 1 : 0,
                      duration: MgmtMotion.of(context, MgmtMotion.medium),
                      curve: Curves.easeOutBack,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: MgmtPalette.navy,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 11,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                person.first,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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

class _KindChip extends StatelessWidget {
  const _KindChip({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : MgmtPalette.navy;
    return MgmtPressable(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: MgmtMotion.of(context, MgmtMotion.quick),
        height: 46,
        decoration: BoxDecoration(
          color: selected ? MgmtPalette.navy : MgmtPalette.tile,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: fg),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The scheduled state: a calendar page drops in and a check draws on it.
class _Done extends StatelessWidget {
  const _Done({super.key, required this.meeting, required this.bottom});

  final Meeting meeting;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    final m = meeting;
    return Padding(
      key: const ValueKey('mgmt-sch-done'),
      padding: EdgeInsets.fromLTRB(24, 28, 24, bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: MgmtMotion.of(context, const Duration(milliseconds: 900)),
            builder: (context, t, _) {
              final drop = Curves.easeOutBack.transform(
                (t / 0.6).clamp(0.0, 1.0),
              );
              final check = Curves.easeOut.transform(
                ((t - 0.5) / 0.5).clamp(0.0, 1.0),
              );
              return Transform.translate(
                offset: Offset(0, -40 * (1 - drop)),
                child: Opacity(
                  opacity: drop.clamp(0.0, 1.0),
                  child: SizedBox(
                    width: 96,
                    height: 96,
                    child: Column(
                      children: [
                        Container(
                          height: 26,
                          decoration: const BoxDecoration(
                            color: MgmtPalette.navy,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(16),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            weekdayLabel(m.start).toUpperCase(),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            decoration: const BoxDecoration(
                              color: MgmtPalette.tile,
                              borderRadius: BorderRadius.vertical(
                                bottom: Radius.circular(16),
                              ),
                            ),
                            child: CustomPaint(
                              painter: _CheckPainter(check),
                              child: Center(
                                child: Opacity(
                                  opacity: 1 - check,
                                  child: Text(
                                    '${m.start.day}',
                                    style: const TextStyle(
                                      fontSize: 30,
                                      fontWeight: FontWeight.w800,
                                      color: MgmtPalette.navy,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          const Text(
            'Meeting scheduled',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: MgmtPalette.navy,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${m.title}\n${weekdayLabel(m.start)}, ${dayLabel(m.start)} · '
            '${timeLabel(m.start)}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: MgmtPalette.grey,
            ),
          ),
          const SizedBox(height: 14),
          AvatarStack(ids: m.attendees, size: 32, max: 5),
          const SizedBox(height: 22),
          MgmtPressable(
            key: const ValueKey('mgmt-sch-close'),
            onTap: () => Navigator.of(context).pop(m),
            child: Container(
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: MgmtPalette.navy,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'Done',
                style: TextStyle(
                  fontSize: 15,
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

class _CheckPainter extends CustomPainter {
  const _CheckPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0) return;
    final path = Path()
      ..moveTo(size.width * 0.28, size.height * 0.52)
      ..lineTo(size.width * 0.45, size.height * 0.68)
      ..lineTo(size.width * 0.74, size.height * 0.34);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * t),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = MgmtPalette.success,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.t != t;
}
