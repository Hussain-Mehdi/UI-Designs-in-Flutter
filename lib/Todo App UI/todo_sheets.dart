import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'todo_model.dart';
import 'todo_style.dart';
import 'todo_widgets.dart';

/// A white sheet with the original elliptical shoulders and a handle.
Future<T?> showTdSheet<T>(
  BuildContext context, {
  required Key key,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    barrierColor: const Color(0xFF2A2440).withValues(alpha: 0.32),
    sheetAnimationStyle: AnimationStyle(
      duration: const Duration(milliseconds: 540),
      reverseDuration: const Duration(milliseconds: 320),
      curve: TdMotion.emphasized,
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.elliptical(30, 40)),
    ),
    builder: (context) => KeyedSubtree(
      key: key,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            height: 4,
            width: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: const Color(0xFFD5D5D5),
            ),
          ),
          Flexible(child: builder(context)),
        ],
      ),
    ),
  );
}

Widget _rise(int i, Widget child) => TdEntrance(
  delay: Duration(milliseconds: 70 + i * 55),
  offset: const Offset(0, 18),
  child: child,
);

class _SheetTitle extends StatelessWidget {
  const _SheetTitle(this.title, {this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 6),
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
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: TdPalette.heading,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  RollText(
                    subtitle!,
                    style: const TextStyle(fontSize: 13, color: TdPalette.body),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The app's dark pill button; its label rolls when it changes.
class TdButton extends StatelessWidget {
  const TdButton({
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
    final fg = dark ? Colors.white : TdPalette.ink;
    return TdPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: TdMotion.of(context, const Duration(milliseconds: 280)),
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: dark
              ? (enabled ? TdPalette.ink : const Color(0xFFC4C4C4))
              : TdPalette.chip,
          borderRadius: BorderRadius.circular(16),
          boxShadow: dark && enabled
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: AnimatedSwitcher(
          duration: TdMotion.of(context, const Duration(milliseconds: 280)),
          transitionBuilder: (c, a) => FadeTransition(
            opacity: a,
            child: ScaleTransition(
              scale: Tween(begin: 0.85, end: 1.0).animate(a),
              child: c,
            ),
          ),
          child: Row(
            key: ValueKey('$label$enabled'),
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 19, color: fg),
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

// ───────────────────────────── Task actions ─────────────────────────────

enum TaskAction { open, toggle, nextDay, delete }

Future<TaskAction?> showTaskActions(
  BuildContext context,
  TodoItem item, {
  bool canOpen = false,
}) {
  return showTdSheet<TaskAction>(
    context,
    key: const ValueKey('td-actions'),
    builder: (context) {
      Widget row(
        int i,
        String key,
        IconData icon,
        String label,
        TaskAction? action, {
        Color color = TdPalette.ink,
      }) => _rise(
        i,
        _ActionRow(
          key: ValueKey(key),
          icon: icon,
          label: label,
          color: color,
          enabled: action != null,
          onTap: action == null ? null : () => Navigator.pop(context, action),
        ),
      );

      return SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 10),
              child: Row(
                children: [
                  Container(
                    width: 7,
                    height: 34,
                    decoration: BoxDecoration(
                      color: item.color,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: TdPalette.heading,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${dayName(item.day)} · ${timeLabel(item.start)} · '
                          '${item.doneCount}/${item.steps.length} tasks',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: TdPalette.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (canOpen)
              row(
                0,
                'td-action-open',
                Icons.view_agenda_outlined,
                'Open in planner',
                TaskAction.open,
              ),
            row(
              1,
              'td-action-toggle',
              item.complete
                  ? Icons.replay_rounded
                  : Icons.check_circle_outline_rounded,
              item.complete ? 'Reopen task' : 'Mark as done',
              TaskAction.toggle,
            ),
            row(
              2,
              'td-action-next',
              Icons.east_rounded,
              item.day < 6
                  ? 'Move to ${weekdaysLong[item.day + 1]}'
                  : 'Already the last day of the week',
              item.day < 6 ? TaskAction.nextDay : null,
            ),
            row(
              3,
              'td-action-delete',
              Icons.delete_outline_rounded,
              'Delete task',
              TaskAction.delete,
              color: TdPalette.urgent,
            ),
            const SizedBox(height: 14),
          ],
        ),
      );
    },
  );
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.enabled,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return TdPressable(
      onTap: onTap,
      scale: 0.98,
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: TdPalette.field,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: color.withValues(alpha: 0.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── Settings ─────────────────────────────

Future<void> showSettingsSheet(BuildContext context) {
  return showTdSheet<void>(
    context,
    key: const ValueKey('td-settings'),
    builder: (context) => SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _SheetTitle(
            'Settings',
            subtitle: 'Tune how your day plays out',
          ),
          const SizedBox(height: 8),
          _rise(
            0,
            _SettingRow(
              key: const ValueKey('td-set-reminders'),
              icon: Icons.notifications_none_rounded,
              title: 'Daily reminder',
              subtitle: 'A nudge at 9:00 AM with your plan',
              value: TodoStore.reminders,
            ),
          ),
          _rise(
            1,
            _SettingRow(
              key: const ValueKey('td-set-hide'),
              icon: Icons.visibility_off_outlined,
              title: 'Hide finished tasks',
              subtitle: 'Keep the planner focused on what is left',
              value: TodoStore.hideDone,
            ),
          ),
          _rise(
            2,
            _SettingRow(
              key: const ValueKey('td-set-sounds'),
              icon: Icons.music_note_outlined,
              title: 'Completion sound',
              subtitle: 'A soft chime when a task is done',
              value: TodoStore.sounds,
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    ),
  );
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final ValueNotifier<bool> value;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: value,
      builder: (context, on, _) => TdPressable(
        onTap: () => value.value = !on,
        scale: 0.98,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          child: Row(
            children: [
              AnimatedContainer(
                duration: TdMotion.of(
                  context,
                  const Duration(milliseconds: 300),
                ),
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  gradient: on ? TdPalette.gradient : null,
                  color: on ? null : TdPalette.field,
                ),
                child: Icon(icon, color: TdPalette.ink, size: 21),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: TdPalette.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: TdPalette.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              TdSwitch(on: on),
            ],
          ),
        ),
      ),
    );
  }
}

class TdSwitch extends StatelessWidget {
  const TdSwitch({super.key, required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) {
    final d = TdMotion.of(context, const Duration(milliseconds: 300));
    return AnimatedContainer(
      duration: d,
      curve: TdMotion.emphasized,
      width: 48,
      height: 28,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: on ? TdPalette.ink : const Color(0xFFDCDCDC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: AnimatedAlign(
        duration: d,
        curve: TdMotion.emphasized,
        alignment: on ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── New task ─────────────────────────────

const List<(int, String)> _slots = [
  (9 * 60, 'Morning'),
  (12 * 60, 'Noon'),
  (15 * 60, 'Afternoon'),
  (18 * 60, 'Evening'),
];

/// Returns the added task once the sheet closes, or null if cancelled.
Future<TodoItem?> showNewTaskSheet(BuildContext context, {required int day}) {
  return showTdSheet<TodoItem>(
    context,
    key: const ValueKey('td-new-sheet'),
    builder: (context) => _NewTask(day: day),
  );
}

class _NewTask extends StatefulWidget {
  const _NewTask({required this.day});

  final int day;

  @override
  State<_NewTask> createState() => _NewTaskState();
}

class _NewTaskState extends State<_NewTask> {
  final _title = TextEditingController();
  final _step = TextEditingController();
  late int _day = widget.day;
  TodoColor _color = ocean;
  int _start = 9 * 60;
  final List<String> _steps = [];
  final Set<String> _who = {};
  TodoItem? _added;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    _step.dispose();
    super.dispose();
  }

  void _addStep() {
    final s = _step.text.trim();
    if (s.isEmpty) return;
    setState(() => _steps.add(s));
    _step.clear();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final item = TodoStore.add(
      title: _title.text,
      color: _color.color,
      day: _day,
      start: _start,
      steps: _steps,
      members: _who.toList(),
    );
    setState(() => _added = item);
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return AnimatedSize(
      duration: TdMotion.size(context, const Duration(milliseconds: 460)),
      curve: TdMotion.emphasized,
      child: Padding(
        padding: EdgeInsets.only(bottom: inset),
        child: AnimatedSwitcher(
          duration: TdMotion.of(context, const Duration(milliseconds: 420)),
          transitionBuilder: (c, a) => FadeTransition(
            opacity: a,
            child: ScaleTransition(
              scale: Tween(begin: 0.94, end: 1.0).animate(a),
              child: c,
            ),
          ),
          child: _added == null ? _form(context) : _done(context, _added!),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(22, 16, 22, 8),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: TdPalette.muted,
      ),
    ),
  );

  Widget _form(BuildContext context) {
    final ready = _title.text.trim().isNotEmpty;
    return SingleChildScrollView(
      key: const ValueKey('form'),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const _SheetTitle(
              'Create Daily Task',
              subtitle: 'Plan it, split it, check it off',
            ),
            _rise(
              0,
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                child: TextField(
                  key: const ValueKey('td-new-title'),
                  controller: _title,
                  textCapitalization: TextCapitalization.sentences,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: TdPalette.ink,
                  ),
                  decoration: _fieldDecoration('Task name'),
                ),
              ),
            ),
            _rise(1, _label('Colour')),
            _rise(
              1,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    for (final c in todoColors)
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: TdPressable(
                          key: ValueKey('td-new-color-${c.name.toLowerCase()}'),
                          onTap: () => setState(() => _color = c),
                          scale: 0.85,
                          child: AnimatedContainer(
                            duration: TdMotion.of(
                              context,
                              const Duration(milliseconds: 280),
                            ),
                            width: 34,
                            height: 34,
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: c == _color
                                    ? c.color
                                    : Colors.white.withValues(alpha: 0),
                                width: 2,
                              ),
                            ),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: c.color,
                              ),
                              child: AnimatedOpacity(
                                opacity: c == _color ? 1 : 0,
                                duration: TdMotion.of(
                                  context,
                                  const Duration(milliseconds: 200),
                                ),
                                child: const Icon(
                                  Icons.check_rounded,
                                  size: 16,
                                  color: Colors.white,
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
            _rise(2, _label('Day')),
            _rise(
              2,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Row(
                  children: [
                    for (var d = 0; d < 7; d++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: _MiniDay(
                            key: ValueKey('td-new-day-$d'),
                            day: d,
                            selected: d == _day,
                            onTap: () => setState(() => _day = d),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            _rise(3, _label('Time')),
            _rise(
              3,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: _Segmented(
                  value: _start,
                  onChanged: (v) => setState(() => _start = v),
                ),
              ),
            ),
            _rise(4, _label('Checklist')),
            _rise(
              4,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  children: [
                    for (var i = 0; i < _steps.length; i++)
                      TdEntrance(
                        key: ValueKey('step-${_steps[i]}-$i'),
                        offset: const Offset(0, 8),
                        duration: const Duration(milliseconds: 380),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: [
                              CheckDot(
                                done: false,
                                color: _color.color,
                                size: 18,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _steps[i],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: TdPalette.ink,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => setState(() => _steps.removeAt(i)),
                                child: const Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: TdPalette.meta,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    TextField(
                      key: const ValueKey('td-new-step'),
                      controller: _step,
                      onSubmitted: (_) => _addStep(),
                      style: const TextStyle(fontSize: 14),
                      decoration: _fieldDecoration('Add a step').copyWith(
                        suffixIcon: IconButton(
                          key: const ValueKey('td-new-step-add'),
                          onPressed: _addStep,
                          icon: const Icon(
                            Icons.add_circle_rounded,
                            color: TdPalette.ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _rise(5, _label('With')),
            _rise(
              5,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    for (final m in team)
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: TdPressable(
                          key: ValueKey('td-new-who-${m.id}'),
                          onTap: () => setState(
                            () => _who.contains(m.id)
                                ? _who.remove(m.id)
                                : _who.add(m.id),
                          ),
                          scale: 0.88,
                          child: _Pickable(
                            on: _who.contains(m.id),
                            color: _color.color,
                            child: TdAvatar(m, size: 42, ring: 0),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: TdButton(
                key: const ValueKey('td-new-add'),
                label: ready
                    ? 'Add to ${weekdaysLong[_day]}'
                    : 'Name your task',
                icon: ready ? Icons.add_rounded : null,
                onTap: ready ? _submit : null,
              ),
            ),
            const SizedBox(height: 14),
          ],
        ),
      ),
    );
  }

  Widget _done(BuildContext context, TodoItem item) {
    return SafeArea(
      key: const ValueKey('td-new-done'),
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 30, 22, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: TdMotion.of(context, const Duration(milliseconds: 900)),
              curve: TdMotion.emphasized,
              builder: (context, t, _) => Transform.scale(
                scale: 0.6 + 0.4 * t,
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: TdPalette.gradient,
                  ),
                  child: Center(
                    child: CheckDot(done: t > 0.3, color: item.color, size: 44),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              item.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: TdPalette.heading,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Added to ${dayName(item.day)} at ${timeLabel(item.start)}',
              style: const TextStyle(fontSize: 14, color: TdPalette.body),
            ),
            const SizedBox(height: 26),
            TdButton(
              key: const ValueKey('td-new-close'),
              label: 'View in planner',
              icon: Icons.arrow_forward_rounded,
              onTap: () => Navigator.pop(context, item),
            ),
          ],
        ),
      ),
    );
  }
}

InputDecoration _fieldDecoration(String hint) => InputDecoration(
  hintText: hint,
  hintStyle: const TextStyle(
    color: TdPalette.meta,
    fontWeight: FontWeight.w500,
  ),
  filled: true,
  fillColor: TdPalette.field,
  isDense: true,
  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide.none,
  ),
);

class _Pickable extends StatelessWidget {
  const _Pickable({required this.on, required this.color, required this.child});

  final bool on;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final d = TdMotion.of(context, const Duration(milliseconds: 260));
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedContainer(
          duration: d,
          padding: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: on ? color : Colors.white.withValues(alpha: 0),
              width: 2,
            ),
          ),
          child: AnimatedOpacity(
            duration: d,
            opacity: on ? 1 : 0.55,
            child: child,
          ),
        ),
        Positioned(
          right: -2,
          bottom: -2,
          child: AnimatedScale(
            duration: d,
            curve: Curves.easeOutBack,
            scale: on ? 1 : 0,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(Icons.check, size: 10, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniDay extends StatelessWidget {
  const _MiniDay({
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
    final d = TdMotion.of(context, const Duration(milliseconds: 280));
    return TdPressable(
      onTap: onTap,
      scale: 0.9,
      child: AnimatedContainer(
        duration: d,
        curve: TdMotion.emphasized,
        height: 54,
        decoration: BoxDecoration(
          color: selected ? TdPalette.ink : TdPalette.field,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FittedBox(
              child: Text(
                weekdaysShort[day],
                style: TextStyle(
                  fontSize: 11,
                  color: selected ? Colors.white70 : TdPalette.muted,
                ),
              ),
            ),
            const SizedBox(height: 3),
            FittedBox(
              child: Text(
                '${dayDate(day).day}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: selected ? Colors.white : TdPalette.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Four time slots with a sliding white thumb.
class _Segmented extends StatelessWidget {
  const _Segmented({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final index = _slots.indexWhere((s) => s.$1 == value);
    return Container(
      height: 50,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: TdPalette.field,
        borderRadius: BorderRadius.circular(14),
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth / _slots.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: TdMotion.of(
                  context,
                  const Duration(milliseconds: 360),
                ),
                curve: TdMotion.emphasized,
                left: w * index,
                top: 0,
                bottom: 0,
                width: w,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  for (final s in _slots)
                    Expanded(
                      child: GestureDetector(
                        key: ValueKey('td-new-time-${s.$1}'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onChanged(s.$1),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FittedBox(
                              child: Text(
                                s.$2,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: s.$1 == value
                                      ? TdPalette.ink
                                      : TdPalette.muted,
                                ),
                              ),
                            ),
                            FittedBox(
                              child: Text(
                                timeLabel(s.$1),
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: TdPalette.meta,
                                ),
                              ),
                            ),
                          ],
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

// ───────────────────────────── Profile ─────────────────────────────

Future<void> showProfileSheet(BuildContext context) {
  return showTdSheet<void>(
    context,
    key: const ValueKey('td-profile'),
    builder: (context) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _rise(
              0,
              Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: TdPalette.gradient,
                ),
                child: const TdAvatar(me, size: 86, ring: 3),
              ),
            ),
            const SizedBox(height: 12),
            _rise(
              1,
              Text(
                me.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: TdPalette.heading,
                ),
              ),
            ),
            _rise(
              1,
              Text(
                me.role,
                style: const TextStyle(fontSize: 14, color: TdPalette.body),
              ),
            ),
            const SizedBox(height: 20),
            _rise(
              2,
              Row(
                children: [
                  _StatTile(
                    label: 'Tasks done',
                    value: TodoStore.tasksDone().toDouble(),
                  ),
                  const SizedBox(width: 10),
                  _StatTile(
                    label: 'Steps checked',
                    value: TodoStore.stepsDone().toDouble(),
                  ),
                  const SizedBox(width: 10),
                  const _StatTile(label: 'Day streak', value: 12),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _rise(3, const _WeekBars()),
          ],
        ),
      ),
    ),
  );
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: TdPalette.field,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            CountUp(
              value: value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: TdPalette.ink,
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              child: Text(
                label,
                style: const TextStyle(fontSize: 12, color: TdPalette.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Seven bars, one per day, growing to that day's share of checked steps.
class _WeekBars extends StatelessWidget {
  const _WeekBars();

  @override
  Widget build(BuildContext context) {
    final today = todayIndex();
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: TdPalette.gradient,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'This week',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: TdPalette.heading,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 110,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var d = 0; d < 7; d++)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: TodoStore.dayProgress(d)),
                          duration: TdMotion.of(
                            context,
                            Duration(milliseconds: 700 + d * 90),
                          ),
                          curve: TdMotion.emphasized,
                          builder: (context, t, _) => Container(
                            width: 18,
                            height: 8 + 72 * t,
                            decoration: BoxDecoration(
                              color: d == today
                                  ? TdPalette.ink
                                  : Colors.white.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          weekdaysShort[d].substring(0, 1),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: d == today
                                ? FontWeight.bold
                                : FontWeight.w500,
                            color: TdPalette.ink,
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

// ───────────────────────────── Stats ─────────────────────────────

Future<void> showStatsSheet(BuildContext context) {
  final week = TodoStore.weekProgress();
  final byColor = <TodoColor, (int, int)>{};
  for (final c in todoColors) {
    var done = 0;
    var total = 0;
    for (final i in TodoStore.items.value.where((i) => i.color == c.color)) {
      done += i.doneCount;
      total += i.steps.length;
    }
    if (total > 0) byColor[c] = (done, total);
  }
  final names = {
    amber: 'Design',
    ocean: 'Product',
    indigo: 'Wellness',
    rose: 'Meetings',
    teal: 'Personal',
  };
  return showTdSheet<void>(
    context,
    key: const ValueKey('td-stats'),
    builder: (context) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _SheetTitle(
              'All Stats',
              subtitle:
                  '${TodoStore.stepsDone()} of ${TodoStore.stepsTotal()} steps '
                  'checked this week',
            ),
            const SizedBox(height: 10),
            _rise(
              0,
              SizedBox(
                width: 170,
                height: 170,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: week),
                  duration: TdMotion.of(
                    context,
                    const Duration(milliseconds: 1200),
                  ),
                  curve: TdMotion.emphasized,
                  builder: (context, t, _) => CustomPaint(
                    painter: _RingPainter(t),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${(t * 100).round()}%',
                            style: const TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                              color: TdPalette.ink,
                            ),
                          ),
                          const Text(
                            'week done',
                            style: TextStyle(
                              fontSize: 12,
                              color: TdPalette.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            for (final (i, e) in byColor.entries.indexed)
              _rise(
                i + 1,
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 6, 22, 6),
                  child: Row(
                    children: [
                      Container(
                        width: 7,
                        height: 26,
                        decoration: BoxDecoration(
                          color: e.key.color,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 84,
                        child: Text(
                          names[e.key]!,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: TdPalette.ink,
                          ),
                        ),
                      ),
                      Expanded(
                        child: TdProgressLine(
                          value: e.value.$1 / e.value.$2,
                          color: e.key.color,
                          height: 8,
                          delay: Duration(milliseconds: 200 + i * 80),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 44,
                        child: Text(
                          '${e.value.$1}/${e.value.$2}',
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: TdPalette.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: _rise(6, const _WeekBars()),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final inner = rect.deflate(10);
    canvas.drawArc(
      inner,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..color = TdPalette.field,
    );
    if (t <= 0) return;
    canvas.drawArc(
      inner,
      -math.pi / 2,
      math.pi * 2 * t,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round
        ..shader = const SweepGradient(
          colors: [Color(0xFF9DAEE0), Color(0xFFD39BC0), Color(0xFF9DAEE0)],
          transform: GradientRotation(-math.pi / 2),
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.t != t;
}

// ───────────────────────────── Member ─────────────────────────────

Future<void> showMemberSheet(BuildContext context, Member m) {
  return showTdSheet<void>(
    context,
    key: const ValueKey('td-member'),
    builder: (context) => _MemberView(member: m),
  );
}

class _MemberView extends StatelessWidget {
  const _MemberView({required this.member});

  final Member member;

  @override
  Widget build(BuildContext context) {
    final tasks = TodoStore.forMember(member.id);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _rise(
              0,
              Row(
                children: [
                  TdAvatar(member, size: 64, ring: 0),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          member.name,
                          key: const ValueKey('td-member-name'),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: TdPalette.heading,
                          ),
                        ),
                        Text(
                          '${member.role} · ${tasks.length} tasks this week',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            color: TdPalette.body,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            for (final (i, t) in tasks.take(4).indexed)
              _rise(
                i + 1,
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.fromLTRB(0, 12, 14, 12),
                  decoration: BoxDecoration(
                    color: TdPalette.field,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 5,
                        height: 30,
                        decoration: BoxDecoration(
                          color: t.complete ? TdPalette.success : t.color,
                          borderRadius: const BorderRadius.horizontal(
                            right: Radius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: TdPalette.ink,
                              ),
                            ),
                            Text(
                              '${dayName(t.day)} · ${timeLabel(t.start)}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: TdPalette.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        t.complete
                            ? 'Done'
                            : '${t.doneCount}/${t.steps.length}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: t.complete
                              ? TdPalette.success
                              : TdPalette.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 10),
            ValueListenableBuilder<Set<String>>(
              valueListenable: TodoStore.nudged,
              builder: (context, nudged, _) {
                final sent = nudged.contains(member.id);
                return TdButton(
                  key: const ValueKey('td-nudge'),
                  label: sent ? 'Nudge sent' : 'Nudge ${member.first}',
                  icon: sent ? Icons.check_rounded : Icons.waving_hand_outlined,
                  dark: !sent,
                  onTap: sent ? () {} : () => TodoStore.nudge(member.id),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────────── All tasks ─────────────────────────────

/// Every task this week, grouped by day. Returns the id tapped, if any.
Future<String?> showAllTasksSheet(BuildContext context) {
  return showTdSheet<String>(
    context,
    key: const ValueKey('td-all'),
    builder: (context) {
      final today = todayIndex();
      var n = 0;
      return ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.78,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _SheetTitle(
              'All Projects',
              subtitle:
                  '${TodoStore.items.value.length} tasks · '
                  '${TodoStore.tasksDone()} done',
            ),
            Flexible(
              child: ListView(
                key: const ValueKey('td-all-scroll'),
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
                children: [
                  for (var d = 0; d < 7; d++)
                    if (TodoStore.forDay(d).isNotEmpty) ...[
                      _rise(
                        n++,
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
                          child: Text(
                            d == today
                                ? '${weekdaysLong[d]} · Today'
                                : weekdaysLong[d],
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: d == today
                                  ? TdPalette.ink
                                  : TdPalette.muted,
                            ),
                          ),
                        ),
                      ),
                      for (final t in TodoStore.forDay(d))
                        _rise(
                          n++,
                          TdPressable(
                            key: ValueKey('td-all-${t.id}'),
                            onTap: () => Navigator.pop(context, t.id),
                            scale: 0.98,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.fromLTRB(
                                14,
                                12,
                                14,
                                12,
                              ),
                              decoration: BoxDecoration(
                                color: TdPalette.field,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  CheckDot(
                                    done: t.complete,
                                    color: t.color,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      t.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w600,
                                        color: t.complete
                                            ? TdPalette.muted
                                            : TdPalette.ink,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    timeLabel(t.start),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: TdPalette.meta,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}
