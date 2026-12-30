import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_food_ui/car%20app/car_dashboard.dart';
import 'package:simple_food_ui/car%20app/car_intro.dart';
import 'package:simple_food_ui/car%20app/car_model.dart';
import 'package:simple_food_ui/car%20app/car_style.dart';
import 'package:simple_food_ui/car%20app/car_transitions.dart';

Widget _app(
  WidgetTester tester, {
  Size size = const Size(393, 852),
  Widget home = const CarDashboard(),
  bool reduced = true,
}) {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  return MaterialApp(builder: reduced ? _reducedMotion : null, home: home);
}

/// Applies reduced motion app-wide so sheets and routes see it too.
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

Future<void> _reveal(WidgetTester tester, String key) async {
  await tester.scrollUntilVisible(
    _key(key),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(CarStore.reset);

  testWidgets('intro enters the showroom with fictional US-only branding', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester, home: const CarIntro()));
    await tester.pumpAndSettle();
    expect(_key('car-intro-wordmark'), findsOneWidget);

    await tester.tap(_key('car-enter'));
    await tester.pumpAndSettle();
    expect(find.text('The lineup'), findsOneWidget);
    expect(find.text('5 models'), findsOneWidget);

    const banned = [
      'Chery',
      'Volkswagen',
      'Rivian',
      'Fortuner',
      'Toyota',
      'Alfa',
      'Tesla',
      'Khronos',
      'Brembo',
      'CarPlay',
      'Pakistan',
      'Stelvio',
      'Touareg',
      'Tiggo',
      '3D',
    ];
    expect(find.text('HALVOR STRADA'), findsOneWidget);
    final texts = [
      for (final t in tester.widgetList<Text>(find.byType(Text)))
        t.data ?? t.textSpan?.toPlainText() ?? '',
      for (final v in lineup) ...[v.name, v.kind, v.about, ...v.features],
      ...CarStore.showrooms,
    ].join(' ');
    for (final word in banned) {
      expect(texts.contains(word), isFalse, reason: word);
    }
  });

  testWidgets('categories filter the lineup and the featured car', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    expect(_text(tester, 'car-featured-name'), 'HALVOR STRADA');

    await tester.tap(_key('car-cat-suv'));
    await tester.pumpAndSettle();
    expect(find.text('5 models'), findsOneWidget);
    expect(_text(tester, 'car-featured-name'), 'HALVOR TERRA');

    await tester.tap(_key('car-cat-electric'));
    await tester.pumpAndSettle();
    expect(find.text('2 models'), findsOneWidget);
    expect(_text(tester, 'car-featured-name'), 'HALVOR SUMMIT EV');

    await tester.dragUntilVisible(
      _key('car-cat-performance'),
      _key('car-categories'),
      const Offset(-120, 0),
    );
    await tester.ensureVisible(_key('car-cat-performance'));
    await tester.pumpAndSettle();
    await tester.tap(_key('car-cat-performance'));
    await tester.pumpAndSettle();
    expect(find.text('1 model'), findsOneWidget);
    expect(_key('car-card-strada'), findsOneWidget);
    expect(_text(tester, 'car-featured-name'), 'HALVOR STRADA');
  });

  testWidgets('detail re-prices by trim and syncs the garage', (tester) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await _reveal(tester, 'car-card-strada');
    await tester.tap(_key('car-card-strada'));
    await tester.pumpAndSettle();

    expect(_text(tester, 'car-detail-name'), 'Strada');
    expect(_text(tester, 'car-price'), r'$49,900');
    expect(find.text('280'), findsOneWidget);

    await tester.tap(_key('car-trim-2'));
    await tester.pumpAndSettle();
    expect(_text(tester, 'car-price'), r'$59,500');
    expect(find.text('Nappa leather · Studio audio'), findsOneWidget);
    expect(find.text('310'), findsOneWidget);

    await tester.tap(_key('car-garage-toggle'));
    await tester.pumpAndSettle();
    expect(CarStore.garage.value, containsAll(['summit', 'strada']));

    await tester.tap(_key('car-detail-back'));
    await tester.pumpAndSettle();
    await tester.drag(_key('car-home-scroll'), const Offset(0, 1200));
    await tester.pumpAndSettle();
    expect(_text(tester, 'car-garage-count'), '2');
  });

  testWidgets('test drive booking ends on a digital key', (tester) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await _reveal(tester, 'car-card-summit');
    await tester.tap(_key('car-card-summit'));
    await tester.pumpAndSettle();

    await tester.tap(_key('car-book'));
    await tester.pumpAndSettle();
    await tester.tap(_key('car-day-3'));
    await tester.tap(_key('car-time-4'));
    await tester.tap(_key('car-showroom-2'));
    await tester.pumpAndSettle();
    await tester.tap(_key('car-confirm'));
    await tester.pumpAndSettle();

    expect(_key('car-success-title'), findsOneWidget);
    final drive = CarStore.drives.value.single;
    expect(drive.vehicle.id, 'summit');
    expect(drive.time, '3:00 PM');
    expect(drive.showroom, contains('Denver'));
    expect(find.text(drive.code), findsOneWidget);

    await tester.tap(_key('car-done'));
    await tester.pumpAndSettle();
    expect(find.text('Test drive saved · ${drive.code}'), findsOneWidget);
  });

  testWidgets('spotlight card opens the pick already parked', (tester) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await tester.tap(_key('car-cat-suv'));
    await tester.pumpAndSettle();
    await tester.tap(_key('car-featured'));
    await tester.pumpAndSettle();

    expect(_text(tester, 'car-detail-name'), 'Terra');
    expect(find.byType(DriveIn), findsNothing);
    await tester.tap(_key('car-detail-back'));
    await tester.pumpAndSettle();
    expect(_key('car-featured'), findsOneWidget);
  });

  testWidgets('full-motion transitions play and settle', (tester) async {
    await tester.pumpWidget(_app(tester, reduced: false));
    await tester.pump(const Duration(seconds: 2));

    await tester.tap(_key('car-featured'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(SpotlightReveal), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(_text(tester, 'car-detail-name'), 'Strada');
    await tester.tap(_key('car-detail-back'));
    await tester.pump(const Duration(seconds: 2));

    // Switching category swaps the spotlight car mid-drive.
    await tester.tap(_key('car-cat-electric'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 380));
    expect(find.byType(CarOnFloor), findsNWidgets(2));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(CarOnFloor), findsOneWidget);
    await tester.tap(_key('car-cat-all'));
    await tester.pump(const Duration(seconds: 1));

    await tester.drag(_key('car-home-scroll'), const Offset(0, -340));
    // Let the bounce settle; a tap during a fling only stops the scroll.
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(_key('car-card-summit'));
    // Car leaves the card (its ticker starts on the first frame), then the
    // detail page drives it in.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 360));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(DriveIn), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(_key('car-detail-name'), findsOneWidget);

    await tester.tap(_key('car-detail-back'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(_key('car-detail-name'), findsNothing);
  });

  testWidgets('compact 360x640 renders every screen without overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(tester, size: const Size(360, 640), home: const CarIntro()),
    );
    await tester.pumpAndSettle();
    await tester.tap(_key('car-enter'));
    await tester.pumpAndSettle();
    await tester.drag(_key('car-home-scroll'), const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.drag(_key('car-home-scroll'), const Offset(0, 900));
    await tester.pumpAndSettle();

    await tester.tap(_key('car-featured'));
    await tester.pumpAndSettle();
    await tester.tap(_key('car-book'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(_key('car-confirm'));
    await tester.pumpAndSettle();
    await tester.tap(_key('car-confirm'));
    await tester.pumpAndSettle();
    await tester.tap(_key('car-done'));
    await tester.pumpAndSettle();
    await tester.tap(_key('car-detail-back'));
    await tester.pumpAndSettle();

    await _reveal(tester, 'car-card-crest');
    await tester.tap(_key('car-card-crest'));
    await tester.pumpAndSettle();
    await tester.drag(_key('car-detail-scroll'), const Offset(0, -800));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
