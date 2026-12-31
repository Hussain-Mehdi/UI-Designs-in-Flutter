import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:simple_food_ui/Management/management_dashboard.dart';
import 'package:simple_food_ui/Management/management_model.dart';
import 'package:simple_food_ui/Management/management_style.dart';

/// Scripted walkthrough of the team management app for recording a reel.
///
/// Run on a device/simulator while screen recording:
///   `flutter test integration_test/management_reel_showcase_test.dart -d DEVICE_ID`
///
/// The clock is pinned to 10:40 AM today so there is always a meeting
/// coming up, whatever time the reel is recorded.
///
/// Story beats (~60s):
///   1. Home: greeting rises, the welcome art animates, project cards deal in;
///      the bell rings and drops notifications; search narrows the projects.
///   2. Project: the card flips over into the project page; ticking tasks
///      sweeps the progress ring.
///   3. Schedule: pick a length, a free slot and a teammate; the calendar page
///      drops in and a check draws on it.
///   4. Meetings: the day pill springs across the week and the timeline
///      slides; a meeting expands, the reminder bell swings.
///   5. Call: Join grows into the call in a circle; the speaker ring moves
///      between teammates and reactions float up.
///   6. Profile: stats count up; a folder opens; a team flips into its project.
///
/// Each beat prints `REEL <name>` so a recorder can cut on markers.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('plays the management reel flow', (tester) async {
    final start = DateTime.now();
    final pinned = DateTime(start.year, start.month, start.day, 10, 40);
    MgmtClock.now = () => pinned.add(DateTime.now().difference(start));
    addTearDown(() => MgmtClock.now = DateTime.now);
    MgmtStore.reset();

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ManagementDashboard(),
      ),
    );
    await _hold(tester, 0.5);
    await _beat(tester, 'enter', 0);
    await _beat(tester, 'home', 2.2);

    await _tap(tester, 'mgmt-bell');
    await _hold(tester, 0.6);
    await _beat(tester, 'notes', 0.6);
    await _tap(tester, 'mgmt-note-n1');
    await _hold(tester, 0.5);
    await _tap(tester, 'mgmt-read-all');
    await _hold(tester, 0.8);
    await tester.tapAt(const Offset(200, 780));
    await _hold(tester, 0.8);

    await _tap(tester, 'mgmt-search');
    await _type(tester, 'mgmt-search', 'ui');
    await _hold(tester, 0.6);
    await _beat(tester, 'search', 0.8);
    await _tap(tester, 'mgmt-search-clear');
    FocusManager.instance.primaryFocus?.unfocus();
    await _hold(tester, 1);

    await _tap(tester, 'mgmt-project-mobile');
    await _hold(tester, 0.3);
    await _beat(tester, 'flip', 0);
    await _hold(tester, 0.5);
    await _beat(tester, 'project', 1.2);
    await _tap(tester, 'mgmt-task-m3');
    await _hold(tester, 0.7);
    await _tap(tester, 'mgmt-task-m4');
    await _hold(tester, 0.5);
    await _beat(tester, 'tasks', 1);
    await _tap(tester, 'mgmt-project-back');
    await _hold(tester, 1.3);

    await _tap(tester, 'mgmt-schedule');
    await _hold(tester, 0.7);
    await _beat(tester, 'schedule', 0.6);
    await _tap(tester, 'mgmt-sch-time-1500');
    await _hold(tester, 0.6);
    await _scrollSheet(tester, -260);
    await _tap(tester, 'mgmt-sch-dur-45');
    await _hold(tester, 0.7);
    await _scrollSheet(tester, -200);
    await _tap(tester, 'mgmt-sch-person-lucas');
    await _hold(tester, 0.6);
    await _tap(tester, 'mgmt-sch-confirm');
    await _hold(tester, 0.5);
    await _beat(tester, 'scheduled', 1.4);
    await _tap(tester, 'mgmt-sch-close');
    await _hold(tester, 1);

    await _tap(tester, 'mgmt-tab-1');
    await _hold(tester, 0.6);
    await _beat(tester, 'meetings', 1.6);
    await _tap(tester, 'mgmt-day-1');
    await _hold(tester, 1.2);
    await _beat(tester, 'tomorrow', 0.4);
    await _tap(tester, 'mgmt-day-0');
    await _hold(tester, 1.2);
    await tester.drag(
      find.byKey(const ValueKey('mgmt-meet-scroll')),
      const Offset(0, -260),
    );
    await _hold(tester, 0.6);
    await _tap(tester, 'mgmt-meeting-design');
    await _hold(tester, 0.8);
    await tester.drag(
      find.byKey(const ValueKey('mgmt-meet-scroll')),
      const Offset(0, -200),
    );
    await _hold(tester, 0.6);
    await _tap(tester, 'mgmt-remind-design');
    await _hold(tester, 0.4);
    await _beat(tester, 'expanded', 1);
    await _tap(tester, 'mgmt-join-design');
    await _hold(tester, 0.35);
    await _beat(tester, 'join', 0);
    await _hold(tester, 1);
    await _beat(tester, 'call', 1.6);
    await _tap(tester, 'mgmt-call-react');
    await _hold(tester, 0.3);
    await _tap(tester, 'mgmt-call-react');
    await _hold(tester, 0.3);
    await _tap(tester, 'mgmt-call-react');
    await _hold(tester, 0.4);
    await _beat(tester, 'reactions', 1.6);
    await _tap(tester, 'mgmt-call-cam');
    await _hold(tester, 1.2);
    await _tap(tester, 'mgmt-call-leave');
    await _hold(tester, 1.2);

    await _tap(tester, 'mgmt-tab-2');
    await _hold(tester, 0.6);
    await _beat(tester, 'profile', 1.8);
    await _tap(tester, 'mgmt-folder-design');
    await _hold(tester, 0.7);
    await _beat(tester, 'folder', 1);
    await tester.tapAt(const Offset(200, 120));
    await _hold(tester, 0.8);
    await tester.drag(
      find.byKey(const ValueKey('mgmt-profile-scroll')),
      const Offset(0, -400),
    );
    await _hold(tester, 0.8);
    await _tap(tester, 'mgmt-team-ai');
    await _hold(tester, 1.4);
    await _beat(tester, 'team-project', 1.2);
    await _tap(tester, 'mgmt-project-back');
    await _hold(tester, 1.2);
    await _beat(tester, 'end', 1.5);
  });
}

Future<void> _scrollSheet(WidgetTester tester, double dy) async {
  await tester.drag(
    find
        .descendant(
          of: find.byKey(const ValueKey('mgmt-schedule-sheet')),
          matching: find.byType(Scrollable),
        )
        .first,
    Offset(0, dy),
  );
  await _hold(tester, 0.6);
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(ValueKey(key)));
  await tester.pump();
}

Future<void> _type(WidgetTester tester, String key, String text) async {
  for (var i = 1; i <= text.length; i++) {
    await tester.enterText(find.byKey(ValueKey(key)), text.substring(0, i));
    await _hold(tester, 0.18);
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
