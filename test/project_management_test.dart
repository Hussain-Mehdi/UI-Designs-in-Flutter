import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_food_ui/project_management/daily_plan.dart';
import 'package:simple_food_ui/project_management/pm_model.dart';
import 'package:simple_food_ui/project_management/pm_style.dart';
import 'package:simple_food_ui/project_management/pm_transitions.dart';
import 'package:simple_food_ui/project_management/project_dashboard.dart';

/// Wednesday morning.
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
    home: const ProjectDashboard(),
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

Future<void> _openPlan(WidgetTester tester, String id) async {
  await tester.scrollUntilVisible(
    _key('pm-project-$id'),
    150,
    scrollable: find
        .descendant(
          of: _key('pm-projects-scroll'),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await _tap(tester, 'pm-project-$id');
  expect(find.byType(DailyPlan), findsOneWidget);
}

/// Scrolls the daily plan until [key] is built and visible, then taps.
Future<void> _planTap(WidgetTester tester, String key) async {
  await tester.scrollUntilVisible(
    _key(key),
    150,
    scrollable: find
        .descendant(
          of: _key('pm-plan-scroll'),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

Future<void> _dismissSheet(WidgetTester tester) async {
  await tester.tapAt(const Offset(200, 30));
  await tester.pumpAndSettle();
}

List<String> _words(WidgetTester tester) => tester
    .widgetList<Text>(find.byType(Text))
    .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
    .join(' ')
    .split(RegExp(r'[^A-Za-z]+'));

void main() {
  setUp(() {
    PmClock.now = () => _now;
    PmStore.reset();
  });
  tearDown(() => PmClock.now = DateTime.now);

  testWidgets('dashboard and daily plan keep the original layout', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    expect(find.text('Hi, Kira'), findsOneWidget);
    expect(find.text('Task for Today'), findsOneWidget);
    expect(find.text('Available'), findsOneWidget);
    expect(_rolled(tester, 'pm-today-count'), '5');
    expect(find.text('Last Connection'), findsOneWidget);
    expect(find.text('Active Projects'), findsOneWidget);
    expect(find.text('Blogs and social posts'), findsOneWidget);
    expect(find.text('Due Monday'), findsOneWidget);
    expect(_key('pm-project-api'), findsNothing);
    final words = {..._words(tester)};

    await _openPlan(tester, 'messaging');
    expect(find.text('Messaging ID'), findsWidgets);
    expect(find.text('Your daily plans'), findsOneWidget);
    expect(find.text('67%'), findsOneWidget);
    expect(find.text('4 of 6 completed'), findsOneWidget);
    expect(find.text('Task Finished'), findsOneWidget);
    expect(find.text('17'), findsOneWidget);
    expect(find.text('3h 12m'), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
    words.addAll(_words(tester));

    for (final w in [
      'Microsoft',
      'Google',
      'IBM',
      'Oracle',
      'Facebook',
      'WhatsApp',
      'Telegram',
      'Viber',
      'Pakistan',
      'Karachi',
      'Lahore',
    ]) {
      expect(words.contains(w), isFalse, reason: w);
    }
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('search filters projects and See All shows the rest', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await tester.enterText(_key('pm-search'), 'map');
    await tester.pumpAndSettle();
    expect(_key('pm-project-maps'), findsOneWidget);
    expect(_key('pm-project-blogs'), findsNothing);
    expect(find.text('Results'), findsOneWidget);

    // Task titles count too.
    await tester.enterText(_key('pm-search'), 'webhooks');
    await tester.pumpAndSettle();
    expect(_key('pm-project-api'), findsOneWidget);

    await tester.enterText(_key('pm-search'), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No projects match “zzz”'), findsOneWidget);
    await tester.enterText(_key('pm-search'), '');
    await tester.pumpAndSettle();

    // Filters slide in a new list; counts follow the data.
    await tester.ensureVisible(_key('pm-filter-soon'));
    await tester.tap(_key('pm-filter-soon'));
    await tester.pumpAndSettle();
    expect(_key('pm-project-messaging'), findsOneWidget);
    expect(_key('pm-project-blogs'), findsNothing);
    await tester.ensureVisible(_key('pm-filter-done'));
    await tester.tap(_key('pm-filter-done'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing finished yet'), findsOneWidget);
    PmStore.completeAll('maps');
    await tester.pumpAndSettle();
    expect(_key('pm-project-maps'), findsOneWidget);
    await tester.ensureVisible(_key('pm-filter-all'));
    await tester.tap(_key('pm-filter-all'));
    await tester.pumpAndSettle();
    await tester.enterText(_key('pm-search'), 'zzz');
    await tester.pumpAndSettle();
    await tester.tap(_key('pm-search-clear'));
    await tester.pumpAndSettle();
    expect(find.text('Active Projects'), findsOneWidget);

    await tester.tap(_key('pm-projects-all'));
    await tester.pumpAndSettle();
    expect(find.text('Show less'), findsOneWidget);
    await tester.scrollUntilVisible(
      _key('pm-project-api'),
      200,
      scrollable: find
          .descendant(
            of: _key('pm-projects-scroll'),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(_key('pm-project-api'), findsOneWidget);
  });

  testWidgets('daily plan: tick plans, add one, track time, close', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await _openPlan(tester, 'messaging');

    // Open plans are listed first.
    await tester.tap(_key('pm-task-m5'));
    await tester.pumpAndSettle();
    expect(find.text('5 of 6 completed'), findsOneWidget);
    expect(find.text('18'), findsOneWidget);
    await tester.tap(_key('pm-task-m6'));
    await tester.pumpAndSettle();
    expect(find.text('All 6 completed'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);

    await tester.tap(_key('pm-plan-see-all'));
    await tester.pumpAndSettle();
    expect(_key('pm-task-m1'), findsOneWidget);

    await _planTap(tester, 'pm-plan-add');
    await tester.enterText(_key('pm-plan-field'), 'Ship TestFlight build');
    await tester.tap(_key('pm-plan-submit'));
    await tester.pumpAndSettle();
    expect(find.text('Ship TestFlight build'), findsOneWidget);
    final p = PmStore.byId('messaging');
    expect((p.done, p.tasks.length), (6, 7));

    await _planTap(tester, 'pm-timer');
    expect(find.text('Tracking…'), findsOneWidget);
    expect(PmStore.tracking.value, 'messaging');
    await tester.tap(_key('pm-timer'));
    await tester.pumpAndSettle();
    expect(find.text('Tracked Time'), findsOneWidget);

    await _planTap(tester, 'pm-overview-more');
    expect(find.text('Show less'), findsWidgets);

    await _planTap(tester, 'pm-plan-member-noah');
    expect(find.text('Noah Fischer'), findsOneWidget);
    await _dismissSheet(tester);

    await tester.tap(_key('pm-plan-close'));
    await tester.pumpAndSettle();
    expect(find.byType(DailyPlan), findsNothing);
    // m5 and m6 done, one new plan due today.
    expect(_rolled(tester, 'pm-today-count'), '4');
    expect(find.text('6/7'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('more menu completes a project and the handle drags it shut', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await _openPlan(tester, 'hospital');
    await tester.tap(_key('pm-plan-more'));
    await tester.pumpAndSettle();
    expect(_key('pm-actions'), findsOneWidget);
    await tester.tap(_key('pm-action-complete'));
    await tester.pumpAndSettle();
    expect(find.text('All 4 completed'), findsOneWidget);

    await tester.tap(_key('pm-plan-more'));
    await tester.pumpAndSettle();
    await tester.tap(_key('pm-action-add'));
    await tester.pumpAndSettle();
    expect(_key('pm-plan-field'), findsOneWidget);
    await tester.tap(_key('pm-plan-cancel'));
    await tester.pumpAndSettle();

    // A short drag springs back; a long one closes.
    await tester.drag(_key('pm-plan-handle'), const Offset(0, 60));
    await tester.pumpAndSettle();
    expect(find.byType(DailyPlan), findsOneWidget);
    await tester.drag(_key('pm-plan-handle'), const Offset(0, 320));
    await tester.pumpAndSettle();
    expect(find.byType(DailyPlan), findsNothing);
    expect(find.text('Completed'), findsOneWidget);
    expect(PmStore.byId('hospital').complete, isTrue);
  });

  testWidgets('today sheet ticks off work and a new task joins a project', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await tester.tap(_key('pm-today'));
    await tester.pumpAndSettle();
    expect(_key('pm-today-sheet'), findsOneWidget);
    expect(find.text('5 of 5 left'), findsOneWidget);
    await tester.tap(_key('pm-today-p1'));
    await tester.pumpAndSettle();
    expect(find.text('4 of 5 left'), findsOneWidget);
    // Ticked rows stay in place while the sheet is open.
    expect(_key('pm-today-p1'), findsOneWidget);
    await _dismissSheet(tester);
    expect(_rolled(tester, 'pm-today-count'), '4');

    await tester.tap(_key('pm-add'));
    await tester.pumpAndSettle();
    expect(find.text('Name your task'), findsOneWidget);
    await tester.enterText(_key('pm-new-title'), 'Trail share sheet');
    await tester.scrollUntilVisible(
      _key('pm-new-project-maps'),
      120,
      scrollable: find
          .descendant(
            of: _key('pm-new-projects'),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(_key('pm-new-project-maps'));
    await tester.pumpAndSettle();
    await tester.tap(_key('pm-new-est-120'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(_key('pm-new-who-noah'));
    await tester.tap(_key('pm-new-who-noah'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(_key('pm-new-add'));
    await tester.tap(_key('pm-new-add'));
    await tester.pumpAndSettle();
    expect(find.text('Task added'), findsOneWidget);
    await tester.tap(_key('pm-new-close'));
    await tester.pumpAndSettle();

    final task = PmStore.byId('maps').tasks.last;
    expect(task.title, 'Trail share sheet');
    expect(task.assignee, 'noah');
    expect(task.minutes, 120);
    expect(_rolled(tester, 'pm-today-count'), '5');
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('members, notifications and profile all respond', (tester) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();

    await tester.tap(_key('pm-member-sofia'));
    await tester.pumpAndSettle();
    expect(find.text('Sofia Marquez'), findsOneWidget);
    await tester.tap(_key('pm-nudge'));
    await tester.pumpAndSettle();
    expect(find.text('Nudge sent'), findsOneWidget);
    await _dismissSheet(tester);

    await tester.tap(_key('pm-connections-more'));
    await tester.pumpAndSettle();
    expect(find.text('9 members'), findsOneWidget);
    await tester.tap(_key('pm-team-grace'));
    await tester.pumpAndSettle();
    expect(find.text('Grace Kim'), findsOneWidget);
    await tester.tap(_key('pm-member-back'));
    await tester.pumpAndSettle();
    expect(find.text('9 members'), findsOneWidget);
    await _dismissSheet(tester);

    expect(tester.widget<Text>(_key('pm-bell-count')).data, '4');
    await tester.tap(_key('pm-bell'));
    await tester.pumpAndSettle();
    expect(_key('pm-notes'), findsOneWidget);
    await tester.tap(_key('pm-note-n1'));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(_key('pm-bell-count')).data, '3');
    await tester.tap(_key('pm-read-all'));
    await tester.pumpAndSettle();
    expect(PmStore.unread(), 0);
    await tester.tapAt(const Offset(200, 820));
    await tester.pumpAndSettle();
    expect(_key('pm-notes'), findsNothing);

    await tester.tap(_key('pm-avatar'));
    await tester.pumpAndSettle();
    expect(find.text('Kira Lane'), findsOneWidget);
    expect(find.text('This week'), findsOneWidget);
  });

  testWidgets('full motion: colour wash opens and closes the plan', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester, reduced: false));
    await _run(tester, const Duration(seconds: 2));

    await tester.tap(_key('pm-project-blogs'));
    await _run(tester, const Duration(milliseconds: 150));
    expect(find.byType(WashStage), findsOneWidget);
    // The dashboard is still painted under the growing card.
    expect(find.byType(ProjectDashboard), findsOneWidget);
    await _run(tester, const Duration(seconds: 2));
    expect(find.text('Your daily plans'), findsOneWidget);

    await tester.tap(_key('pm-task-b2'));
    await _run(tester, const Duration(seconds: 1));
    expect(PmStore.byId('blogs').tasks[1].done, isTrue);

    await tester.tap(_key('pm-plan-close'));
    await _run(tester, const Duration(milliseconds: 200));
    expect(find.byType(DailyPlan), findsOneWidget);
    await _run(tester, const Duration(seconds: 1));
    expect(find.byType(DailyPlan), findsNothing);

    await tester.ensureVisible(_key('pm-project-messaging'));
    await _run(tester, const Duration(seconds: 1));
    await tester.tap(_key('pm-project-messaging'));
    await _run(tester, const Duration(seconds: 2));
    await tester.drag(_key('pm-plan-handle'), const Offset(0, 320));
    await _run(tester, const Duration(seconds: 1));
    expect(find.byType(DailyPlan), findsNothing);

    await tester.tap(_key('pm-bell'));
    await _run(tester, const Duration(seconds: 1));
    await tester.tapAt(const Offset(200, 820));
    await _run(tester, const Duration(seconds: 1));
    await tester.tap(_key('pm-add'));
    await _run(tester, const Duration(seconds: 1));
    await tester.enterText(_key('pm-new-title'), 'Hike test');
    await _run(tester, const Duration(milliseconds: 300));
    await tester.ensureVisible(_key('pm-new-add'));
    await tester.tap(_key('pm-new-add'));
    await _run(tester, const Duration(seconds: 2));
    expect(find.text('Task added'), findsOneWidget);
    await tester.tap(_key('pm-new-close'));
    await _run(tester, const Duration(seconds: 3));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('compact phone has no overflow anywhere', (tester) async {
    await tester.pumpWidget(_app(tester, size: const Size(360, 640)));
    await tester.pumpAndSettle();
    await tester.tap(_key('pm-projects-all'));
    await tester.pumpAndSettle();
    await _openPlan(tester, 'hospital');
    await tester.drag(_key('pm-plan-scroll'), const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.tap(_key('pm-plan-close'));
    await tester.pumpAndSettle();
    await tester.tap(_key('pm-today'));
    await tester.pumpAndSettle();
    await _dismissSheet(tester);
    await tester.tap(_key('pm-add'));
    await tester.pumpAndSettle();
    await _dismissSheet(tester);
    await tester.tap(_key('pm-avatar'));
    await tester.pumpAndSettle();
    await _dismissSheet(tester);
    await tester.tap(_key('pm-bell'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
