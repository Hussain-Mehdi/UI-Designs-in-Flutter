import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:simple_food_ui/money%20management/money_intro.dart';
import 'package:simple_food_ui/money%20management/money_model.dart';

/// Scripted walkthrough of the Kestrel money app for recording a reel.
///
/// Run on a device/simulator while screen recording:
///   `flutter test integration_test/money_reel_showcase_test.dart -d DEVICE_ID`
///
/// Story beats (~60s):
///   1. Intro: the wing logo and wordmark land, 3D icons orbit the
///      illustration, and the headline rises word by word.
///   2. Wallet: net worth counts up under the card deck.
///   3. Shuffle: back cards lift out of the deck and drop in front.
///   4. Flip, freeze and pay: the card turns to its CVV, frost spreads
///      across it, and contactless rings pulse out.
///   5. Ledger roll: the checking statement unrolls from the top.
///   6. Statement: a deposit lands, periods morph the chart, a finger
///      scrubs the line, and the account switcher swaps to savings.
///   7. Insights: the donut sweeps in and budgets fill; a row lifts its slice.
///   8. Goals: coins drop into the jars until the laptop goal is reached.
///
/// Each beat prints `REEL <name>` so a recorder can cut on markers.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('plays the money reel flow', (tester) async {
    MoneyStore.reset();
    await tester.pumpWidget(
      const MaterialApp(debugShowCheckedModeBanner: false, home: MoneyIntro()),
    );
    await _beat(tester, 'intro-1', 0.8);
    await _beat(tester, 'intro-2', 3);

    await _tap(tester, const ValueKey('money-start'));
    await _hold(tester, 0.3);
    await _beat(tester, 'home-in', 0);
    await _beat(tester, 'wallet', 2.2);

    await _peek(tester, 'credit');
    await _hold(tester, 0.3);
    await _beat(tester, 'shuffle-lift', 0);
    await _beat(tester, 'shuffle-credit', 1.6);
    await _peek(tester, 'virtual');
    await _hold(tester, 1.8);
    await _peek(tester, 'debit');
    await _hold(tester, 1.6);

    await _tap(tester, const ValueKey('money-card-flip'));
    await _hold(tester, 0.3);
    await _beat(tester, 'flip-mid', 0);
    await _beat(tester, 'flip-back', 1.6);
    await _tap(tester, const ValueKey('money-card-flip'));
    await _hold(tester, 1);

    await _tap(tester, const ValueKey('money-card-freeze'));
    await _hold(tester, 0.3);
    await _beat(tester, 'freeze-mid', 0);
    await _beat(tester, 'frozen', 1.2);
    await _tap(tester, const ValueKey('money-card-pay'));
    await _hold(tester, 1);
    await _tap(tester, const ValueKey('money-card-freeze'));
    await _hold(tester, 1);
    await _tap(tester, const ValueKey('money-card-pay'));
    await _hold(tester, 0.6);
    await _beat(tester, 'pay', 2.2);

    await tester.drag(
      find.byKey(const ValueKey('money-wallet-scroll')),
      const Offset(0, -460),
    );
    await _hold(tester, 1.2);
    await _beat(tester, 'accounts', 1);

    await _tap(tester, const ValueKey('money-account-checking'));
    await _hold(tester, 0.25);
    await _beat(tester, 'roll-1', 0);
    await _hold(tester, 0.2);
    await _beat(tester, 'roll-2', 0);
    await _beat(tester, 'statement', 2);

    await _tap(tester, const ValueKey('money-act-deposit'));
    await _hold(tester, 0.4);
    await _beat(tester, 'deposit', 1.8);
    await _tap(tester, const ValueKey('money-period-1'));
    await _hold(tester, 0.3);
    await _beat(tester, 'period-week', 1.2);
    await _tap(tester, const ValueKey('money-period-3'));
    await _hold(tester, 0.3);
    await _beat(tester, 'period-year', 1.2);
    await _scrub(tester);
    await _hold(tester, 0.6);
    await _tap(tester, const ValueKey('money-acct-1'));
    await _hold(tester, 0.4);
    await _beat(tester, 'savings', 1.8);
    await tester.drag(
      find.byKey(const ValueKey('money-account-scroll')),
      const Offset(0, -420),
    );
    await _hold(tester, 1);
    await _beat(tester, 'transactions', 1.2);
    await tester.drag(
      find.byKey(const ValueKey('money-account-scroll')),
      const Offset(0, 900),
    );
    await _hold(tester, 0.8);
    await _tap(tester, const ValueKey('money-account-back'));
    await _hold(tester, 1.2);

    await _tap(tester, const ValueKey('money-tab-1'));
    await _hold(tester, 0.5);
    await _beat(tester, 'insights-in', 0);
    await _beat(tester, 'insights', 2);
    await tester.drag(
      find.byKey(const ValueKey('money-insights-scroll')),
      const Offset(0, -300),
    );
    await _hold(tester, 0.9);
    await _tap(tester, const ValueKey('money-budget-dining'));
    await _hold(tester, 0.4);
    await tester.drag(
      find.byKey(const ValueKey('money-insights-scroll')),
      const Offset(0, 300),
    );
    await _hold(tester, 0.8);
    await _beat(tester, 'slice', 1.4);
    await tester.drag(
      find.byKey(const ValueKey('money-insights-scroll')),
      const Offset(0, -1200),
    );
    await _hold(tester, 1);
    await _beat(tester, 'trend', 1.2);

    await _tap(tester, const ValueKey('money-tab-2'));
    await _hold(tester, 0.5);
    await _beat(tester, 'goals-in', 0);
    await _beat(tester, 'goals', 2);
    await _tap(tester, const ValueKey('money-goal-add-laptop'));
    await _hold(tester, 0.45);
    await _beat(tester, 'coin', 1.2);
    await _tap(tester, const ValueKey('money-goal-add-laptop'));
    await _hold(tester, 0.9);
    await _beat(tester, 'reached', 1.8);
    await _tap(tester, const ValueKey('money-goal-add-roadtrip'));
    await _hold(tester, 1.4);
    await _beat(tester, 'end', 2);
  });
}

/// Taps the strip of a card that peeks out above the front card.
Future<void> _peek(WidgetTester tester, String id) async {
  final r = tester.getRect(find.byKey(ValueKey('money-card-$id')));
  await tester.tapAt(Offset(r.center.dx, r.top + 8));
  await tester.pump();
}

/// Drags a finger slowly across the balance chart and lifts it.
Future<void> _scrub(WidgetTester tester) async {
  final r = tester.getRect(find.byKey(const ValueKey('money-chart')));
  final g = await tester.startGesture(Offset(r.left + 30, r.center.dy));
  await _hold(tester, 0.1);
  for (var i = 0; i < 24; i++) {
    await g.moveBy(Offset((r.width - 60) / 24, 0));
    await _hold(tester, 0.05);
    if (i == 14) debugPrint('REEL scrub');
  }
  await _hold(tester, 0.4);
  await g.up();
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
