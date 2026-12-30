import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_food_ui/Beauty%20Products/beauty_widgets.dart';
import 'package:simple_food_ui/Beauty%20Products/product_model.dart';
import 'package:simple_food_ui/Beauty%20Products/product_screen.dart';
import 'package:simple_food_ui/Beauty%20Products/beauty_style.dart';

Widget _app(WidgetTester tester, {Size size = const Size(393, 852)}) {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  return const MaterialApp(builder: _reducedMotion, home: SkinProductScreen());
}

/// Applies reduced motion app-wide so sheets and routes see it too.
Widget _reducedMotion(BuildContext context, Widget? child) => MediaQuery(
  data: MediaQuery.of(context).copyWith(disableAnimations: true),
  child: child!,
);

/// Text of the widget with [key], or of the Text inside it (RollingNumber).
String _text(WidgetTester tester, String key) {
  final f = find.byKey(ValueKey(key));
  final w = tester.widget(f);
  if (w is Text) return w.data!;
  return tester
      .widget<Text>(find.descendant(of: f, matching: find.byType(Text)))
      .data!;
}

List<String> _visibleCardIds(WidgetTester tester) {
  final cards = find.byWidgetPredicate(
    (w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('beauty-card-'),
  );
  final entries =
      cards.evaluate().map((e) {
        final id = ((e.widget.key! as ValueKey<String>).value).substring(12);
        final box = e.renderObject! as RenderBox;
        return (id, box.localToGlobal(Offset.zero));
      }).toList()..sort((a, b) {
        final dy = a.$2.dy.compareTo(b.$2.dy);
        return dy != 0 ? dy : a.$2.dx.compareTo(b.$2.dx);
      });
  return [for (final e in entries) e.$1];
}

void main() {
  setUp(BeautyStore.reset);

  testWidgets('catalog opens on normal skin with fictional brands only', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();

    expect(find.text('Normal Skin'), findsOneWidget);
    final normal = beautyProducts
        .where((p) => p.skinTypes.contains(SkinType.normal))
        .length;
    expect(_text(tester, 'beauty-result-count'), '$normal');
    const realBrands = [
      'Indie Lee',
      'Beautycounter',
      'NIVEA',
      'AHAVA',
      'Yon-Ka',
      'Evolve',
      'Fresh Faces',
      'Sojourn',
      'Pare',
    ];
    for (final p in beautyProducts) {
      for (final b in realBrands) {
        expect('${p.brand} ${p.name}'.contains(b), isFalse, reason: b);
      }
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('skin chips and search filter the grid', (tester) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('beauty-skin-oily')));
    await tester.pumpAndSettle();
    expect(find.text('Oily Skin'), findsOneWidget);
    expect(find.byKey(const ValueKey('beauty-card-refiner')), findsOneWidget);
    expect(find.byKey(const ValueKey('beauty-card-night')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('beauty-skin-all')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('beauty-search')), 'seru');
    await tester.pumpAndSettle();
    expect(_text(tester, 'beauty-result-count'), '1');
    expect(
      find.byKey(const ValueKey('beauty-card-hyaluronic')),
      findsOneWidget,
    );

    await tester.enterText(find.byKey(const ValueKey('beauty-search')), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No matches yet'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('beauty-search-clear')));
    await tester.pumpAndSettle();
    expect(_text(tester, 'beauty-result-count'), '${beautyProducts.length}');
  });

  testWidgets('sorting by price reorders the grid', (tester) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('beauty-sort')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('beauty-sort-priceLow')));
    await tester.pumpAndSettle();
    expect(_visibleCardIds(tester).first, 'pearl');

    await tester.tap(find.byKey(const ValueKey('beauty-sort')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('beauty-sort-priceHigh')));
    await tester.pumpAndSettle();
    expect(_visibleCardIds(tester).first, 'phyto');
  });

  testWidgets('quick add, bag sheet and checkout', (tester) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('beauty-quick-add-hyaluronic')));
    await tester.pump();
    expect(_text(tester, 'beauty-bag-count'), '1');
    await tester.pumpAndSettle(const Duration(seconds: 2));

    await tester.tap(find.byKey(const ValueKey('beauty-bag')));
    await tester.pumpAndSettle();
    expect(find.text('Your Bag'), findsOneWidget);
    expect(_text(tester, 'beauty-subtotal'), '\$34.00');

    await tester.tap(find.byKey(const ValueKey('beauty-qty-plus')).last);
    await tester.pumpAndSettle();
    expect(_text(tester, 'beauty-subtotal'), '\$68.00');

    await tester.tap(find.byKey(const ValueKey('beauty-checkout')));
    await tester.pumpAndSettle();
    expect(find.text('Your Bag'), findsNothing);
    expect(BeautyStore.bagCount, 0);
    expect(find.textContaining('Order placed'), findsOneWidget);
  });

  testWidgets('detail: size changes price, quantity, add to bag', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('beauty-card-nutrition')));
    await tester.pumpAndSettle();
    expect(_text(tester, 'beauty-detail-name'), 'Daily Skin Nutrition');
    expect(_text(tester, 'beauty-detail-price'), '\$38.00');
    expect(find.text('Great match'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('beauty-size-1')));
    await tester.pumpAndSettle();
    expect(_text(tester, 'beauty-detail-price'), '\$58.90');

    await tester.tap(find.byKey(const ValueKey('beauty-qty-plus')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('beauty-add-to-bag')));
    await tester.pump();
    expect(find.text('Added to Bag'), findsOneWidget);
    expect(BeautyStore.bagCount, 2);
    expect(BeautyStore.subtotal, closeTo(117.8, 0.001));
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('beauty-detail-back')));
    await tester.pumpAndSettle();
    expect(find.text('Normal Skin'), findsOneWidget);
  });

  testWidgets('wishlist heart feeds the profile counter', (tester) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('beauty-wish-nutrition')));
    await tester.pumpAndSettle();
    expect(BeautyStore.wishlist.value, contains('nutrition'));

    await tester.tap(find.byKey(const ValueKey('beauty-profile-banner')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('beauty-profile-name')), findsOneWidget);
    expect(find.text('Wishlist'), findsOneWidget);
    expect(find.text('1'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  Future<void> answer(WidgetTester tester, List<int> options) async {
    for (final o in options) {
      await tester.tap(find.byKey(ValueKey('quiz-option-$o')));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('skin quiz from the catalog reshapes the catalog', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('beauty-quiz-prompt')));
    await tester.pumpAndSettle();
    expect(_text(tester, 'quiz-question'), contains('after cleansing'));

    // Back steps to the previous question and keeps the answer.
    await answer(tester, [1]);
    expect(_text(tester, 'quiz-question'), contains('shine'));
    await tester.tap(find.byKey(const ValueKey('quiz-back')));
    await tester.pumpAndSettle();
    expect(_text(tester, 'quiz-question'), contains('after cleansing'));

    // Shiny all over → everywhere by midday → rarely reacts = oily.
    await answer(tester, [1, 2, 3]);
    expect(_text(tester, 'quiz-result'), 'Oily Skin');
    expect(BeautyStore.mySkin, SkinType.oily);
    expect(find.text('Top picks for you'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('quiz-shop')));
    await tester.pumpAndSettle();
    expect(find.text('Oily Skin'), findsOneWidget);
    expect(find.byKey(const ValueKey('beauty-card-refiner')), findsOneWidget);
    expect(find.byKey(const ValueKey('beauty-card-night')), findsNothing);
    expect(find.textContaining('Oily skin ·'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('quiz from the profile: sensitive wins and returns to shop', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('beauty-profile-banner')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('beauty-menu-2')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('beauty-menu-2')));
    await tester.pumpAndSettle();

    // Comfortable, now and then, but often red → sensitive.
    await answer(tester, [3, 3, 0]);
    expect(_text(tester, 'quiz-result'), 'Sensitive Skin');

    await tester.tap(find.byKey(const ValueKey('quiz-retake')));
    await tester.pumpAndSettle();
    expect(_text(tester, 'quiz-question'), contains('after cleansing'));
    await answer(tester, [0, 0, 3]);
    expect(_text(tester, 'quiz-result'), 'Dry Skin');

    await tester.tap(find.byKey(const ValueKey('quiz-shop')));
    await tester.pumpAndSettle();
    // Back on the catalog, filtered for the new skin type.
    expect(find.text('Dry Skin'), findsOneWidget);
    expect(find.byKey(const ValueKey('beauty-profile-banner')), findsOneWidget);
  });

  testWidgets('products carry the light sweep and the detail tilts', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    expect(find.byType(BeautySheen), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('beauty-card-nutrition')));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const ValueKey('beauty-detail-tilt')),
      const Offset(120, 30),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits a compact 360x640 phone on every screen', (tester) async {
    await tester.pumpWidget(_app(tester, size: const Size(360, 640)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('beauty-card-nutrition')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const ValueKey('beauty-detail-back')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('beauty-profile-banner')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(QuantityStepper), findsNothing);
  });
}
