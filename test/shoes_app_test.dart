import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_food_ui/shoes_App/shoes_dashboard.dart';
import 'package:simple_food_ui/shoes_App/shoes_detail.dart';
import 'package:simple_food_ui/shoes_App/shoes_model.dart';
import 'package:simple_food_ui/shoes_App/shoes_filter.dart';
import 'package:simple_food_ui/shoes_App/shoes_transitions.dart';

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
    home: const ShoesDashboard(),
  );
}

/// Applies reduced motion app-wide so routes and sheets see it too.
Widget _reducedMotion(BuildContext context, Widget? child) => MediaQuery(
  data: MediaQuery.of(context).copyWith(disableAnimations: true),
  child: child!,
);

Finder _key(String k) => find.byKey(ValueKey(k));

String _text(WidgetTester tester, String key) =>
    tester.widget<Text>(_key(key)).data!;

/// The detail shoe floats forever, so step time in frame-sized slices when
/// motion is on.
Future<void> _run(WidgetTester tester, Duration d) async {
  final frames = d.inMilliseconds ~/ 50;
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _swipe(WidgetTester tester, String id) async {
  await tester.timedDrag(
    _key('shoe-row-$id'),
    const Offset(-140, 0),
    const Duration(milliseconds: 300),
  );
  await tester.pumpAndSettle();
}

/// Taps the strip of the swung-aside page still visible at the right.
Future<void> _tapSwungPage(WidgetTester tester) async {
  final size = tester.view.physicalSize / tester.view.devicePixelRatio;
  expect(_key('shoe-menu-scrim'), findsOneWidget);
  await tester.tapAt(Offset(size.width * 0.86, size.height * 0.5));
}

double _cardWidth(WidgetTester tester, String id) =>
    tester.getSize(_key('shoe-row-$id')).width;

void main() {
  setUp(ShoeStore.reset);

  testWidgets('collection keeps the original layout, fictional names only', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    expect(find.text('Best of'), findsOneWidget);
    expect(find.text('Shoe Collection'), findsOneWidget);
    for (final label in ['Athletic', 'Casual', 'Running', 'Sneakers']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('Pulse'), findsOneWidget);
    expect(find.text('125.00'), findsOneWidget);

    final words = tester
        .widgetList<Text>(find.byType(Text, skipOffstage: false))
        .map((t) => t.data ?? '')
        .join(' ')
        .split(RegExp(r'[^A-Za-z]+'))
        .toSet();
    for (final w in [
      'Nike',
      'Kyrie',
      'Zoom',
      'Jordan',
      'Adidas',
      'Hyperre',
      'Bowerman',
      'Oregon',
      'Pakistan',
    ]) {
      expect(words.contains(w), isFalse, reason: w);
    }
  });

  testWidgets('swiping a row reveals heart and cart panels', (tester) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    final closed = _cardWidth(tester, 'pulse');

    await _swipe(tester, 'pulse');
    expect(_cardWidth(tester, 'pulse'), closed - 100);

    await tester.tap(_key('shoe-like-pulse'));
    await tester.pumpAndSettle();
    expect(ShoeStore.liked.value, contains('pulse'));

    await tester.tap(_key('shoe-cart-pulse'));
    await tester.pumpAndSettle();
    expect(ShoeStore.count, 1);
    expect(_text(tester, 'shoe-cart-count'), '1');
    // Adding closes the row again.
    expect(_cardWidth(tester, 'pulse'), closed);

    // Only one row is open at a time; tapping an open row closes it.
    await _swipe(tester, 'pulse');
    await _swipe(tester, 'cosmic');
    expect(_cardWidth(tester, 'pulse'), closed);
    expect(_cardWidth(tester, 'cosmic'), closed - 100);
    await tester.tap(_key('shoe-row-cosmic'));
    await tester.pumpAndSettle();
    expect(_cardWidth(tester, 'cosmic'), closed);
    expect(find.byType(ShoesDetail), findsNothing);
  });

  testWidgets('tabs filter the collection', (tester) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await tester.tap(_key('shoe-tab-casual'));
    await tester.pumpAndSettle();
    expect(_key('shoe-row-summit'), findsOneWidget);
    expect(_key('shoe-row-pulse'), findsNothing);
    await tester.tap(_key('shoe-tab-running'));
    await tester.pumpAndSettle();
    expect(_key('shoe-row-blaze'), findsOneWidget);
    expect(_key('shoe-row-summit'), findsNothing);
  });

  testWidgets('detail swaps related items and adds to the cart', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await tester.tap(_key('shoe-row-pulse'));
    await tester.pumpAndSettle();
    expect(find.byType(ShoesDetail), findsOneWidget);
    expect(_text(tester, 'shoe-detail-title'), startsWith('PULSE RUN 2'));
    expect(_text(tester, 'shoe-detail-price'), r'$125.00');
    expect(_key('shoe-related-pulse'), findsNothing);

    await tester.tap(_key('shoe-related-summit'));
    await tester.pumpAndSettle();
    expect(_text(tester, 'shoe-detail-title'), startsWith('SUMMIT COURT HI'));
    expect(_text(tester, 'shoe-detail-price'), r'$120.00');
    expect(_key('shoe-related-pulse'), findsOneWidget);

    await tester.tap(_key('shoe-detail-like'));
    await tester.pumpAndSettle();
    expect(ShoeStore.liked.value, contains('summit'));

    await tester.tap(_key('shoe-detail-add'));
    await tester.pump();
    expect(find.text('Added'), findsOneWidget);
    expect(ShoeStore.count, 1);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Add to cart'), findsOneWidget);

    await tester.tap(_key('shoe-detail-back'));
    await tester.pumpAndSettle();
    expect(find.byType(ShoesDashboard), findsOneWidget);
  });

  testWidgets('cart sheet totals and checkout', (tester) async {
    ShoeStore.add('pulse');
    ShoeStore.add('cosmic');
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await tester.tap(_key('shoe-cart-button'));
    await tester.pumpAndSettle();
    expect(_text(tester, 'shoe-cart-total'), r'$310.00');

    await tester.tap(_key('shoe-qty-plus-pulse'));
    await tester.pumpAndSettle();
    expect(_text(tester, 'shoe-cart-total'), r'$435.00');
    await tester.tap(_key('shoe-qty-minus-cosmic'));
    await tester.pumpAndSettle();
    expect(_text(tester, 'shoe-cart-total'), r'$250.00');

    await tester.tap(_key('shoe-checkout'));
    await tester.pumpAndSettle();
    expect(_key('shoe-order-placed'), findsOneWidget);
    expect(ShoeStore.count, 0);
    await tester.tap(_key('shoe-order-done'));
    await tester.pumpAndSettle();
    expect(_key('shoe-sheet'), findsNothing);
  });

  testWidgets('search finds pairs by style and opens the detail', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await tester.tap(_key('shoe-search'));
    await tester.pumpAndSettle();
    expect(_key('shoe-search-field'), findsOneWidget);
    expect(_key('shoe-result-pulse'), findsOneWidget);

    await tester.enterText(_key('shoe-search-field'), 'knit');
    await tester.pumpAndSettle();
    expect(_key('shoe-result-drift'), findsOneWidget);
    expect(_key('shoe-result-dune'), findsOneWidget);
    expect(_key('shoe-result-pulse'), findsNothing);
    expect(find.text('2 results'), findsOneWidget);

    await tester.tap(_key('shoe-search-chip-running'));
    await tester.pumpAndSettle();
    for (final id in ['pulse', 'nova', 'blaze']) {
      expect(_key('shoe-result-$id'), findsOneWidget);
    }

    await tester.enterText(_key('shoe-search-field'), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No pairs match “zzz”'), findsOneWidget);
    await tester.tap(_key('shoe-search-clear'));
    await tester.pumpAndSettle();
    expect(find.text('All pairs'), findsOneWidget);

    await tester.enterText(_key('shoe-search-field'), 'cosmic');
    await tester.pumpAndSettle();
    await tester.tap(_key('shoe-result-cosmic'));
    await tester.pumpAndSettle();
    expect(_text(tester, 'shoe-detail-title'), startsWith('COSMIC'));

    // The detail page's search works too.
    await tester.tap(_key('shoe-search'));
    await tester.pumpAndSettle();
    expect(_key('shoe-search-field'), findsOneWidget);
    await tester.tap(_key('shoe-search-close'));
    await tester.pumpAndSettle();
    await tester.tap(_key('shoe-detail-back'));
    await tester.pumpAndSettle();
    await tester.tap(_key('shoe-search-close'));
    await tester.pumpAndSettle();
    expect(find.text('Shoe Collection'), findsOneWidget);
  });

  testWidgets('filter sheet sorts, narrows by price and resets', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await tester.tap(_key('shoe-filter'));
    await tester.pumpAndSettle();
    expect(_key('shoe-filter-sheet'), findsOneWidget);
    expect(find.text('Show 4 pairs'), findsOneWidget);

    // Drag the top of the price range all the way down: nothing is left.
    final slider = tester.getRect(_key('shoe-filter-slider'));
    await tester.dragFrom(
      Offset(slider.right - 24, slider.center.dy),
      Offset(-slider.width, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('No pairs in this range'), findsOneWidget);
    await tester.tap(_key('shoe-filter-reset'));
    await tester.pumpAndSettle();
    expect(find.text('Show 4 pairs'), findsOneWidget);

    await tester.tap(_key('shoe-sort-high'));
    await tester.pumpAndSettle();
    await tester.tap(_key('shoe-filter-apply'));
    await tester.pumpAndSettle();
    expect(_key('shoe-filter-sheet'), findsNothing);
    final ys = [
      for (final id in ['cosmic', 'harbor', 'nova', 'pulse'])
        tester.getTopLeft(_key('shoe-row-$id')).dy,
    ];
    expect(ys, orderedEquals([...ys]..sort()));
    expect(
      tester
          .widget<AnimatedScale>(
            find.ancestor(
              of: _key('shoe-filter-dot'),
              matching: find.byType(AnimatedScale),
            ),
          )
          .scale,
      1,
    );

    const cheap = ShoeFilter(price: RangeValues(100, 130));
    expect(cheap.apply(shoes).map((s) => s.id), ['pulse', 'summit']);
    expect(cheap.active, isTrue);
    expect(const ShoeFilter().active, isFalse);
  });

  testWidgets('menu swings the page aside and every item works', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await tester.tap(_key('shoe-menu'));
    await tester.pumpAndSettle();
    expect(find.text('Riley Carter'), findsOneWidget);

    await tester.tap(_key('shoe-menu-cat-running'));
    await tester.pumpAndSettle();
    expect(find.text('Riley Carter'), findsNothing);
    expect(_key('shoe-row-blaze'), findsOneWidget);

    // Tapping the swung page closes the menu.
    await tester.tap(_key('shoe-menu'));
    await tester.pumpAndSettle();
    await _tapSwungPage(tester);
    await tester.pumpAndSettle();
    expect(find.text('Riley Carter'), findsNothing);

    ShoeStore.toggleLike('summit');
    await tester.tap(_key('shoe-menu'));
    await tester.pumpAndSettle();
    await tester.tap(_key('shoe-menu-favorites'));
    await tester.pumpAndSettle();
    expect(find.text('Favorites'), findsOneWidget);
    expect(_key('shoe-result-summit'), findsOneWidget);
    await tester.tap(_key('shoe-fav-like-summit'));
    await tester.pumpAndSettle();
    expect(find.text('No favorites yet'), findsOneWidget);
    await tester.tap(_key('shoe-search-close'));
    await tester.pumpAndSettle();

    await tester.tap(_key('shoe-menu'));
    await tester.pumpAndSettle();
    await tester.tap(_key('shoe-menu-cart'));
    await tester.pumpAndSettle();
    expect(_key('shoe-sheet'), findsOneWidget);
  });

  testWidgets('full motion: entrance, reveal, card expand and swap', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester, reduced: false));
    await _run(tester, const Duration(seconds: 2));
    await tester.timedDrag(
      _key('shoe-row-pulse'),
      const Offset(-140, 0),
      const Duration(milliseconds: 300),
    );
    await _run(tester, const Duration(seconds: 1));
    await tester.tap(_key('shoe-like-pulse'));
    await tester.tap(_key('shoe-cart-pulse'));
    await _run(tester, const Duration(seconds: 2));
    expect(ShoeStore.count, 1);

    await tester.tap(_key('shoe-tab-running'));
    await _run(tester, const Duration(seconds: 2));
    await tester.tap(_key('shoe-tab-athletic'));
    await _run(tester, const Duration(seconds: 2));

    await tester.tap(_key('shoe-row-cosmic'));
    await _run(tester, const Duration(milliseconds: 250));
    expect(find.byType(ExpandReveal), findsOneWidget);
    await _run(tester, const Duration(seconds: 2));
    await tester.tap(_key('shoe-related-drift'));
    await _run(tester, const Duration(seconds: 1));
    expect(_text(tester, 'shoe-detail-title'), startsWith('DRIFT'));
    await tester.tap(_key('shoe-detail-add'));
    await _run(tester, const Duration(seconds: 2));
    await tester.tap(_key('shoe-cart-button'));
    await _run(tester, const Duration(seconds: 1));
    await tester.tap(_key('shoe-checkout'));
    await _run(tester, const Duration(seconds: 2));
    await tester.tap(_key('shoe-order-done'));
    await _run(tester, const Duration(seconds: 1));
    await tester.tap(_key('shoe-detail-back'));
    await _run(tester, const Duration(seconds: 2));
    expect(find.byType(ShoesDetail), findsNothing);

    // Menu swing, filter sheet and the search circle with motion on.
    await tester.tap(_key('shoe-menu'));
    await _run(tester, const Duration(seconds: 1));
    expect(find.text('Riley Carter'), findsOneWidget);
    await _tapSwungPage(tester);
    await _run(tester, const Duration(seconds: 1));
    expect(find.text('Riley Carter'), findsNothing);
    await tester.tap(_key('shoe-filter'));
    await _run(tester, const Duration(seconds: 1));
    await tester.tap(_key('shoe-sort-low'));
    await _run(tester, const Duration(milliseconds: 500));
    await tester.tap(_key('shoe-filter-apply'));
    await _run(tester, const Duration(seconds: 2));
    await tester.tap(_key('shoe-search'));
    await _run(tester, const Duration(seconds: 1));
    await tester.enterText(_key('shoe-search-field'), 'blue');
    await _run(tester, const Duration(seconds: 1));
    expect(_key('shoe-result-pulse'), findsOneWidget);
    await tester.tap(_key('shoe-search-close'));
    await _run(tester, const Duration(seconds: 1));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('compact phone has no overflow', (tester) async {
    await tester.pumpWidget(_app(tester, size: const Size(360, 640)));
    await tester.pumpAndSettle();
    await _swipe(tester, 'pulse');
    await tester.tap(_key('shoe-tab-sneakers'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(_key('shoe-tab-athletic'));
    await tester.pumpAndSettle();
    await tester.tap(_key('shoe-row-pulse'));
    await tester.pumpAndSettle();
    await tester.drag(_key('shoe-detail-scroll'), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(_key('shoe-detail-add'));
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(_key('shoe-cart-button'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('compact phone: menu, filter and search fit', (tester) async {
    await tester.pumpWidget(_app(tester, size: const Size(360, 640)));
    await tester.pumpAndSettle();
    await tester.tap(_key('shoe-menu'));
    await tester.pumpAndSettle();
    await tester.tap(_key('shoe-menu-close'));
    await tester.pumpAndSettle();
    await tester.tap(_key('shoe-filter'));
    await tester.pumpAndSettle();
    await tester.tap(_key('shoe-filter-apply'));
    await tester.pumpAndSettle();
    await tester.tap(_key('shoe-search'));
    await tester.pumpAndSettle();
    await tester.enterText(_key('shoe-search-field'), 'zzz');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
