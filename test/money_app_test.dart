import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_food_ui/money%20management/money_checking.dart';
import 'package:simple_food_ui/money%20management/money_home.dart';
import 'package:simple_food_ui/money%20management/money_intro.dart';
import 'package:simple_food_ui/money%20management/money_model.dart';
import 'package:simple_food_ui/money%20management/money_transitions.dart';

Widget _app(
  WidgetTester tester, {
  Size size = const Size(393, 852),
  Widget home = const MoneyHome(),
  bool reduced = true,
}) {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  return MaterialApp(builder: reduced ? _reducedMotion : null, home: home);
}

/// Applies reduced motion app-wide so routes see it too.
Widget _reducedMotion(BuildContext context, Widget? child) => MediaQuery(
  data: MediaQuery.of(context).copyWith(disableAnimations: true),
  child: child!,
);

Finder _key(String k) => find.byKey(ValueKey(k));

String _text(WidgetTester tester, String key) {
  final w = tester.widget(_key(key));
  if (w is Text) return w.data!;
  return tester
      .widget<Text>(
        find.descendant(of: _key(key), matching: find.byType(Text)).first,
      )
      .data!;
}

/// Jars slosh forever, so step time in frame-sized slices instead of
/// pumpAndSettle when motion is on.
Future<void> _run(WidgetTester tester, Duration d) async {
  final frames = d.inMilliseconds ~/ 50;
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _tapVisible(WidgetTester tester, String key) async {
  await tester.ensureVisible(_key(key));
  await tester.pumpAndSettle();
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

/// Taps the strip of a card that peeks out above the front card.
Future<void> _tapPeek(WidgetTester tester, String id) async {
  final r = tester.getRect(_key('money-card-$id'));
  await tester.tapAt(Offset(r.center.dx, r.top + 8));
}

void main() {
  setUp(MoneyStore.reset);

  testWidgets('intro opens the wallet, US-only fiction', (tester) async {
    await tester.pumpWidget(_app(tester, home: const MoneyIntro()));
    await tester.pumpAndSettle();
    expect(_key('money-wordmark'), findsOneWidget);

    await tester.tap(_key('money-start'));
    await tester.pumpAndSettle();
    expect(find.byType(MoneyHome), findsOneWidget);
    expect(_text(tester, 'money-networth'), r'$14,016.56');

    const banned = [
      'Pakistan',
      'Karachi',
      'Lahore',
      'PKR',
      'Rs',
      'Amazon',
      'Apple',
      'VISA',
      'Visa',
      'Mastercard',
      'Netflix',
      'Spotify',
      'Uber',
      'Starbucks',
    ];
    final texts = <String>[];
    for (var tab = 0; tab < 3; tab++) {
      await tester.tap(_key('money-tab-$tab'));
      await tester.pumpAndSettle();
      texts.addAll(
        tester
            .widgetList<Text>(find.byType(Text, skipOffstage: false))
            .map((t) => t.data ?? t.textSpan?.toPlainText() ?? ''),
      );
    }
    final words = texts.join(' ').split(RegExp(r'[^A-Za-z]+')).toSet();
    for (final word in banned) {
      expect(words.contains(word), isFalse, reason: word);
    }
  });

  testWidgets('card deck shuffles, flips, freezes and pays', (tester) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    expect(find.text('Available in Checking'), findsOneWidget);

    // Pay starts the contactless state, then times out.
    await tester.tap(_key('money-card-pay'));
    await tester.pump();
    expect(find.text('Hold near'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Pay'), findsOneWidget);

    // Freeze frosts the card and blocks payments.
    await tester.tap(_key('money-card-freeze'));
    await tester.pumpAndSettle();
    expect(_key('money-frozen-label'), findsOneWidget);
    expect(find.text('Unfreeze'), findsOneWidget);
    await tester.tap(_key('money-card-pay'));
    await tester.pumpAndSettle();
    expect(find.text('Hold near'), findsNothing);
    await tester.tap(_key('money-card-freeze'));
    await tester.pumpAndSettle();
    expect(_key('money-frozen-label'), findsNothing);

    // The back card peeks above the stack; tapping it brings it forward.
    await _tapPeek(tester, 'virtual');
    await tester.pumpAndSettle();
    expect(find.text('Online spend this month'), findsOneWidget);
    await _tapPeek(tester, 'credit');
    await tester.pumpAndSettle();
    expect(find.text('Credit used'), findsOneWidget);
    expect(find.text(r'$642.18'), findsOneWidget);

    // Details flips the front card to show the CVV.
    await tester.tap(_key('money-card-flip'));
    await tester.pumpAndSettle();
    expect(find.text('Hide'), findsOneWidget);
    expect(_key('money-cvv-credit'), findsOneWidget);
  });

  testWidgets('account statement actions move real balances', (tester) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await _tapVisible(tester, 'money-account-checking');
    expect(find.byType(MoneyAccountPage), findsOneWidget);
    expect(_text(tester, 'money-account-balance'), r'$2,178.74');

    await tester.tap(_key('money-act-deposit'));
    await tester.pumpAndSettle();
    expect(_text(tester, 'money-account-balance'), r'$2,428.74');
    expect(
      find.text('Mobile check deposit', skipOffstage: false),
      findsOneWidget,
    );

    await tester.tap(_key('money-act-transfer'));
    await tester.pumpAndSettle();
    expect(_text(tester, 'money-account-balance'), r'$2,328.74');
    expect(MoneyStore.balance('savings'), 12580);

    // Periods re-filter the statement.
    await tester.tap(_key('money-period-0'));
    await tester.pumpAndSettle();
    final today = MoneyStore.history('checking', Period.day);
    expect(today.every((t) => t.daysAgo == 0), isTrue);
    await tester.tap(_key('money-period-3'));
    await tester.pumpAndSettle();

    // Switching accounts swaps the statement in place.
    await tester.tap(_key('money-acct-1'));
    await tester.pumpAndSettle();
    expect(_text(tester, 'money-account-balance'), r'$12,580.00');

    await tester.tap(_key('money-account-back'));
    await tester.pumpAndSettle();
    expect(_text(tester, 'money-balance-checking'), r'$2,328.74');
  });

  testWidgets('insights budgets highlight their donut slice', (tester) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await tester.tap(_key('money-tab-1'));
    await tester.pumpAndSettle();
    expect(_key('money-donut'), findsOneWidget);
    expect(_text(tester, 'money-donut-label'), 'All spending');

    // Budget rows sit below the donut, so scroll back up to read it.
    Future<void> top() async {
      await tester.drag(find.byType(ListView).first, const Offset(0, 2000));
      await tester.pumpAndSettle();
    }

    await _tapVisible(tester, 'money-budget-groceries');
    await top();
    expect(_text(tester, 'money-donut-label'), 'Groceries');
    await _tapVisible(tester, 'money-budget-groceries');
    await top();
    expect(_text(tester, 'money-donut-label'), 'All spending');
  });

  testWidgets('goal deposits fill the jar until it is reached', (tester) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await tester.tap(_key('money-tab-2'));
    await tester.pumpAndSettle();

    await _tapVisible(tester, 'money-goal-add-laptop');
    expect(_text(tester, 'money-goal-saved-laptop'), r'$1,770');
    await _tapVisible(tester, 'money-goal-add-laptop');
    expect(_key('money-goal-reached-laptop'), findsOneWidget);
    expect(_key('money-goal-add-laptop'), findsNothing);
    expect(MoneyStore.balance('checking'), closeTo(2078.74, 0.001));
  });

  testWidgets('glass tab bar lens can be dragged between tabs', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester, reduced: false));
    await _run(tester, const Duration(seconds: 2));
    final from = tester.getCenter(_key('money-tab-0'));
    final to = tester.getCenter(_key('money-tab-2'));
    final g = await tester.startGesture(from);
    for (var i = 1; i <= 10; i++) {
      await g.moveTo(Offset.lerp(from, to, i / 10)!);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await g.up();
    await _run(tester, const Duration(seconds: 2));
    expect(_key('money-goals-scroll'), findsOneWidget);

    await tester.tap(_key('money-tab-1'));
    await _run(tester, const Duration(seconds: 2));
    expect(_key('money-insights-scroll'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('full motion: intro, shuffle, ledger roll and coin drop', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(tester, home: const MoneyIntro(), reduced: false),
    );
    await _run(tester, const Duration(seconds: 3));
    await tester.tap(_key('money-start'));
    await _run(tester, const Duration(seconds: 2));
    expect(find.byType(MoneyHome), findsOneWidget);

    // The credit card lifts out of the deck and lands in front.
    await _tapPeek(tester, 'credit');
    await _run(tester, const Duration(milliseconds: 400));
    await _run(tester, const Duration(seconds: 1));
    expect(find.text('Credit used'), findsOneWidget);

    // Pay ripples, then times out.
    await tester.tap(_key('money-card-pay'));
    await _run(tester, const Duration(seconds: 3));

    // The statement unrolls from the top.
    await tester.drag(_key('money-wallet-scroll'), const Offset(0, -500));
    await _run(tester, const Duration(seconds: 1));
    await tester.tap(_key('money-account-savings'));
    await _run(tester, const Duration(milliseconds: 250));
    expect(find.byType(LedgerRoll), findsOneWidget);
    await _run(tester, const Duration(seconds: 2));
    await tester.tap(_key('money-act-deposit'));
    await _run(tester, const Duration(seconds: 2));
    await tester.tap(_key('money-period-1'));
    await _run(tester, const Duration(seconds: 1));
    await tester.tap(_key('money-account-back'));
    await _run(tester, const Duration(seconds: 2));
    expect(find.byType(MoneyAccountPage), findsNothing);

    await tester.tap(_key('money-tab-1'));
    await _run(tester, const Duration(seconds: 3));
    await tester.tap(_key('money-tab-2'));
    await _run(tester, const Duration(seconds: 2));
    await tester.tap(_key('money-goal-add-roadtrip'));
    await _run(tester, const Duration(seconds: 2));
    expect(_text(tester, 'money-goal-saved-roadtrip'), r'$1,700');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('compact phone has no overflow anywhere', (tester) async {
    const small = Size(360, 640);
    await tester.pumpWidget(
      _app(tester, size: small, home: const MoneyIntro()),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(_key('money-start'));
    await tester.tap(_key('money-start'));
    await tester.pumpAndSettle();
    await _tapPeek(tester, 'credit');
    await tester.pumpAndSettle();
    await _tapVisible(tester, 'money-account-checking');
    await tester.drag(_key('money-account-scroll'), const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.drag(_key('money-account-scroll'), const Offset(0, 2000));
    await tester.pumpAndSettle();
    await tester.tap(_key('money-account-back'));
    await tester.pumpAndSettle();
    for (var tab = 1; tab < 3; tab++) {
      await tester.tap(_key('money-tab-$tab'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, -1400));
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
  });
}
