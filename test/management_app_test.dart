import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_food_ui/Management/management_call.dart';
import 'package:simple_food_ui/Management/management_dashboard.dart';
import 'package:simple_food_ui/Management/management_model.dart';
import 'package:simple_food_ui/Management/management_project.dart';
import 'package:simple_food_ui/Management/management_style.dart';
import 'package:simple_food_ui/Management/management_transitions.dart';

/// Wednesday morning, 20 minutes before the design review.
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
    home: const ManagementDashboard(),
  );
}

Widget _reducedMotion(BuildContext context, Widget? child) => MediaQuery(
  data: MediaQuery.of(context).copyWith(disableAnimations: true),
  child: child!,
);

Finder _key(String k) => find.byKey(ValueKey(k));

String _text(WidgetTester tester, String key) =>
    tester.widget<Text>(_key(key)).data!;

Future<void> _run(WidgetTester tester, Duration d) async {
  for (var i = 0; i < d.inMilliseconds ~/ 50; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Scrolls the schedule sheet until [key] is built and visible, then taps.
Future<void> _sheetTap(WidgetTester tester, String key) async {
  await tester.scrollUntilVisible(
    _key(key),
    120,
    scrollable: find
        .descendant(
          of: _key('mgmt-schedule-sheet'),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

Future<void> _tab(WidgetTester tester, int i) async {
  await tester.tap(_key('mgmt-tab-$i'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    MgmtClock.now = () => _now;
    MgmtStore.reset();
  });
  tearDown(() => MgmtClock.now = DateTime.now);

  testWidgets('home keeps the original layout with fictional data', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Hi, Jennifer!'), findsOneWidget);
    expect(find.text('Good Morning'), findsOneWidget);
    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text("Let's schedule your project"), findsOneWidget);
    expect(find.text('Ongoing Project'), findsOneWidget);
    for (final id in ['mobile', 'dashboard', 'banner', 'uiux']) {
      expect(_key('mgmt-project-$id'), findsOneWidget);
    }
    expect(_key('mgmt-project-ai'), findsNothing);

    final words = <String>{};
    for (final tab in [0, 1, 2]) {
      await _tab(tester, tab);
      words.addAll(
        tester
            .widgetList<Text>(find.byType(Text))
            .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
            .join(' ')
            .split(RegExp(r'[^A-Za-z]+')),
      );
    }
    for (final w in [
      'Dribble',
      'Dribbble',
      'Notion',
      'FlatIcons',
      'Google',
      'Microsoft',
      'Zoom',
      'Slack',
      'Pakistan',
      'Karachi',
      'Lahore',
    ]) {
      expect(words.contains(w), isFalse, reason: w);
    }
  });

  testWidgets('search, see all and the next meeting bar', (tester) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    expect(find.textContaining('Design review'), findsOneWidget);
    expect(find.text('in 20 min'), findsOneWidget);

    await tester.tap(_key('mgmt-see-all'));
    await tester.pumpAndSettle();
    await tester.drag(_key('mgmt-home-scroll'), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(_key('mgmt-project-food'), findsOneWidget);
    await tester.drag(_key('mgmt-home-scroll'), const Offset(0, 800));
    await tester.pumpAndSettle();

    await tester.enterText(_key('mgmt-search'), 'dash');
    await tester.pumpAndSettle();
    expect(_key('mgmt-project-dashboard'), findsOneWidget);
    expect(_key('mgmt-project-mobile'), findsNothing);
    await tester.enterText(_key('mgmt-search'), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No projects match “zzz”'), findsOneWidget);
    await tester.tap(_key('mgmt-search-clear'));
    await tester.pumpAndSettle();
    expect(_key('mgmt-project-mobile'), findsOneWidget);

    await tester.tap(_key('mgmt-next'));
    await tester.pumpAndSettle();
    expect(find.text('Meetings'), findsWidgets);
    expect(_text(tester, 'mgmt-up-next-title'), 'Design review');
  });

  testWidgets('bell rings in the notifications and marks them read', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    expect(_text(tester, 'mgmt-bell-count'), '4');
    await tester.tap(_key('mgmt-bell'));
    await tester.pumpAndSettle();
    expect(_key('mgmt-notes'), findsOneWidget);
    await tester.tap(_key('mgmt-note-n1'));
    await tester.pumpAndSettle();
    expect(_text(tester, 'mgmt-bell-count'), '3');
    await tester.tap(_key('mgmt-read-all'));
    await tester.pumpAndSettle();
    expect(MgmtStore.unread, 0);
    await tester.tapAt(const Offset(200, 820));
    await tester.pumpAndSettle();
    expect(_key('mgmt-notes'), findsNothing);
  });

  testWidgets('projects open, tick tasks and complete from the menu', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await tester.tap(_key('mgmt-project-mobile'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectPage), findsOneWidget);
    expect(_text(tester, 'mgmt-project-name'), 'Mobile App');
    expect(_text(tester, 'mgmt-project-percent'), '40%');
    await tester.tap(_key('mgmt-task-m3'));
    await tester.pumpAndSettle();
    expect(_text(tester, 'mgmt-project-percent'), '60%');
    expect(MgmtStore.project('mobile').doneCount, 3);

    await tester.tap(_key('mgmt-project-more'));
    await tester.pumpAndSettle();
    await tester.tap(_key('mgmt-action-complete'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(200, 100));
    await tester.pumpAndSettle();
    expect(_text(tester, 'mgmt-project-percent'), '100%');
    expect(_text(tester, 'mgmt-project-status'), 'Complete');

    await tester.tap(_key('mgmt-project-back'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectPage), findsNothing);

    // The card menu opens the project too.
    await tester.tap(_key('mgmt-more-banner'));
    await tester.pumpAndSettle();
    await tester.tap(_key('mgmt-action-open'));
    await tester.pumpAndSettle();
    expect(_text(tester, 'mgmt-project-name'), 'Banner');
  });

  testWidgets('schedule a meeting into a free slot', (tester) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await tester.tap(_key('mgmt-schedule'));
    await tester.pumpAndSettle();
    expect(_key('mgmt-schedule-sheet'), findsOneWidget);
    // 11:00 and 11:30 clash with the design review; noon is the first free.
    expect(find.text('Schedule · 12:00 PM'), findsOneWidget);

    await _sheetTap(tester, 'mgmt-sch-dur-60');
    await _sheetTap(tester, 'mgmt-sch-time-1400');
    // 2:00 is sprint planning, so the pick doesn't take.
    expect(find.text('Schedule · 12:00 PM'), findsOneWidget);
    await _sheetTap(tester, 'mgmt-sch-time-1500');
    expect(find.text('Schedule · 3:00 PM'), findsOneWidget);
    await _sheetTap(tester, 'mgmt-sch-person-lucas');
    await _sheetTap(tester, 'mgmt-sch-kind-room');
    await tester.tap(_key('mgmt-sch-confirm'));
    await tester.pumpAndSettle();
    expect(_key('mgmt-sch-done'), findsOneWidget);
    expect(find.text('Meeting scheduled'), findsOneWidget);
    await tester.tap(_key('mgmt-sch-close'));
    await tester.pumpAndSettle();

    final added = MgmtStore.meetings.value.last;
    expect(added.title, 'Team sync');
    expect(added.hour, 15);
    expect(added.minutes, 60);
    expect(added.kind, MeetingKind.room);
    expect(added.attendees, containsAll(['jennifer', 'ethan', 'lucas']));

    await _tab(tester, 1);
    expect(_key('mgmt-meeting-${added.id}'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('meetings: days, up next, expand, remind and join a call', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await _tab(tester, 1);
    expect(_text(tester, 'mgmt-up-next-title'), 'Design review');
    expect(_key('mgmt-now-line'), findsOneWidget);

    await tester.tap(_key('mgmt-day-1'));
    await tester.pumpAndSettle();
    expect(_text(tester, 'mgmt-up-next-title'), 'Roadmap sync');
    await tester.tap(_key('mgmt-day-3'));
    await tester.pumpAndSettle();
    expect(find.text('No meetings'), findsOneWidget);
    await tester.tap(_key('mgmt-day-0'));
    await tester.pumpAndSettle();

    await tester.drag(_key('mgmt-meet-scroll'), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(_key('mgmt-meeting-sprint'));
    await tester.pumpAndSettle();
    expect(find.text('Pick sprint goals'), findsOneWidget);
    // Lift the card's buttons clear of the floating tab bar.
    await tester.drag(_key('mgmt-meet-scroll'), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(_key('mgmt-remind-sprint'));
    await tester.pumpAndSettle();
    expect(find.text('Reminder on'), findsOneWidget);
    expect(MgmtStore.reminders.value, contains('sprint'));

    await tester.tap(_key('mgmt-join-sprint'));
    await tester.pumpAndSettle();
    expect(find.byType(CallPage), findsOneWidget);
    expect(find.text('Sprint planning'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(_text(tester, 'mgmt-call-timer'), '00:03');
    await tester.tap(_key('mgmt-call-mic'));
    await tester.tap(_key('mgmt-call-cam'));
    await tester.tap(_key('mgmt-call-react'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.mic_off_rounded), findsWidgets);
    await tester.tap(_key('mgmt-call-leave'));
    await tester.pumpAndSettle();
    expect(find.byType(CallPage), findsNothing);
  });

  testWidgets('profile: live stats, folders and team projects', (tester) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await tester.tap(_key('mgmt-avatar'));
    await tester.pumpAndSettle();
    expect(find.text('Jennifer Hayes'), findsOneWidget);
    expect(find.text('Product Manager'), findsOneWidget);
    expect(find.text('Folders'), findsOneWidget);
    expect(find.text('My Team'), findsOneWidget);

    await tester.tap(_key('mgmt-folder-design'));
    await tester.pumpAndSettle();
    expect(_key('mgmt-folder-sheet'), findsOneWidget);
    expect(find.text('Booking flow v3.fig'), findsOneWidget);
    await tester.tapAt(const Offset(200, 100));
    await tester.pumpAndSettle();

    await tester.tap(_key('mgmt-folders-all'));
    await tester.pumpAndSettle();
    expect(find.text('Show less'), findsOneWidget);
    await tester.drag(_key('mgmt-profile-scroll'), const Offset(0, -700));
    await tester.pumpAndSettle();
    await tester.tap(_key('mgmt-teams-all'));
    await tester.pumpAndSettle();
    await tester.drag(_key('mgmt-profile-scroll'), const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(_key('mgmt-team-uiux'), findsOneWidget);
    await tester.tap(_key('mgmt-team-uiux'));
    await tester.pumpAndSettle();
    expect(_text(tester, 'mgmt-project-name'), 'UI/UX');
  });

  testWidgets('full motion: flip open, circle into the call, tab slides', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester, reduced: false));
    await _run(tester, const Duration(seconds: 2));

    await tester.tap(_key('mgmt-project-dashboard'));
    await _run(tester, const Duration(milliseconds: 200));
    expect(find.byType(FlipOpen), findsOneWidget);
    await _run(tester, const Duration(seconds: 2));
    expect(find.byType(ProjectPage), findsOneWidget);
    await tester.tap(_key('mgmt-task-d4'));
    await _run(tester, const Duration(seconds: 2));
    expect(MgmtStore.project('dashboard').complete, isTrue);
    await tester.tap(_key('mgmt-project-back'));
    await _run(tester, const Duration(seconds: 2));

    await tester.tap(_key('mgmt-bell'));
    await _run(tester, const Duration(seconds: 1));
    await tester.tapAt(const Offset(200, 820));
    await _run(tester, const Duration(seconds: 1));

    await tester.tap(_key('mgmt-tab-1'));
    await _run(tester, const Duration(seconds: 2));
    await tester.tap(_key('mgmt-day-1'));
    await _run(tester, const Duration(seconds: 1));
    await tester.tap(_key('mgmt-day-0'));
    await _run(tester, const Duration(seconds: 1));
    await tester.tap(_key('mgmt-hero-join'));
    await _run(tester, const Duration(milliseconds: 300));
    expect(find.byType(CallPage), findsOneWidget);
    await _run(tester, const Duration(seconds: 3));
    await tester.tap(_key('mgmt-call-react'));
    await _run(tester, const Duration(seconds: 2));
    await tester.tap(_key('mgmt-call-leave'));
    await _run(tester, const Duration(seconds: 1));

    await tester.tap(_key('mgmt-meet-add'));
    await _run(tester, const Duration(seconds: 1));
    await tester.tap(_key('mgmt-sch-confirm'));
    await _run(tester, const Duration(seconds: 2));
    await tester.tap(_key('mgmt-sch-close'));
    await _run(tester, const Duration(seconds: 3));

    await tester.tap(_key('mgmt-tab-2'));
    await _run(tester, const Duration(seconds: 2));
    await tester.tap(_key('mgmt-folder-design'));
    await _run(tester, const Duration(seconds: 1));
    expect(find.text('Icon set.svg'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('compact phone has no overflow anywhere', (tester) async {
    await tester.pumpWidget(_app(tester, size: const Size(360, 640)));
    await tester.pumpAndSettle();
    await tester.tap(_key('mgmt-see-all'));
    await tester.pumpAndSettle();
    await tester.tap(_key('mgmt-schedule'));
    await tester.pumpAndSettle();
    await tester.tap(_key('mgmt-sch-confirm'));
    await tester.pumpAndSettle();
    await tester.tap(_key('mgmt-sch-close'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(_key('mgmt-project-uiux'));
    await tester.pumpAndSettle();
    await tester.tap(_key('mgmt-project-uiux'));
    await tester.pumpAndSettle();
    await tester.drag(_key('mgmt-project-scroll'), const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.drag(_key('mgmt-project-scroll'), const Offset(0, 900));
    await tester.pumpAndSettle();
    await tester.tap(_key('mgmt-project-back'));
    await tester.pumpAndSettle();
    await _tab(tester, 1);
    await tester.tap(_key('mgmt-hero-join'));
    await tester.pumpAndSettle();
    await tester.tap(_key('mgmt-call-leave'));
    await tester.pumpAndSettle();
    await _tab(tester, 2);
    await tester.drag(_key('mgmt-profile-scroll'), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 2));
  });
}
