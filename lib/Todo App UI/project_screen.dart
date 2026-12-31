import 'package:flutter/material.dart';

import 'project_dashboard.dart';
import 'todo_model.dart';
import 'todo_sheets.dart';
import 'todo_style.dart';
import 'todo_transitions.dart';
import 'todo_widgets.dart';

/// The Todo home: greeting, search, the Projects carousel and the gradient
/// Progress panel with the week's day pills and the team.
class MyProject extends StatefulWidget {
  const MyProject({super.key});

  @override
  State<MyProject> createState() => _MyProjectState();
}

class _MyProjectState extends State<MyProject> {
  final GlobalKey _panelKey = GlobalKey();
  final GlobalKey _pillsKey = GlobalKey();
  final TextEditingController _search = TextEditingController();
  final FocusNode _focus = FocusNode();
  final DateTime _openedAt = DateTime.now();
  final Map<String, VoidCallback> _leaving = {};
  String _query = '';
  bool _curtainUp = false;

  @override
  void initState() {
    super.initState();
    _search.addListener(() {
      if (_search.text != _query) setState(() => _query = _search.text);
    });
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    _focus.dispose();
    super.dispose();
  }

  bool get _early =>
      DateTime.now().difference(_openedAt) < const Duration(milliseconds: 1400);

  /// Lifts the Progress panel into the planner.
  Future<void> _open({int? day, String? focus}) async {
    if (_curtainUp) return;
    _focus.unfocus();
    if (day != null) TodoStore.day.value = day;
    final panel = globalRect(_panelKey);
    final pills = globalRect(_pillsKey);
    final origin = panel == null || pills == null
        ? null
        : CurtainOrigin(panel: panel, pillsTop: pills.top - panel.top);
    setState(() => _curtainUp = true);
    await pushUntilGone(
      Navigator.of(context),
      tdCurtainRoute<void>(
        context,
        ProjectDashBoard(origin: origin, focusId: focus),
      ),
    );
    if (mounted) setState(() => _curtainUp = false);
  }

  Future<void> _more(TodoItem item) async {
    final action = await showTaskActions(context, item, canOpen: true);
    if (!mounted || action == null) return;
    switch (action) {
      case TaskAction.open:
        _open(day: item.day, focus: item.id);
      case TaskAction.toggle:
        TodoStore.toggleAll(item.id);
      case TaskAction.nextDay:
        final from = item.day;
        TodoStore.move(item.id, from + 1);
        showUndo(
          context,
          'Moved to ${weekdaysLong[from + 1]}',
          () => TodoStore.move(item.id, from),
        );
      case TaskAction.delete:
        setState(
          () => _leaving[item.id] = () {
            final undo = TodoStore.remove(item.id);
            if (undo == null) return;
            showUndo(context, 'Task deleted', () => TodoStore.restore(undo));
          },
        );
    }
  }

  Future<void> _seeAll() async {
    final id = await showAllTasksSheet(context);
    if (!mounted || id == null) return;
    final item = TodoStore.byId(id);
    if (item != null) _open(day: item.day, focus: id);
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Scaffold(
      backgroundColor: TdPalette.page,
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _focus.unfocus,
        child: CustomScrollView(
          key: const ValueKey('td-home-scroll'),
          physics: const ClampingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: mq.padding.top + 10),
                  TdEntrance(
                    offset: const Offset(0, -12),
                    child: _header(context),
                  ),
                  const SizedBox(height: 14),
                  TdEntrance(
                    delay: const Duration(milliseconds: 90),
                    offset: const Offset(0, 14),
                    child: _searchField(context),
                  ),
                  const SizedBox(height: 10),
                  TdEntrance(
                    delay: const Duration(milliseconds: 150),
                    offset: const Offset(0, 12),
                    child: TdSectionHeader(
                      title: _query.trim().isEmpty ? 'Projects' : 'Results',
                      action: 'See All',
                      actionKey: const ValueKey('td-projects-all'),
                      onAction: _seeAll,
                    ),
                  ),
                  SizedBox(height: 204, child: _carousel(context)),
                  TdEntrance(
                    delay: const Duration(milliseconds: 300),
                    offset: const Offset(0, 12),
                    child: TdSectionHeader(
                      title: 'Progress',
                      action: 'All Stats',
                      actionKey: const ValueKey('td-stats-open'),
                      onAction: () => showStatsSheet(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: TdEntrance(
                delay: const Duration(milliseconds: 260),
                offset: const Offset(0, 170),
                duration: const Duration(milliseconds: 900),
                child: _panel(context, mq.padding.bottom),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          TdPressable(
            key: const ValueKey('td-avatar'),
            onTap: () => showProfileSheet(context),
            scale: 0.92,
            child: const TdAvatar(me, size: 62, ring: 0),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting(),
                  style: const TextStyle(fontSize: 14, color: TdPalette.ink),
                ),
                const Text(
                  'Adam Smith',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 26,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
          TdRoundButton(
            key: const ValueKey('td-settings'),
            icon: Icons.settings_outlined,
            onTap: () => showSettingsSheet(context),
          ),
        ],
      ),
    );
  }

  Widget _searchField(BuildContext context) {
    final focused = _focus.hasFocus;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: AnimatedContainer(
        duration: TdMotion.of(context, const Duration(milliseconds: 260)),
        decoration: BoxDecoration(
          color: focused ? Colors.white : TdPalette.field,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: focused
                ? TdPalette.ink.withValues(alpha: 0.12)
                : Colors.white.withValues(alpha: 0),
          ),
          boxShadow: focused ? TdPalette.softShadow : null,
        ),
        child: TextField(
          key: const ValueKey('td-search'),
          controller: _search,
          focusNode: _focus,
          textInputAction: TextInputAction.search,
          style: const TextStyle(fontSize: 15, color: TdPalette.ink),
          decoration: InputDecoration(
            hintText: 'Search Task',
            hintStyle: const TextStyle(color: TdPalette.muted),
            prefixIcon: AnimatedSwitcher(
              duration: TdMotion.of(context, const Duration(milliseconds: 220)),
              child: Icon(
                Icons.search_rounded,
                key: ValueKey(focused),
                color: focused ? TdPalette.ink : TdPalette.muted,
              ),
            ),
            suffixIcon: AnimatedSwitcher(
              duration: TdMotion.of(context, const Duration(milliseconds: 220)),
              transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
              child: _query.isEmpty
                  ? const SizedBox.shrink(key: ValueKey('none'))
                  : IconButton(
                      key: const ValueKey('td-search-clear'),
                      onPressed: _search.clear,
                      icon: const Icon(
                        Icons.cancel_rounded,
                        color: TdPalette.meta,
                        size: 20,
                      ),
                    ),
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
      ),
    );
  }

  Widget _carousel(BuildContext context) {
    return ValueListenableBuilder<List<TodoItem>>(
      valueListenable: TodoStore.items,
      builder: (context, _, _) {
        final results = TodoStore.search(_query);
        final key = _query.trim().isEmpty
            ? 'featured'
            : results.map((i) => i.id).join(',');
        return AnimatedSwitcher(
          duration: TdMotion.of(context, const Duration(milliseconds: 420)),
          switchInCurve: TdMotion.emphasized,
          transitionBuilder: (c, a) => FadeTransition(
            opacity: a,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0.05, 0),
                end: Offset.zero,
              ).animate(a),
              child: c,
            ),
          ),
          child: KeyedSubtree(
            key: ValueKey(key),
            child: results.isEmpty
                ? _noResults()
                : ListView.builder(
                    key: const ValueKey('td-projects-scroll'),
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    itemCount: results.length,
                    itemBuilder: (context, i) => _projectCard(results[i], i),
                  ),
          ),
        );
      },
    );
  }

  Widget _projectCard(TodoItem item, int i) {
    final delay = Duration(milliseconds: (_early ? 220 : 30) + i * 90);
    return Leaving(
      key: ValueKey('leave-${item.id}'),
      axis: Axis.horizontal,
      leaving: _leaving.containsKey(item.id),
      onGone: () {
        final then = _leaving.remove(item.id);
        setState(() {});
        then?.call();
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 10, 8, 14),
        child: Center(
          child: TdEntrance(
            delay: delay,
            offset: const Offset(70, 0),
            scale: 0.94,
            duration: const Duration(milliseconds: 760),
            child: SizedBox(
              width: 266,
              child: TaskCard(
                key: ValueKey('td-project-${item.id}'),
                item: item,
                moreKey: ValueKey('td-project-more-${item.id}'),
                showDay: true,
                lineDelay: delay + const Duration(milliseconds: 320),
                onTap: () => _open(day: item.day, focus: item.id),
                onMore: () => _more(item),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _noResults() {
    return Center(
      key: const ValueKey('td-no-results'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search_off_rounded, size: 34, color: TdPalette.meta),
          const SizedBox(height: 8),
          Text(
            'No tasks match “${_query.trim()}”',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: TdPalette.ink,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Try a project name or a step',
            style: TextStyle(fontSize: 13, color: TdPalette.muted),
          ),
        ],
      ),
    );
  }

  Widget _panel(BuildContext context, double bottomPad) {
    return Opacity(
      // The planner's curtain stands in for the panel while it is open.
      opacity: _curtainUp ? 0 : 1,
      child: Container(
        key: _panelKey,
        constraints: const BoxConstraints(minHeight: 330),
        decoration: const BoxDecoration(
          gradient: TdPalette.gradient,
          borderRadius: BorderRadius.vertical(top: Radius.elliptical(30, 40)),
        ),
        padding: EdgeInsets.only(top: 22, bottom: bottomPad + 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TdPressable(
              key: const ValueKey('td-panel'),
              onTap: () => _open(),
              scale: 0.98,
              child: PanelIntro(
                lineDelay: Duration(milliseconds: _early ? 900 : 0),
              ),
            ),
            const SizedBox(height: 18),
            Padding(
              key: _pillsKey,
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: ValueListenableBuilder<int>(
                valueListenable: TodoStore.day,
                builder: (context, day, _) => DayPills(
                  selected: day,
                  keyPrefix: 'td-home-day',
                  onSelect: (d) => _open(day: d),
                ),
              ),
            ),
            const SizedBox(height: 22),
            TeamRow(onTap: (m) => showMemberSheet(context, m)),
          ],
        ),
      ),
    );
  }
}
