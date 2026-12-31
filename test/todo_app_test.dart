import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_food_ui/Todo%20App%20UI/project_dashboard.dart';
import 'package:simple_food_ui/Todo%20App%20UI/project_screen.dart';
import 'package:simple_food_ui/Todo%20App%20UI/todo_model.dart';
import 'package:simple_food_ui/Todo%20App%20UI/todo_style.dart';

/// Wednesday morning; the week runs Monday 8 to Sunday 14 March.
final DateTime _now = DateTime(2027, 3, 10, 10, 40);

Widget _app(
  WidgetTester tester, {
  Size size = const Size(393, 852),
  bool reduced = true,
}) {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  return MaterialApp(
    builder: reduced ? _reducedMotion : null,
    home: const MyProject(),
  );
}

Widget _reducedMotion(BuildContext context, Widget? child) => MediaQuery(
  data: MediaQuery.of(context).copyWith(disableAnimations: true),
  child: child!,
);

Finder _key(String k) => find.byKey(ValueKey(k));

Future<void> _run(WidgetTester tester, Duration d) async {
  for (var i = 0; i < d.inMilliseconds ~/ 50; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

String _rolled(WidgetTester tester, String key) => tester
    .widget<Text>(
      find.descendant(of: _key(key), matching: find.byType(Text)).last,
    )
    .data!;

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(_key(key));
  await tester.pumpAndSettle();
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

/// Taps a card on its title row, clear of the step rows below it.
Future<void> _tapCard(WidgetTester tester, String key) async {
  await tester.ensureVisible(_key(key));
  await tester.pumpAndSettle();
  await tester.tapAt(tester.getTopLeft(_key(key)) + const Offset(80, 34));
  await tester.pumpAndSettle();
}

Future<void> _dismissSheet(WidgetTester tester) async {
  await tester.tapAt(const Offset(200, 30));
  await tester.pumpAndSettle();
}

Future<void> _openPlanner(WidgetTester tester) async {
  await _tap(tester, 'td-panel');
  expect(find.byType(ProjectDashBoard), findsOneWidget);
}

List<String> _words(WidgetTester tester) => tester
    .widgetList<Text>(find.byType(Text))
    .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
    .join(' ')
    .split(RegExp(r'[^A-Za-z]+'));

void main() {
  setUp(() {
    TdClock.now = () => _now;
    TodoStore.reset();
  });
  tearDown(() => TdClock.now = DateTime.now);

  testWidgets('home keeps the original layout with live data', (tester) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    expect(find.text('Good Morning'), findsOneWidget);
    expect(find.text('Adam Smith'), findsOneWidget);
    expect(find.text('Search Task'), findsOneWidget);
    expect(find.text('Projects'), findsOneWidget);
    expect(find.text('See All'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('All Stats'), findsOneWidget);
    expect(find.text('Create and Check Daily Task'), findsOneWidget);
    expect(find.text('Redesign Main Page'), findsOneWidget);
    expect(find.text('Wed · 11:00 AM'), findsOneWidget);
    expect(find.text('3/7 tasks'), findsOneWidget);
    expect(find.text('33% this week'), findsOneWidget);
    for (final m in team) {
      expect(_key('td-team-${m.id}'), findsOneWidget);
    }
    for (var d = 0; d < 7; d++) {
      expect(_key('td-home-day-$d'), findsOneWidget);
    }
    final words = {..._words(tester)};
    for (final typo in ['Redeign', 'Traning', 'Sats', 'Pakistan']) {
      expect(words.contains(typo), isFalse, reason: typo);
    }
  });

  testWidgets('planner ticks steps, completes tasks and switches days', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await _openPlanner(tester);
    expect(_rolled(tester, 'td-plan-date'), 'Wednesday, 10 March 2027');
    expect(_rolled(tester, 'td-plan-dayname'), 'Today');
    expect(_rolled(tester, 'td-plan-count'), '3 tasks');
    expect(_key('td-task-redesign'), findsOneWidget);
    expect(_key('td-task-medical'), findsOneWidget);
    expect(_key('td-task-car'), findsOneWidget);

    await _tap(tester, 'td-task-redesign');
    expect(_key('td-step-redesign-3'), findsOneWidget);
    expect(find.text('4 steps to go'), findsOneWidget);
    await _tap(tester, 'td-step-redesign-3');
    expect(TodoStore.byId('redesign')!.doneCount, 4);
    expect(find.text('3 steps to go'), findsOneWidget);
    await _tap(tester, 'td-task-all-redesign');
    expect(TodoStore.byId('redesign')!.complete, isTrue);
    expect(find.text('All done'), findsOneWidget);
    expect(find.text('Reopen'), findsOneWidget);
    await _tap(tester, 'td-task-all-redesign');
    expect(TodoStore.byId('redesign')!.doneCount, 0);
    await _tapCard(tester, 'td-task-redesign');
    expect(_key('td-step-redesign-3'), findsNothing);

    await _tap(tester, 'td-plan-day-5');
    expect(TodoStore.day.value, 5);
    expect(_rolled(tester, 'td-plan-date'), 'Saturday, 13 March 2027');
    expect(_key('td-task-run'), findsOneWidget);
    expect(_key('td-task-market'), findsOneWidget);
    expect(_key('td-task-redesign'), findsNothing);
    await _tap(tester, 'td-plan-day-3');
    expect(_rolled(tester, 'td-plan-dayname'), 'Tomorrow');

    await _tap(tester, 'td-plan-back');
    expect(find.byType(ProjectDashBoard), findsNothing);
    expect(find.text('Create and Check Daily Task'), findsOneWidget);
  });

  testWidgets('task menu moves, deletes and undoes', (tester) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await _openPlanner(tester);

    await _tap(tester, 'td-task-more-medical');
    expect(_key('td-actions'), findsOneWidget);
    expect(find.text('Move to Thursday'), findsOneWidget);
    await _tap(tester, 'td-action-next');
    expect(TodoStore.byId('medical')!.day, 3);
    expect(_key('td-task-medical'), findsNothing);
    expect(find.text('Moved to Thursday'), findsOneWidget);
    await _tap(tester, 'td-undo');
    expect(TodoStore.byId('medical')!.day, 2);
    expect(_key('td-task-medical'), findsOneWidget);

    await _tap(tester, 'td-task-more-car');
    await _tap(tester, 'td-action-delete');
    expect(TodoStore.byId('car'), isNull);
    expect(_rolled(tester, 'td-plan-count'), '2 tasks');
    await _tap(tester, 'td-undo');
    expect(TodoStore.byId('car'), isNotNull);
    expect(_rolled(tester, 'td-plan-count'), '3 tasks');

    await _tap(tester, 'td-task-more-car');
    await _tap(tester, 'td-action-toggle');
    expect(TodoStore.byId('car')!.complete, isTrue);

    await _tap(tester, 'td-plan-day-6');
    await _tap(tester, 'td-task-more-plan');
    expect(find.text('Already the last day of the week'), findsOneWidget);
    await tester.tap(_key('td-action-next'));
    await tester.pumpAndSettle();
    expect(_key('td-actions'), findsOneWidget);
    await _dismissSheet(tester);
  });

  testWidgets('new task sheet adds a task and opens it in the planner', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await _openPlanner(tester);
    await _tap(tester, 'td-plan-add');
    expect(_key('td-new-sheet'), findsOneWidget);
    expect(find.text('Name your task'), findsOneWidget);
    await tester.enterText(_key('td-new-title'), 'Launch checklist');
    await tester.pumpAndSettle();
    expect(find.text('Add to Wednesday'), findsOneWidget);
    await _tap(tester, 'td-new-color-rose');
    await _tap(tester, 'td-new-day-4');
    expect(find.text('Add to Friday'), findsOneWidget);
    await _tap(tester, 'td-new-time-900');
    await tester.enterText(_key('td-new-step'), 'Draft release notes');
    await _tap(tester, 'td-new-step-add');
    await tester.enterText(_key('td-new-step'), 'Ping QA');
    await _tap(tester, 'td-new-step-add');
    expect(find.text('Draft release notes'), findsOneWidget);
    await _tap(tester, 'td-new-who-elena');
    await _tap(tester, 'td-new-add');
    expect(_key('td-new-done'), findsOneWidget);
    expect(find.text('Added to Friday at 3:00 PM'), findsOneWidget);

    final added = TodoStore.items.value.last;
    expect(added.title, 'Launch checklist');
    expect(added.day, 4);
    expect(added.start, 900);
    expect(added.steps, ['Draft release notes', 'Ping QA']);
    expect(added.members, ['elena']);
    expect(added.color, rose.color);

    await _tap(tester, 'td-new-close');
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(TodoStore.day.value, 4);
    expect(_key('td-task-${added.id}'), findsOneWidget);
    expect(_rolled(tester, 'td-plan-count'), '3 tasks');
  });

  testWidgets('search, See All and carousel cards reach the planner', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await tester.enterText(_key('td-search'), 'retro');
    await tester.pumpAndSettle();
    expect(find.text('Results'), findsOneWidget);
    expect(_key('td-project-retro'), findsOneWidget);
    expect(_key('td-project-redesign'), findsNothing);
    await tester.enterText(_key('td-search'), 'honey');
    await tester.pumpAndSettle();
    expect(_key('td-project-market'), findsOneWidget);
    await tester.enterText(_key('td-search'), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No tasks match “zzz”'), findsOneWidget);
    await _tap(tester, 'td-search-clear');
    expect(find.text('Projects'), findsOneWidget);
    expect(_key('td-project-redesign'), findsOneWidget);

    await _tap(tester, 'td-projects-all');
    expect(_key('td-all'), findsOneWidget);
    await tester.scrollUntilVisible(
      _key('td-all-plan'),
      200,
      scrollable: find
          .descendant(
            of: _key('td-all-scroll'),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(_key('td-all-plan'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ProjectDashBoard), findsOneWidget);
    expect(TodoStore.day.value, 6);
    expect(_key('td-step-plan-0'), findsOneWidget);
    await _tap(tester, 'td-plan-back');

    await _tap(tester, 'td-project-redesign');
    await tester.pump(const Duration(seconds: 1));
    expect(TodoStore.day.value, 2);
    expect(_key('td-step-redesign-0'), findsOneWidget);
    await _tap(tester, 'td-plan-back');

    await _tap(tester, 'td-home-day-1');
    expect(TodoStore.day.value, 1);
    expect(_key('td-task-training'), findsOneWidget);
  });

  testWidgets('settings hide finished tasks; home card menu deletes', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await _tap(tester, 'td-home-day-1');
    expect(_key('td-task-training'), findsOneWidget);
    await _tap(tester, 'td-plan-settings');
    await _tap(tester, 'td-set-hide');
    expect(TodoStore.hideDone.value, isTrue);
    await _tap(tester, 'td-set-reminders');
    expect(TodoStore.reminders.value, isFalse);
    await _tap(tester, 'td-set-sounds');
    expect(TodoStore.sounds.value, isFalse);
    await _dismissSheet(tester);
    expect(_key('td-task-training'), findsNothing);
    expect(_key('td-task-feedback'), findsOneWidget);
    await _tap(tester, 'td-task-feedback');
    await _tap(tester, 'td-task-all-feedback');
    expect(find.text('Everything here is done'), findsOneWidget);
    await _tap(tester, 'td-plan-day-6');
    expect(find.text('Plan the Week Ahead'), findsOneWidget);
    await _tap(tester, 'td-plan-back');

    await _tap(tester, 'td-project-more-medical');
    expect(find.text('Open in planner'), findsOneWidget);
    await _tap(tester, 'td-action-delete');
    expect(TodoStore.byId('medical'), isNull);
    expect(_key('td-project-medical'), findsNothing);
    await _tap(tester, 'td-undo');
    expect(_key('td-project-medical'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const ValueKey('td-project-redesign'), skipOffstage: false),
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'td-project-more-redesign');
    await _tap(tester, 'td-action-next');
    expect(find.text('Thu · 11:00 AM'), findsOneWidget);
  });

  testWidgets('profile, stats and team sheets', (tester) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await _tap(tester, 'td-avatar');
    expect(_key('td-profile'), findsOneWidget);
    expect(find.text('Product Designer'), findsOneWidget);
    expect(find.text('This week'), findsOneWidget);
    await _dismissSheet(tester);

    await _tap(tester, 'td-stats-open');
    expect(_key('td-stats'), findsOneWidget);
    expect(find.text('33%'), findsOneWidget);
    expect(find.text('19 of 58 steps checked this week'), findsOneWidget);
    await _dismissSheet(tester);

    await _tap(tester, 'td-team-elena');
    expect(find.text('Elena Ruiz'), findsOneWidget);
    expect(find.text('Nudge Elena'), findsOneWidget);
    await _tap(tester, 'td-nudge');
    expect(find.text('Nudge sent'), findsOneWidget);
    expect(TodoStore.nudged.value, {'elena'});
    await _dismissSheet(tester);

    await _tap(tester, 'td-settings');
    expect(_key('td-settings'), findsWidgets);
    await _dismissSheet(tester);
  });

  testWidgets('full motion: curtain lifts, lowers and cards burst', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester, reduced: false));
    await _run(tester, const Duration(seconds: 3));

    await tester.tap(_key('td-home-day-3'));
    await tester.pump();
    await _run(tester, const Duration(milliseconds: 300));
    expect(find.byType(ProjectDashBoard), findsOneWidget);
    await _run(tester, const Duration(seconds: 2));
    expect(_rolled(tester, 'td-plan-date'), 'Thursday, 11 March 2027');

    await tester.tap(_key('td-task-meeting'));
    await _run(tester, const Duration(seconds: 1));
    await tester.tap(_key('td-task-all-meeting'));
    await _run(tester, const Duration(seconds: 1));
    expect(TodoStore.byId('meeting')!.complete, isTrue);

    await tester.tap(_key('td-plan-day-4'));
    await _run(tester, const Duration(seconds: 2));
    expect(_key('td-task-handoff'), findsOneWidget);

    await tester.tap(_key('td-task-more-retro'));
    await _run(tester, const Duration(seconds: 1));
    await tester.tap(_key('td-action-delete'));
    await _run(tester, const Duration(seconds: 2));
    expect(TodoStore.byId('retro'), isNull);
    await _run(tester, const Duration(seconds: 4));

    await tester.tap(_key('td-plan-back'));
    await tester.pump();
    await _run(tester, const Duration(milliseconds: 300));
    expect(find.byType(ProjectDashBoard), findsOneWidget);
    await _run(tester, const Duration(seconds: 1));
    expect(find.byType(ProjectDashBoard), findsNothing);

    await tester.enterText(_key('td-search'), 'call');
    await _run(tester, const Duration(seconds: 2));
    expect(_key('td-project-car'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('compact phone has no overflow', (tester) async {
    await tester.pumpWidget(_app(tester, size: const Size(360, 640)));
    await tester.pumpAndSettle();
    await _openPlanner(tester);
    await _tap(tester, 'td-task-redesign');
    await _tap(tester, 'td-plan-add');
    Navigator.of(tester.element(_key('td-new-title'))).pop();
    await tester.pumpAndSettle();
    await _tap(tester, 'td-plan-back');
    await _tap(tester, 'td-stats-open');
    await _dismissSheet(tester);
    expect(tester.takeException(), isNull);
  });
}
