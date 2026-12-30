import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_food_ui/Weater%20App/UI/weather_ui.dart';
import 'package:simple_food_ui/Weater%20App/UI/weather_widgets.dart';

/// Reduced motion stops the looping sky so pumpAndSettle can finish — this
/// also exercises the accessibility path.
Widget _app() => MaterialApp(
  home: const WeatherUI(),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: child!,
  ),
);

void _phone(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _openForecast(WidgetTester tester) async {
  await tester.pumpWidget(_app());
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('weather-get-started')));
  await tester.pumpAndSettle();
}

String _currentTemp(WidgetTester tester) => tester
    .widget<Text>(find.byKey(const ValueKey('weather-current-temp')))
    .data!;

void main() {
  testWidgets('Intro shows the headline and opens the forecast', (
    tester,
  ) async {
    _phone(tester, const Size(393, 852));
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('& Feeds'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('weather-get-started')));
    await tester.pumpAndSettle();

    expect(find.text('Houston'), findsOneWidget);
    expect(find.text('Partly Cloudy'), findsOneWidget);
    expect(_currentTemp(tester), '57');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Selecting an hour re-skins the forecast', (tester) async {
    _phone(tester, const Size(393, 852));
    await _openForecast(tester);

    await tester.tap(find.byKey(const ValueKey('weather-hour-4')));
    await tester.pumpAndSettle();
    expect(find.text('Light Rain'), findsOneWidget);
    expect(_currentTemp(tester), '64');
    expect(find.text('74%'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('weather-hour-6')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('weather-hour-6')));
    await tester.pumpAndSettle();
    expect(find.text('Thunderstorm'), findsOneWidget);
    expect(find.text('After sunset'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tabs switch between hourly and weekly forecasts', (
    tester,
  ) async {
    _phone(tester, const Size(393, 852));
    await _openForecast(tester);

    await tester.tap(find.byKey(const ValueKey('weather-tab-1')));
    await tester.pumpAndSettle();
    expect(find.text('Rain Showers'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('weather-tab-2')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('weather-week')), findsOneWidget);
    expect(find.byType(DayRow), findsNWidgets(7));
    expect(find.text('Sat'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('weather-tab-0')));
    await tester.pumpAndSettle();
    expect(find.byType(TemperatureChart), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Fits a compact phone without overflow', (tester) async {
    _phone(tester, const Size(360, 720));
    await _openForecast(tester);
    await tester.tap(find.byKey(const ValueKey('weather-tab-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('weather-back')));
    await tester.pumpAndSettle();
    expect(find.text('Get Started'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('Sun path parses hour labels', () {
    expect(SunPathCard.hourOf('9 AM'), 9);
    expect(SunPathCard.hourOf('12 PM'), 12);
    expect(SunPathCard.hourOf('11 PM'), 23);
    expect(SunPathCard.hourOf('12 AM'), 0);
  });
}
