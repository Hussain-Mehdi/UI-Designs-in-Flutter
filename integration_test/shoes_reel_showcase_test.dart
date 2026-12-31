import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:simple_food_ui/shoes_App/shoes_dashboard.dart';
import 'package:simple_food_ui/shoes_App/shoes_model.dart';

/// Scripted walkthrough of the shoe collection for recording a reel.
///
/// Run on a device/simulator while screen recording:
///   `flutter test integration_test/shoes_reel_showcase_test.dart -d DEVICE_ID`
///
/// Story beats (~45s):
///   1. Collection: the title rises, the filter button rolls in, rows slide
///      in one by one and each shoe swings level.
///   2. Rows: swipe a card aside to reveal the heart and cart panels; the
///      heart bursts, the cart drops a pair in and the header badge pops.
///   3. Tabs: the underline springs between categories and the list re-deals.
///   4. Expand: the tapped row's white card grows into the detail page, its
///      corners straightening as the list dims; the shoe drops in and floats.
///      Back shrinks the page into the same row.
///   5. Related items: the hero shoe slides out as the picked one rolls in.
///   6. Cart: add the pair, open the cart, bump the quantity, check out.
///
/// Each beat prints `REEL <name>` so a recorder can cut on markers.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('plays the shoes reel flow', (tester) async {
    ShoeStore.reset();
    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ShoesDashboard(),
      ),
    );
    await _hold(tester, 0.45);
    await _beat(tester, 'enter', 0);
    await _beat(tester, 'collection', 2.2);

    await _swipe(tester, 'pulse', -130);
    await _beat(tester, 'reveal', 0.8);
    await _tap(tester, const ValueKey('shoe-like-pulse'));
    await _hold(tester, 0.15);
    await _beat(tester, 'like', 0.6);
    await _tap(tester, const ValueKey('shoe-cart-pulse'));
    await _hold(tester, 0.3);
    await _beat(tester, 'cart', 1.4);

    await _swipe(tester, 'cosmic', -130);
    await _hold(tester, 0.9);
    await _tap(tester, const ValueKey('shoe-cart-cosmic'));
    await _hold(tester, 1.6);

    await _tap(tester, const ValueKey('shoe-tab-running'));
    await _hold(tester, 0.3);
    await _beat(tester, 'tab-running', 1.4);
    await _tap(tester, const ValueKey('shoe-tab-casual'));
    await _hold(tester, 1.6);
    await _beat(tester, 'tab-casual', 0.2);
    await _tap(tester, const ValueKey('shoe-tab-athletic'));
    await _hold(tester, 1.6);

    await _tap(tester, const ValueKey('shoe-row-pulse'));
    await _hold(tester, 0.2);
    await _beat(tester, 'expand', 0);
    await _hold(tester, 0.15);
    await _beat(tester, 'expanded', 0);
    await _hold(tester, 0.2);
    await _beat(tester, 'drop', 0);
    await _beat(tester, 'detail', 1.8);

    await _tap(tester, const ValueKey('shoe-related-summit'));
    await _hold(tester, 0.25);
    await _beat(tester, 'swap', 0);
    await _beat(tester, 'summit', 1.4);
    await _tap(tester, const ValueKey('shoe-related-cosmic'));
    await _hold(tester, 1.6);
    await _tap(tester, const ValueKey('shoe-detail-like'));
    await _hold(tester, 0.8);
    await _tap(tester, const ValueKey('shoe-detail-add'));
    await _hold(tester, 0.3);
    await _beat(tester, 'added', 1.2);

    await _tap(tester, const ValueKey('shoe-cart-button'));
    await _hold(tester, 0.5);
    await _beat(tester, 'sheet', 1.2);
    await _tap(tester, const ValueKey('shoe-qty-plus-pulse'));
    await _hold(tester, 1);
    await _tap(tester, const ValueKey('shoe-checkout'));
    await _hold(tester, 0.4);
    await _beat(tester, 'placed', 1.6);
    await _tap(tester, const ValueKey('shoe-order-done'));
    await _hold(tester, 0.8);

    await _tap(tester, const ValueKey('shoe-detail-back'));
    await _hold(tester, 0.2);
    await _beat(tester, 'collapse', 0);
    await _beat(tester, 'end', 1.8);
  });
}

/// Drags a row's card sideways like a finger would.
Future<void> _swipe(WidgetTester tester, String id, double dx) async {
  await tester.timedDrag(
    find.byKey(ValueKey('shoe-row-$id')),
    Offset(dx, 0),
    const Duration(milliseconds: 380),
  );
  await tester.pump();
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
    () =>
        Future<void>.delayed(Duration(milliseconds: (seconds * 1000).round())),
  );
  await tester.pump();
}
