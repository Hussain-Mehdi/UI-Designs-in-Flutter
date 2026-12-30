import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_food_ui/Drone%20App/drone_dashboard.dart';
import 'package:simple_food_ui/Drone%20App/drone_model.dart';

Widget _app(WidgetTester tester) {
  tester.view.physicalSize = const Size(393 * 3, 852 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  return const MaterialApp(builder: _reducedMotion, home: DroneDashboard());
}

/// Applies reduced motion app-wide so sheets and routes see it too.
Widget _reducedMotion(BuildContext context, Widget? child) => MediaQuery(
  data: MediaQuery.of(context).copyWith(disableAnimations: true),
  child: child!,
);

String _text(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(ValueKey(key))).data!;

void main() {
  setUp(() => droneCartCount.value = 0);

  testWidgets('dashboard shows the store with no real brand names', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();

    expect(find.textContaining(droneStoreBrand), findsOneWidget);
    expect(_text(tester, 'drone-featured-name'), 'Vantage X2');
    for (final brand in ['DJI', 'Mavic', 'Phantom', 'Xiaomi', 'Yuneec']) {
      expect(find.textContaining(brand), findsNothing, reason: brand);
    }
    for (final d in droneList) {
      expect(
        d.description,
        isNot(contains(RegExp('DJI|Mavic|Phantom|Xiaomi|FIMI|Yuneec'))),
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('category tabs swap the featured drone', (tester) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('drone-category-2')));
    await tester.pumpAndSettle();
    expect(_text(tester, 'drone-featured-name'), 'Titan Agro');

    await tester.tap(find.byKey(const ValueKey('drone-category-3')));
    await tester.pumpAndSettle();
    expect(_text(tester, 'drone-featured-name'), 'Swift VTOL');
  });

  testWidgets('grid card opens its own detail and adds to cart', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('drone-card-1')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_text(tester, 'drone-detail-name'), 'Arc Air');
    expect(_text(tester, 'drone-detail-price'), '\$799');
    expect(find.text('34 min'), findsOneWidget);
    expect(find.text('8 km'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('drone-add-to-cart')));
    await tester.pump();
    expect(find.text('Added'), findsOneWidget);
    expect(_text(tester, 'drone-cart-count'), '1');
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('Add to Cart'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('drone-read-more')));
    await tester.pumpAndSettle();
    expect(find.text('Show less'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('drone-back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('drone-featured')), findsOneWidget);
    expect(_text(tester, 'drone-cart-count'), '1');
  });

  testWidgets('featured drone opens detail and the zoom viewer', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('drone-featured-open')));
    await tester.pumpAndSettle();
    expect(_text(tester, 'drone-detail-price'), '\$3,299');

    await tester.tap(find.byKey(const ValueKey('drone-detail-image')));
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('drone-viewer-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('drone-detail-name')), findsOneWidget);
  });

  testWidgets('spec tiles open the part inspector and switch parts', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drone-card-1')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('drone-spec-gimbal')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drone-spec-gimbal')));
    await tester.pumpAndSettle();
    expect(find.text('Inside the Arc Air'), findsOneWidget);
    expect(_text(tester, 'drone-part-title'), '3-Axis Gimbal');
    expect(_text(tester, 'drone-part-value'), '4K 60fps');
    expect(find.byKey(const ValueKey('drone-part-label')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('drone-part-battery')));
    await tester.pumpAndSettle();
    expect(_text(tester, 'drone-part-title'), 'Intelligent Battery');
    expect(_text(tester, 'drone-part-value'), '34 min');

    await tester.tap(find.byKey(const ValueKey('drone-part-antenna')));
    await tester.pumpAndSettle();
    expect(_text(tester, 'drone-part-value'), '8 km');
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('drone-parts-close')));
    await tester.pumpAndSettle();
    expect(find.text('Inside the Arc Air'), findsNothing);
  });

  test('every drone maps all four parts inside its image', () {
    for (final d in droneList) {
      for (final part in DronePart.values) {
        final p = d.parts[part];
        expect(p, isNotNull, reason: '${d.name} ${part.name}');
        expect(p!.dx, inInclusiveRange(0, 1));
        expect(p.dy, inInclusiveRange(0, 1));
      }
    }
  });

  testWidgets('added drone flies into the cart before the badge counts it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393 * 3, 852 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    // Full motion: rotors spin and the hover loops, so step time manually.
    await tester.pumpWidget(const MaterialApp(home: DroneDashboard()));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const ValueKey('drone-card-1')));
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('drone-add-to-cart')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Added'), findsOneWidget);
    expect(droneCartCount.value, 0, reason: 'still in flight');

    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(droneCartCount.value, 1);
    expect(_text(tester, 'drone-cart-count'), '1');
    expect(tester.takeException(), isNull);

    // Let the toast and the "Added" reset timers finish.
    for (var i = 0; i < 50; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('fits a compact 360x640 phone without overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(builder: _reducedMotion, home: DroneDashboard()),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('drone-trending-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drone-card-0')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Flight Time'), findsOneWidget);
  });
}
