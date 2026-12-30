import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_food_ui/fitness%20app/forge_home.dart';
import 'package:simple_food_ui/fitness%20app/forge_intro.dart';
import 'package:simple_food_ui/fitness%20app/forge_model.dart';
import 'package:simple_food_ui/fitness%20app/forge_transitions.dart';

Widget _app(
  WidgetTester tester, {
  Size size = const Size(393, 852),
  Widget home = const ForgeHome(),
  bool reduced = true,
}) {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  return MaterialApp(builder: reduced ? _reducedMotion : null, home: home);
}

/// Applies reduced motion app-wide so routes and sheets see it too.
Widget _reducedMotion(BuildContext context, Widget? child) => MediaQuery(
  data: MediaQuery.of(context).copyWith(disableAnimations: true),
  child: child!,
);

Finder _key(String k) => find.byKey(ValueKey(k));

String _text(WidgetTester tester, String key) {
  final w = tester.widget(_key(key));
  if (w is Text) return w.data!;
  return tester
      .widget<Text>(find.descendant(of: _key(key), matching: find.byType(Text)))
      .data!;
}

/// The live workout never settles (its clock and heart rate tick), so step
/// time in frame-sized slices instead of pumpAndSettle.
Future<void> _run(WidgetTester tester, Duration d) async {
  final frames = d.inMilliseconds ~/ 100;
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _openProgram(WidgetTester tester, String id) async {
  await tester.ensureVisible(_key('forge-program-$id'));
  await tester.pumpAndSettle();
  await tester.tap(_key('forge-program-$id'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(ForgeStore.reset);

  testWidgets('intro goal shapes the home carousel, US-only fiction', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester, home: const ForgeIntro()));
    await tester.pumpAndSettle();
    expect(_key('forge-wordmark'), findsOneWidget);

    await tester.tap(_key('forge-goal-endurance'));
    await tester.pumpAndSettle();
    await tester.tap(_key('forge-begin'));
    await tester.pumpAndSettle();

    expect(ForgeStore.goal.value, ForgeGoal.endurance);
    expect(find.text('2 plans'), findsOneWidget);
    expect(_key('forge-program-engine'), findsOneWidget);

    const banned = [
      'Pakistan',
      'Karachi',
      'Lahore',
      'Nike',
      'Adidas',
      'Peloton',
      'Apple',
      'Fitbit',
      'Garmin',
      'Strava',
      'Gold\'s',
    ];
    final texts = [
      for (final t in tester.widgetList<Text>(find.byType(Text)))
        t.data ?? t.textSpan?.toPlainText() ?? '',
      for (final p in programs) ...[
        p.title,
        p.coach,
        p.about,
        for (final e in p.exercises) '${e.name} ${e.target} ${e.muscle}',
      ],
      ForgeStore.athlete,
    ].join(' ');
    for (final word in banned) {
      expect(texts.contains(word), isFalse, reason: word);
    }
  });

  testWidgets('rings show the morning totals and goal chips re-deal', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    expect(_text(tester, 'forge-move-value'), '566');
    expect(_text(tester, 'forge-train-value'), '27');
    expect(_text(tester, 'forge-steps-value'), '9,650');
    expect(_text(tester, 'forge-streak'), '11');
    expect(find.text('4 plans'), findsOneWidget);
    expect(_key('forge-program-iron'), findsOneWidget);

    await tester.tap(_key('forge-chip-burn'));
    await tester.pumpAndSettle();
    expect(find.text('4 plans'), findsOneWidget);
    expect(_key('forge-program-engine'), findsOneWidget);
    expect(_key('forge-program-iron'), findsNothing);

    await tester.drag(
      find.byKey(const ValueKey('forge-carousel-burn')),
      const Offset(-300, 0),
    );
    await tester.pumpAndSettle();
    expect(_key('forge-program-explode'), findsOneWidget);
  });

  testWidgets('program page lists the session blocks', (tester) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await _openProgram(tester, 'iron');

    expect(_text(tester, 'forge-program-title'), 'Iron Foundation');
    expect(find.text('5 blocks · 4:55'), findsOneWidget);
    await tester.scrollUntilVisible(
      _key('forge-block-4'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Farmer Carry'), findsOneWidget);

    await tester.tap(_key('forge-program-back'));
    await tester.pumpAndSettle();
    expect(_key('forge-rings-card'), findsOneWidget);
  });

  testWidgets('live session runs, rests, pauses and closes the rings', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await _openProgram(tester, 'iron');
    await tester.tap(_key('forge-start'));
    await _run(tester, const Duration(milliseconds: 600));

    expect(_text(tester, 'forge-phase'), 'GET READY');
    await _run(tester, const Duration(milliseconds: 3200));
    expect(_text(tester, 'forge-phase'), 'WORK');
    expect(_text(tester, 'forge-exercise-name'), 'Back Squat');

    await _run(tester, const Duration(seconds: 10));
    final timer = _text(tester, 'forge-timer');
    expect(timer, anyOf('0:35', '0:36'));
    expect(int.parse(_text(tester, 'forge-bpm')), greaterThan(110));

    // Paused: the clock holds.
    await tester.tap(_key('forge-pause'));
    await _run(tester, const Duration(seconds: 3));
    expect(_text(tester, 'forge-timer'), timer);
    await tester.tap(_key('forge-pause'));
    await _run(tester, const Duration(milliseconds: 300));

    await tester.tap(_key('forge-next'));
    await _run(tester, const Duration(milliseconds: 300));
    expect(_text(tester, 'forge-phase'), 'REST');
    expect(_key('forge-up-next'), findsOneWidget);
    expect(find.text('Romanian Deadlift'), findsOneWidget);
    expect(_text(tester, 'forge-block-label'), 'Block 2 of 5');

    // Drive the rest of the session with "Set done" / "Skip rest".
    for (var i = 0; i < 7; i++) {
      await tester.tap(_key('forge-next'));
      await _run(tester, const Duration(milliseconds: 300));
    }
    expect(find.text('Finish'), findsOneWidget);
    await tester.tap(_key('forge-next'));
    await tester.pumpAndSettle();

    expect(_text(tester, 'forge-complete-title'), 'Rings closed.');
    final r = ForgeStore.history.value.single;
    expect(r.program.id, 'iron');
    expect(r.kcal, greaterThanOrEqualTo(34));
    expect(ForgeStore.today.value.move, greaterThanOrEqualTo(1));
    expect(ForgeStore.today.value.train, greaterThanOrEqualTo(1));
    expect(ForgeStore.today.value.walk, greaterThanOrEqualTo(1));
    expect(ForgeStore.streak.value, 12);
    expect(_key('forge-badge'), findsOneWidget);

    await tester.scrollUntilVisible(
      _key('forge-share'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(_key('forge-share'));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);

    await tester.tap(_key('forge-done'));
    await tester.pumpAndSettle();
    // Home is still scrolled to the carousel; bring the header back.
    await tester.drag(_key('forge-home-scroll'), const Offset(0, 1500));
    await tester.pumpAndSettle();
    expect(_text(tester, 'forge-streak'), '12');
    await tester.scrollUntilVisible(
      _key('forge-latest'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Iron Foundation'), findsWidgets);
  });

  testWidgets('full-motion transitions play', (tester) async {
    await tester.pumpWidget(_app(tester, reduced: false));
    await _run(tester, const Duration(seconds: 2));

    await tester.tap(_key('forge-program-iron'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(FrameExpand), findsOneWidget);
    await _run(tester, const Duration(seconds: 2));
    expect(_key('forge-program-title'), findsOneWidget);

    await tester.tap(_key('forge-start'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(VoltFlood), findsOneWidget);
    await _run(tester, const Duration(milliseconds: 800));
    expect(_text(tester, 'forge-countin'), anyOf('3', '2'));
    await _run(tester, const Duration(seconds: 4));
    expect(_text(tester, 'forge-phase'), 'WORK');

    await tester.tap(_key('forge-next'));
    await _run(tester, const Duration(seconds: 1));
    expect(_text(tester, 'forge-phase'), 'REST');

    await tester.tap(_key('forge-end'));
    await _run(tester, const Duration(seconds: 1));
    expect(_key('forge-program-title'), findsOneWidget);
    await tester.tap(_key('forge-program-back'));
    await _run(tester, const Duration(seconds: 1));
    expect(_key('forge-rings-card'), findsOneWidget);
  });

  testWidgets('compact 360x640 renders every screen without overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(tester, size: const Size(360, 640), home: const ForgeIntro()),
    );
    await tester.pumpAndSettle();
    await tester.tap(_key('forge-begin'));
    await tester.pumpAndSettle();
    await tester.drag(_key('forge-home-scroll'), const Offset(0, -1200));
    await tester.pumpAndSettle();
    await tester.drag(_key('forge-home-scroll'), const Offset(0, 1200));
    await tester.pumpAndSettle();

    await _openProgram(tester, 'pull');
    await tester.drag(_key('forge-program-scroll'), const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.tap(_key('forge-start'));
    await _run(tester, const Duration(milliseconds: 600));
    for (var i = 0; i < 8; i++) {
      await tester.tap(_key('forge-next'));
      await _run(tester, const Duration(milliseconds: 300));
    }
    await tester.pumpAndSettle();
    expect(_key('forge-complete-title'), findsOneWidget);
    await tester.drag(_key('forge-complete-scroll'), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
