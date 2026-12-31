import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:simple_food_ui/Todo%20App%20UI/project_screen.dart';
import 'package:simple_food_ui/Todo%20App%20UI/todo_model.dart';
import 'package:simple_food_ui/Todo%20App%20UI/todo_style.dart';

/// Scripted walkthrough of the Todo app for recording a reel.
///
/// Run on a device/simulator while screen recording:
///   `flutter test integration_test/todo_reel_showcase_test.dart -d DEVICE_ID`
///
/// Story beats (~55s):
///   1. Home: greeting drops in, project cards deal in from the right and
///      their progress lines sweep, the gradient Progress panel rises.
///   2. Search narrows the carousel; the cards glide.
///   3. Curtain lift: the Progress panel rises up the screen and becomes the
///      planner header, day pills riding along; task cards rise beneath.
///   4. A card opens into its checklist; ticks draw, the line sweeps green
///      and the card bursts as it completes.
///   5. Day pills slide the list sideways; a task is deleted and undone.
///   6. A new task is composed and lands with a glow.
///   7. The curtain lowers back into the panel; stats ring, a teammate nudge
///      and the profile's week bars close the reel.
///
/// Each beat prints `REEL <name>` so a recorder can cut on markers.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('plays the todo reel flow', (tester) async {
    final start = DateTime.now();
    // A Wednesday morning, so the week always reads the same.
    final pinned = DateTime(2027, 3, 10, 10, 40);
    TdClock.now = () => pinned.add(DateTime.now().difference(start));
    addTearDown(() => TdClock.now = DateTime.now);
    TodoStore.reset();

    await tester.pumpWidget(
      const MaterialApp(debugShowCheckedModeBanner: false, home: MyProject()),
    );
    await _hold(tester, 0.3);
    await _beat(tester, 'enter', 0);
    await _beat(tester, 'home', 2.4);

    await _scrollList(tester, 'td-projects-scroll', 420);
    await _beat(tester, 'carousel', 0.4);
    await _scrollList(tester, 'td-projects-scroll', 0);

    await _tap(tester, 'td-search');
    await _type(tester, 'td-search', 'review');
    await _hold(tester, 0.5);
    await _beat(tester, 'search', 0.9);
    await _tap(tester, 'td-search-clear');
    FocusManager.instance.primaryFocus?.unfocus();
    await _hold(tester, 1.2);

    await _tap(tester, 'td-panel');
    await _hold(tester, 0.25);
    await _beat(tester, 'curtain', 0);
    await _hold(tester, 0.2);
    await _beat(tester, 'curtain-high', 0);
    await _hold(tester, 0.7);
    await _beat(tester, 'planner', 1.2);

    await _tap(tester, 'td-task-redesign');
    await _hold(tester, 0.9);
    await _beat(tester, 'checklist', 0.4);
    await _tap(tester, 'td-step-redesign-3');
    await _hold(tester, 0.6);
    await _tap(tester, 'td-step-redesign-4');
    await _hold(tester, 0.6);
    await _beat(tester, 'ticks', 0.4);
    await _tap(tester, 'td-task-all-redesign');
    await _hold(tester, 0.3);
    await _beat(tester, 'complete', 1.2);
    await _tapTitle(tester, 'td-task-redesign');
    await _hold(tester, 1);

    await _tap(tester, 'td-plan-day-3');
    await _hold(tester, 0.3);
    await _beat(tester, 'day-switch', 1.2);
    await _tap(tester, 'td-plan-day-5');
    await _hold(tester, 1.4);
    await _tap(tester, 'td-plan-day-2');
    await _hold(tester, 1.4);

    await _scrollList(tester, 'td-plan-scroll', 400);
    await _tap(tester, 'td-task-more-car');
    await _hold(tester, 0.8);
    await _beat(tester, 'menu', 0.6);
    await _tap(tester, 'td-action-delete');
    await _hold(tester, 0.3);
    await _beat(tester, 'deleted', 1.1);
    await _tap(tester, 'td-undo');
    await _hold(tester, 1.4);

    await _tap(tester, 'td-plan-add');
    await _hold(tester, 0.9);
    await _type(tester, 'td-new-title', 'Book flights to Denver');
    FocusManager.instance.primaryFocus?.unfocus();
    await _hold(tester, 0.5);
    await _tap(tester, 'td-new-color-indigo');
    await _hold(tester, 0.4);
    await _tap(tester, 'td-new-day-4');
    await _hold(tester, 0.4);
    await _tap(tester, 'td-new-time-900');
    await _hold(tester, 0.4);
    await _type(tester, 'td-new-step', 'Compare fares');
    await _tap(tester, 'td-new-step-add');
    await _hold(tester, 0.4);
    FocusManager.instance.primaryFocus?.unfocus();
    await _hold(tester, 0.7);
    await _tap(tester, 'td-new-who-jordan');
    await _hold(tester, 0.4);
    await _beat(tester, 'new-task', 0.6);
    await _tap(tester, 'td-new-add');
    await _hold(tester, 0.6);
    await _beat(tester, 'added', 1);
    await _tap(tester, 'td-new-close');
    await _hold(tester, 1.2);
    await _beat(tester, 'fresh', 1);

    await _tap(tester, 'td-plan-settings');
    await _hold(tester, 0.7);
    await _tap(tester, 'td-set-hide');
    await _hold(tester, 0.4);
    await _beat(tester, 'settings', 0.6);
    await _tap(tester, 'td-set-hide');
    await _hold(tester, 0.4);
    await tester.tapAt(const Offset(200, 120));
    await _hold(tester, 0.9);

    await _tap(tester, 'td-plan-back');
    await _hold(tester, 0.25);
    await _beat(tester, 'lower', 0);
    await _hold(tester, 0.6);
    await _beat(tester, 'back-home', 1);

    await _tap(tester, 'td-stats-open');
    await _hold(tester, 1.2);
    await _beat(tester, 'stats', 1);
    await tester.tapAt(const Offset(200, 80));
    await _hold(tester, 0.8);

    await _tap(tester, 'td-team-elena');
    await _hold(tester, 0.9);
    await _tap(tester, 'td-nudge');
    await _hold(tester, 0.4);
    await _beat(tester, 'nudged', 0.8);
    await tester.tapAt(const Offset(200, 80));
    await _hold(tester, 0.8);

    await _tap(tester, 'td-avatar');
    await _hold(tester, 1.2);
    await _beat(tester, 'profile', 1);
    await tester.tapAt(const Offset(200, 80));
    await _hold(tester, 1);
    await _beat(tester, 'end', 1.2);
  });
}

Finder _key(String k) => find.byKey(ValueKey(k));

/// Glides a list to [to] the way a slow thumb would, then lets it rest.
Future<void> _scrollList(WidgetTester tester, String key, double to) async {
  final position = tester
      .state<ScrollableState>(
        find.descendant(of: _key(key), matching: find.byType(Scrollable)).first,
      )
      .position;
  final done = position.animateTo(
    to.clamp(0, position.maxScrollExtent),
    duration: const Duration(milliseconds: 800),
    curve: Curves.easeInOutCubic,
  );
  await _hold(tester, 0.9);
  await done;
  await _hold(tester, 0.3);
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.tap(_key(key));
  await tester.pump();
}

/// Taps a card on its title row, clear of its checklist.
Future<void> _tapTitle(WidgetTester tester, String key) async {
  await tester.tapAt(tester.getTopLeft(_key(key)) + const Offset(80, 34));
  await tester.pump();
}

Future<void> _type(WidgetTester tester, String key, String text) async {
  for (var i = 1; i <= text.length; i++) {
    await tester.enterText(_key(key), text.substring(0, i));
    await _hold(tester, 0.08);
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
