import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:simple_food_ui/project_management/pm_model.dart';
import 'package:simple_food_ui/project_management/pm_style.dart';
import 'package:simple_food_ui/project_management/project_dashboard.dart';

/// Scripted walkthrough of the project management app for recording a reel.
///
/// Run on a device/simulator while screen recording:
///   `flutter test integration_test/project_management_reel_showcase_test.dart -d DEVICE_ID`
///
/// Story beats (~50s):
///   1. Dashboard: greeting and title rise, connections pop in, the white
///      sheet glides up and project cards deal in; the bell rings.
///   2. Notifications drop from the bell; search narrows the projects;
///      filters slide in a fresh list of cards whose bars fill as they land.
///   3. Open: the card turns into its pastel and fills the screen, then the
///      white sheet rises with the daily plan.
///   4. Plan: ticks fill and draw, the bar sweeps to green, a new plan is
///      added, the time tile starts tracking with a pulse.
///   5. A teammate card slides in and a nudge is sent; the handle drags the
///      plan shut and the colour shrinks back into the card.
///   6. Today sheet ring fills as work is ticked; a new task is planned and a
///      check draws in; the profile's week bars grow.
///
/// Each beat prints `REEL <name>` so a recorder can cut on markers.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('plays the project management reel flow', (tester) async {
    final start = DateTime.now();
    final pinned = DateTime(start.year, start.month, start.day, 10, 40);
    PmClock.now = () => pinned.add(DateTime.now().difference(start));
    addTearDown(() => PmClock.now = DateTime.now);
    PmStore.reset();

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ProjectDashboard(),
      ),
    );
    await _hold(tester, 0.4);
    await _beat(tester, 'enter', 0);
    await _beat(tester, 'dashboard', 2.2);

    await _tap(tester, 'pm-bell');
    await _hold(tester, 0.6);
    await _beat(tester, 'notes', 0.6);
    await _tap(tester, 'pm-note-n1');
    await _hold(tester, 0.5);
    await _tap(tester, 'pm-read-all');
    await _hold(tester, 0.8);
    await tester.tapAt(const Offset(200, 800));
    await _hold(tester, 0.8);

    await _tap(tester, 'pm-search');
    await _type(tester, 'pm-search', 'api');
    await _hold(tester, 0.5);
    await _beat(tester, 'search', 0.8);
    await _tap(tester, 'pm-search-clear');
    FocusManager.instance.primaryFocus?.unfocus();
    await _hold(tester, 1.2);

    await _tap(tester, 'pm-filter-soon');
    await _hold(tester, 0.3);
    await _beat(tester, 'filter', 1.2);
    await _tap(tester, 'pm-filter-active');
    await _hold(tester, 1.2);
    await _tap(tester, 'pm-filter-all');
    await _hold(tester, 1.4);
    await _scrollList(tester, 'pm-projects-scroll', 330);
    await _beat(tester, 'cards', 0.4);
    await _tap(tester, 'pm-project-messaging');
    await _hold(tester, 0.2);
    await _beat(tester, 'wash', 0);
    await _hold(tester, 0.2);
    await _beat(tester, 'rise', 0);
    await _hold(tester, 0.6);
    await _beat(tester, 'plan', 1.2);

    await _tap(tester, 'pm-task-m5');
    await _hold(tester, 0.8);
    await _tap(tester, 'pm-task-m6');
    await _hold(tester, 0.6);
    await _beat(tester, 'complete', 1);

    await _tap(tester, 'pm-plan-add');
    await _hold(tester, 0.4);
    await _type(tester, 'pm-plan-field', 'Ship beta build');
    await _tap(tester, 'pm-plan-submit');
    await _hold(tester, 0.4);
    await _beat(tester, 'added-plan', 1);

    await _scrollList(tester, 'pm-plan-scroll', 260);
    await _tap(tester, 'pm-timer');
    await _hold(tester, 1.4);
    await _beat(tester, 'timer', 1.2);
    await _tap(tester, 'pm-timer');
    await _hold(tester, 0.6);

    await _scrollList(tester, 'pm-plan-scroll', 1000);
    await _tap(tester, 'pm-plan-member-noah');
    await _hold(tester, 0.8);
    await _beat(tester, 'member', 0.6);
    await _tap(tester, 'pm-nudge');
    await _hold(tester, 0.4);
    await _beat(tester, 'nudged', 0.8);
    await tester.tapAt(const Offset(200, 60));
    await _hold(tester, 0.8);

    await _scrollList(tester, 'pm-plan-scroll', 0);
    await tester.timedDrag(
      _key('pm-plan-handle'),
      const Offset(0, 300),
      const Duration(milliseconds: 520),
    );
    await _hold(tester, 0.25);
    await _beat(tester, 'shrink', 0);
    await _hold(tester, 1);
    await _beat(tester, 'back', 0.6);

    await _tap(tester, 'pm-today');
    await _hold(tester, 0.8);
    await _beat(tester, 'today', 0.4);
    await _tap(tester, 'pm-today-b2');
    await _hold(tester, 0.6);
    await _tap(tester, 'pm-today-p1');
    await _hold(tester, 0.6);
    await _beat(tester, 'today-ticked', 0.8);
    await tester.tapAt(const Offset(200, 60));
    await _hold(tester, 0.9);

    await _tap(tester, 'pm-add');
    await _hold(tester, 0.8);
    await _type(tester, 'pm-new-title', 'Trail share sheet');
    FocusManager.instance.primaryFocus?.unfocus();
    await _hold(tester, 0.5);
    await _tap(tester, 'pm-new-project-campaign');
    await _hold(tester, 0.5);
    await _tap(tester, 'pm-new-due-1');
    await _hold(tester, 0.4);
    await _tap(tester, 'pm-new-est-120');
    await _hold(tester, 0.4);
    await _tap(tester, 'pm-new-who-maya');
    await _hold(tester, 0.4);
    await _beat(tester, 'new-task', 0.6);
    await _tap(tester, 'pm-new-add');
    await _hold(tester, 0.7);
    await _beat(tester, 'task-added', 0.9);
    await _tap(tester, 'pm-new-close');
    await _hold(tester, 1.4);
    await _beat(tester, 'fresh', 0.4);

    await _tap(tester, 'pm-avatar');
    await _hold(tester, 1.2);
    await _beat(tester, 'profile', 1);
    await tester.tapAt(const Offset(200, 60));
    await _hold(tester, 1);
    await _beat(tester, 'end', 1.2);
  });
}

Finder _key(String k) => find.byKey(ValueKey(k));

/// Glides a list to [to] the way a slow thumb would, then lets it rest.
Future<void> _scrollList(WidgetTester tester, String key, double to) async {
  final position = tester
      .state<ScrollableState>(
        find
            .descendant(of: _key(key), matching: find.byType(Scrollable))
            .first,
      )
      .position;
  final done = position.animateTo(
    to.clamp(0, position.maxScrollExtent),
    duration: const Duration(milliseconds: 700),
    curve: Curves.easeInOutCubic,
  );
  await _hold(tester, 0.8);
  await done;
  await _hold(tester, 0.3);
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.tap(_key(key));
  await tester.pump();
}

Future<void> _type(WidgetTester tester, String key, String text) async {
  for (var i = 1; i <= text.length; i++) {
    await tester.enterText(_key(key), text.substring(0, i));
    await _hold(tester, 0.12);
  }
}

Future<void> _beat(WidgetTester tester, String name, double holdAfter) async {
  debugPrint('REEL $name');
  await _hold(tester, 0.15);
  await _hold(tester, holdAfter);
}

Future<void> _hold(WidgetTester tester, double seconds) async {
  await tester.runAsync(
    () =>
        Future<void>.delayed(Duration(milliseconds: (seconds * 1000).round())),
  );
  await tester.pump();
}
