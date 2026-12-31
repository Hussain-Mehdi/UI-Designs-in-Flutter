import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'daily_plan.dart';
import 'pm_model.dart';
import 'pm_projects.dart';
import 'pm_sheets.dart';
import 'pm_style.dart';
import 'pm_transitions.dart';

/// The original "Task for Today" dashboard: cream page, greeting, search,
/// last connections and a white sheet of active projects.
class ProjectDashboard extends StatefulWidget {
  const ProjectDashboard({super.key});

  @override
  State<ProjectDashboard> createState() => _ProjectDashboardState();
}

class _ProjectDashboardState extends State<ProjectDashboard> {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  String _query = '';
  bool _all = false;

  @override
  void initState() {
    super.initState();
    _search.addListener(() {
      final q = _search.text.trim().toLowerCase();
      if (q != _query) setState(() => _query = q);
    });
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  bool _matches(PmProject p) {
    if (_query.isEmpty) return true;
    bool has(String s) => s.toLowerCase().contains(_query);
    return has(p.name) || has(p.client) || p.tasks.any((t) => has(t.title));
  }

  void _open(PmProject p, Rect origin) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      pmWashRoute(
        DailyPlan(
          projectId: p.id,
          origin: origin,
          preview: ProjectCard(project: p, still: true),
        ),
      ),
    );
  }

  Widget _in(int i, Widget child, {Offset offset = const Offset(0, 18)}) =>
      PmEntrance(
        delay: Duration(milliseconds: 60 + i * 70),
        offset: offset,
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Material(
      color: PmPalette.page,
      child: ValueListenableBuilder<List<PmProject>>(
        valueListenable: PmStore.projects,
        builder: (context, projects, _) {
          final today = PmStore.today().length;
          final matching = projects.where(_matches).toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: top + 6),
              _in(
                0,
                Padding(
                  padding: const EdgeInsets.only(left: 10, right: 14),
                  child: Row(
                    children: [
                      PmPressable(
                        key: const ValueKey('pm-avatar'),
                        onTap: () => showProfileSheet(context),
                        child: const Avatar(me, radius: 25),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(left: 8),
                        child: Text(
                          'Hi, Kira',
                          style: TextStyle(fontSize: 14, color: PmPalette.ink),
                        ),
                      ),
                      const Spacer(),
                      const _Bell(),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 24, left: 20, right: 20),
                child: _in(
                  1,
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Task for Today',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                            color: PmPalette.ink,
                          ),
                        ),
                      ),
                      PmPressable(
                        key: const ValueKey('pm-add'),
                        scale: 0.88,
                        onTap: () => showNewTaskSheet(context),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(
                            color: Colors.black,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.add_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 16, top: 2),
                child: _in(
                  2,
                  PmPressable(
                    key: const ValueKey('pm-today'),
                    onTap: () => showTodaySheet(context),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _Star(count: today),
                          const SizedBox(width: 5),
                          RollText(
                            '$today',
                            key: const ValueKey('pm-today-count'),
                            style: const TextStyle(color: PmPalette.ink),
                          ),
                          const SizedBox(width: 5),
                          const Text(
                            'Available',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: PmPalette.body,
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 16,
                            color: PmPalette.grey,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 12, left: 20, right: 20),
                child: _in(
                  3,
                  _SearchField(controller: _search, focus: _searchFocus),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 20, top: 24, right: 20),
                child: _in(
                  4,
                  PmSectionHeader(
                    title: 'Last Connection',
                    actionKey: const ValueKey('pm-connections-all'),
                    onAction: () => showTeamSheet(context, [
                      for (final m in members) m.id,
                    ], title: 'Last Connection'),
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.only(left: 15, top: 10),
                height: 62,
                child: const _Connections(),
              ),
              Expanded(
                child: PmEntrance(
                  delay: const Duration(milliseconds: 260),
                  offset: const Offset(0, 140),
                  duration: const Duration(milliseconds: 820),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 22),
                    child: ActiveProjects(
                      projects: matching,
                      query: _search.text.trim(),
                      all: _all,
                      onToggleAll: () => setState(() => _all = !_all),
                      onOpen: _open,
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

/// The star twirls each time the count changes.
class _Star extends StatefulWidget {
  const _Star({required this.count});

  final int count;

  @override
  State<_Star> createState() => _StarState();
}

class _StarState extends State<_Star> {
  int _spins = 0;

  @override
  void didUpdateWidget(_Star old) {
    super.didUpdateWidget(old);
    if (old.count != widget.count) _spins++;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedRotation(
      turns: _spins * 0.2,
      duration: PmMotion.of(context, const Duration(milliseconds: 600)),
      curve: const Cubic(0.3, 1.4, 0.5, 1),
      child: const Icon(Icons.star_rounded, color: PmPalette.star),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.focus});

  final TextEditingController controller;
  final FocusNode focus;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final has = value.text.isNotEmpty;
        return TextField(
          key: const ValueKey('pm-search'),
          controller: controller,
          focusNode: focus,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Search',
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 16,
            ),
            suffixIcon: AnimatedSwitcher(
              duration: PmMotion.of(context, const Duration(milliseconds: 220)),
              transitionBuilder: (c, a) => RotationTransition(
                turns: Tween(begin: 0.75, end: 1.0).animate(a),
                child: ScaleTransition(scale: a, child: c),
              ),
              child: has
                  ? IconButton(
                      key: const ValueKey('pm-search-clear'),
                      onPressed: () {
                        controller.clear();
                        focus.unfocus();
                      },
                      icon: const Icon(Icons.close_rounded),
                    )
                  : IconButton(
                      key: const ValueKey('pm-search-icon'),
                      onPressed: focus.requestFocus,
                      icon: const Icon(Icons.search_outlined),
                    ),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
        );
      },
    );
  }
}

class _Connections extends StatelessWidget {
  const _Connections();

  @override
  Widget build(BuildContext context) {
    final faces = members.where((m) => m.photo != null).take(4).toList();
    final extra = members.length - faces.length;
    return ListView(
      scrollDirection: Axis.horizontal,
      children: [
        for (var i = 0; i < faces.length; i++)
          PmEntrance(
            delay: Duration(milliseconds: 340 + i * 70),
            offset: const Offset(18, 0),
            scale: 0.6,
            child: Padding(
              padding: const EdgeInsets.only(right: 6),
              child: PmPressable(
                key: ValueKey('pm-member-${faces[i].id}'),
                onTap: () => showMemberSheet(context, faces[i].id),
                child: Avatar(faces[i], radius: 30, dot: true),
              ),
            ),
          ),
        PmEntrance(
          delay: Duration(milliseconds: 340 + faces.length * 70),
          offset: const Offset(18, 0),
          scale: 0.6,
          child: PmPressable(
            key: const ValueKey('pm-connections-more'),
            onTap: () => showTeamSheet(context, [
              for (final m in members) m.id,
            ], title: 'Last Connection'),
            child: CircleAvatar(
              backgroundColor: PmPalette.chip,
              radius: 30,
              child: Text(
                '+$extra',
                style: const TextStyle(color: PmPalette.ink),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The bell rings once when there is news, and wears an unread badge.
class _Bell extends StatefulWidget {
  const _Bell();

  @override
  State<_Bell> createState() => _BellState();
}

class _BellState extends State<_Bell> with SingleTickerProviderStateMixin {
  late final AnimationController _ring = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started || PmMotion.reduced(context)) return;
    _started = true;
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (mounted && PmStore.unread() > 0) _ring.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PmPressable(
      key: const ValueKey('pm-bell'),
      scale: 0.86,
      onTap: () => showNotifications(context),
      child: SizedBox(
        width: 40,
        height: 40,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            AnimatedBuilder(
              animation: _ring,
              builder: (context, child) {
                final t = _ring.value;
                final angle = math.sin(t * math.pi * 6) * 0.35 * (1 - t);
                return Transform.rotate(
                  angle: angle,
                  alignment: Alignment.topCenter,
                  child: child,
                );
              },
              child: const Icon(
                Icons.notifications_active_outlined,
                color: PmPalette.ink,
              ),
            ),
            ValueListenableBuilder<Set<String>>(
              valueListenable: PmStore.read,
              builder: (context, read, _) {
                final n = PmStore.unread();
                return Positioned(
                  top: 4,
                  right: 4,
                  child: AnimatedScale(
                    duration: PmMotion.of(
                      context,
                      const Duration(milliseconds: 300),
                    ),
                    curve: Curves.easeOutBack,
                    scale: n == 0 ? 0 : 1,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 16),
                      height: 16,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: PmPalette.urgent,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: PmPalette.page, width: 1.5),
                      ),
                      child: Text(
                        '$n',
                        key: const ValueKey('pm-bell-count'),
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
