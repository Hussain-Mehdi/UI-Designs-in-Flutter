import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:simple_food_ui/car%20app/car_intro.dart';
import 'package:simple_food_ui/car%20app/car_model.dart';

/// Scripted walkthrough of the Halvor car showroom for recording a reel.
///
/// Run on a device/simulator while screen recording:
///   `flutter test integration_test/car_reel_showcase_test.dart -d DEVICE_ID`
///
/// Story beats (~60s):
///   1. Intro — light bar ignites, the flagship drives in and brakes on it,
///      the wordmark tracks in.
///   2. Showroom — sections cascade, light sweeps across the spotlight car.
///   3. Filter — each category drives its top pick onto the spotlight card
///      and re-staggers the lineup.
///   4. Drive-in — a car leaves its card and drives into its detail page.
///   5. Trims — price rolls, gauges sweep; then it reverses home.
///   6. Spotlight — showroom lights switch on over the featured car.
///   7. Booking — date, time, showroom, then the digital key flips in.
///
/// Each beat prints `REEL <name>` so a recorder can cut on markers.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('plays the car showroom reel flow', (tester) async {
    CarStore.reset();
    await tester.pumpWidget(
      const MaterialApp(debugShowCheckedModeBanner: false, home: CarIntro()),
    );
    await _beat(tester, 'intro-1', 1);
    await _beat(tester, 'intro-2', 2);
    await _waitFor(tester, const ValueKey('car-enter'), seconds: 10);
    await _beat(tester, 'intro-ready', 2);

    await _tap(tester, const ValueKey('car-enter'));
    await _beat(tester, 'home-mid', 0);
    await _beat(tester, 'home', 5);

    await _tap(tester, const ValueKey('car-cat-suv'));
    await _hold(tester, 0.35);
    await _beat(tester, 'swap-mid', 0);
    await _beat(tester, 'filter-suv', 2);
    await _tap(tester, const ValueKey('car-cat-electric'));
    await _beat(tester, 'filter-electric', 2);
    await _tap(tester, const ValueKey('car-cat-all'));
    await _hold(tester, 2);

    await tester.drag(
      find.byKey(const ValueKey('car-home-scroll')),
      const Offset(0, -330),
    );
    await _hold(tester, 1);
    await _tap(tester, const ValueKey('car-card-summit'));
    await _beat(tester, 'drive-out', 0);
    await _hold(tester, 0.4);
    await _beat(tester, 'drive-in-1', 0);
    await _hold(tester, 0.3);
    await _beat(tester, 'drive-in-2', 0);
    await _beat(tester, 'detail', 2);
    await _tap(tester, const ValueKey('car-trim-2'));
    await _beat(tester, 'detail-trim', 2);
    await _tap(tester, const ValueKey('car-detail-back'));
    await _beat(tester, 'back-mid', 0);
    await _hold(tester, 1.6);

    await tester.drag(
      find.byKey(const ValueKey('car-home-scroll')),
      const Offset(0, 600),
    );
    await _hold(tester, 1);
    await _tap(tester, const ValueKey('car-featured'));
    await _hold(tester, 0.35);
    await _beat(tester, 'spot-1', 0);
    await _hold(tester, 0.35);
    await _beat(tester, 'spot-2', 0);
    await _hold(tester, 0.4);
    await _beat(tester, 'spot-3', 0);
    await _beat(tester, 'spot-detail', 3);

    await _tap(tester, const ValueKey('car-book'));
    await _beat(tester, 'booking', 2);
    await _tap(tester, const ValueKey('car-day-3'));
    await _tap(tester, const ValueKey('car-time-4'));
    await _tap(tester, const ValueKey('car-showroom-1'));
    await _beat(tester, 'booking-filled', 1);
    await _tap(tester, const ValueKey('car-confirm'));
    await _hold(tester, 0.4);
    await _beat(tester, 'booking-busy', 0);
    await _hold(tester, 1.1);
    await _beat(tester, 'key-flip', 0);
    await _beat(tester, 'key', 3);
    await _tap(tester, const ValueKey('car-done'));
    await _hold(tester, 2);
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

Future<void> _waitFor(
  WidgetTester tester,
  Key key, {
  required int seconds,
}) async {
  for (var i = 0; i < seconds * 4; i++) {
    final box = find.byKey(key);
    if (box.evaluate().isNotEmpty) {
      final opacity = tester.widget<AnimatedOpacity>(
        find.ancestor(of: box, matching: find.byType(AnimatedOpacity)).first,
      );
      if (opacity.opacity == 1) return;
    }
    await _hold(tester, 0.25);
  }
}
