import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:simple_food_ui/fitness%20app/forge_intro.dart';
import 'package:simple_food_ui/fitness%20app/forge_model.dart';

/// Scripted walkthrough of the FORGE fitness app for recording a reel.
///
/// Run on a device/simulator while screen recording:
///   `flutter test integration_test/fitness_reel_showcase_test.dart -d DEVICE_ID`
///
/// Story beats (~55s):
///   1. Intro — gym photos push in and dissolve, headline rises, pick a goal.
///   2. Today — rings sweep and count up, weekly bars grow.
///   3. Programs — goal chips re-deal the carousel; swipe for parallax.
///   4. Frame expand — a program card opens out into its detail page.
///   5. Volt flood — Start bursts into the live session; 3-2-1, GO.
///   6. Live — timer ring and heart rate climb; rest washes the screen blue
///      with an up-next card; blocks roll by.
///   7. Complete — rings close with sparks, the badge stamps, stats count up.
///   8. Home — the rings and streak have moved; latest session is logged.
///
/// Each beat prints `REEL <name>` so a recorder can cut on markers.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('plays the fitness reel flow', (tester) async {
    ForgeStore.reset();
    await tester.pumpWidget(
      const MaterialApp(debugShowCheckedModeBanner: false, home: ForgeIntro()),
    );
    await _beat(tester, 'intro-1', 0.6);
    await _beat(tester, 'intro-2', 3.5);
    await _beat(tester, 'intro-slide-2', 1.5);
    await _tap(tester, const ValueKey('forge-goal-burn'));
    await _beat(tester, 'intro-goal', 1);
    await _tap(tester, const ValueKey('forge-goal-muscle'));
    await _hold(tester, 0.8);

    await _tap(tester, const ValueKey('forge-begin'));
    await _hold(tester, 0.5);
    await _beat(tester, 'home-mid', 0);
    await _beat(tester, 'home', 3);

    await tester.drag(
      find.byKey(const ValueKey('forge-home-scroll')),
      const Offset(0, -340),
    );
    await _hold(tester, 1.5);
    await _beat(tester, 'programs', 1);
    await _tap(tester, const ValueKey('forge-chip-burn'));
    await _hold(tester, 0.4);
    await _beat(tester, 'chips-deal', 1.5);
    await tester.drag(
      find.byKey(const ValueKey('forge-carousel-burn')),
      const Offset(-160, 0),
    );
    await tester.pump();
    await _beat(tester, 'parallax', 1.5);
    await _tap(tester, const ValueKey('forge-chip-muscle'));
    await _hold(tester, 1.8);

    await _tap(tester, const ValueKey('forge-program-iron'));
    await _hold(tester, 0.25);
    await _beat(tester, 'frame-1', 0);
    await _hold(tester, 0.15);
    await _beat(tester, 'frame-2', 0);
    await _beat(tester, 'program', 2);
    await tester.drag(
      find.byKey(const ValueKey('forge-program-scroll')),
      const Offset(0, -420),
    );
    await _hold(tester, 1);
    await _beat(tester, 'program-scrolled', 1.2);

    await _tap(tester, const ValueKey('forge-start'));
    await _hold(tester, 0.3);
    await _beat(tester, 'flood-1', 0);
    await _hold(tester, 0.25);
    await _beat(tester, 'flood-2', 0);
    await _hold(tester, 0.5);
    await _beat(tester, 'countin', 2.6);
    await _beat(tester, 'go', 4);
    await _beat(tester, 'work', 3);
    await _tap(tester, const ValueKey('forge-next'));
    await _hold(tester, 0.3);
    await _beat(tester, 'rest-wash', 0);
    await _beat(tester, 'rest', 3);
    await _tap(tester, const ValueKey('forge-next'));
    await _beat(tester, 'work-2', 3.5);
    for (var i = 0; i < 6; i++) {
      await _tap(tester, const ValueKey('forge-next'));
      await _hold(tester, 1);
    }
    await _beat(tester, 'last-block', 2);
    await _tap(tester, const ValueKey('forge-next'));
    await _hold(tester, 0.6);
    await _beat(tester, 'complete-rings', 0.6);
    await _beat(tester, 'complete-sparks', 1);
    await _beat(tester, 'complete', 2.5);
    await tester.drag(
      find.byKey(const ValueKey('forge-complete-scroll')),
      const Offset(0, -500),
    );
    await _hold(tester, 1);
    await _tap(tester, const ValueKey('forge-share'));
    await _beat(tester, 'share', 1.5);
    await _tap(tester, const ValueKey('forge-done'));
    await _hold(tester, 1);
    await tester.drag(
      find.byKey(const ValueKey('forge-home-scroll')),
      const Offset(0, 800),
    );
    await _hold(tester, 1);
    await _beat(tester, 'home-after', 2.5);
  });
}

Future<void> _tap(WidgetTester tester, Key key) async {
  await tester.tap(find.byKey(key));
  await tester.pump();
}

Future<void> _beat(WidgetTester tester, String name, double holdAfter) async {
  debugPrint('REEL $name');
  await _hold(tester, 0.15);
  await _hold(tester, holdAfter);
}

Future<void> _hold(WidgetTester tester, double seconds) async {
  await tester.runAsync(
    () => Future<void>.delayed(
      Duration(milliseconds: (seconds * 1000).round()),
    ),
  );
  await tester.pump();
}
