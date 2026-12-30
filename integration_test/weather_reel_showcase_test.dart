import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:simple_food_ui/Weater%20App/UI/weather_ui.dart';

/// Scripted walkthrough of the Weather app for recording an Instagram reel.
///
/// Run on a device/simulator while screen recording:
///   `flutter test integration_test/weather_reel_showcase_test.dart -d DEVICE_ID`
///
/// Story beats (~40s):
///   1. Intro — starfield, orbit rings, headline rises line by line.
///   2. Get Started — artwork flies (Hero) into the forecast card.
///   3. Scrub the day — sky shifts from blue to rain to a stormy night.
///   4. Scroll — chart marker glides, daylight arc swaps sun for moon.
///   5. Tomorrow / Next 7 Days — directional tab swap, range bars grow.
///   6. Refresh — icon spins and the chart redraws.
///
/// The ambient sky loops forever, so the script waits on wall-clock time
/// instead of `pumpAndSettle`.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // Render every frame (not just pumped ones) so the recording is smooth.
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('plays the weather app reel flow', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(debugShowCheckedModeBanner: false, home: WeatherUI()),
    );
    // Beat 1 — intro.
    await _hold(tester, 4);

    // Beat 2 — hero flight into the forecast.
    await _tap(tester, const ValueKey('weather-get-started'), hold: 4);

    // Beat 3 — scrub through the day.
    await _tap(tester, const ValueKey('weather-hour-2'), hold: 2);
    await _tap(tester, const ValueKey('weather-hour-4'), hold: 3);
    await _tap(tester, const ValueKey('weather-hour-6'), hold: 4);

    // Beat 4 — scroll down to the chart and daylight card, then back.
    await tester.fling(
      find.byKey(const ValueKey('weather-current-temp')),
      const Offset(0, -320),
      900,
    );
    await _hold(tester, 3);
    await tester.fling(
      find.byType(Scrollable).first,
      const Offset(0, 320),
      900,
    );
    await _hold(tester, 1);

    // Beat 5 — tabs.
    await _tap(tester, const ValueKey('weather-tab-1'), hold: 3);
    await _tap(tester, const ValueKey('weather-tab-2'), hold: 4);
    await _tap(tester, const ValueKey('weather-tab-0'), hold: 2);

    // Beat 6 — refresh.
    await _tap(tester, const ValueKey('weather-refresh'), hold: 3);
  });
}

Future<void> _tap(WidgetTester tester, Key key, {required int hold}) async {
  await tester.tap(find.byKey(key));
  await tester.pump();
  await _hold(tester, hold);
}

Future<void> _hold(WidgetTester tester, int seconds) async {
  await tester.runAsync(() => Future<void>.delayed(Duration(seconds: seconds)));
  await tester.pump();
}
