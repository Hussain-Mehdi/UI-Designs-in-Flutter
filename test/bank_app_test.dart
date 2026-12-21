import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_food_ui/Bank%20App/bankhome_screen.dart';
import 'package:simple_food_ui/Bank%20App/dashboard.dart';

void main() {
  testWidgets('Bank dashboard renders wallet orb and settles animations', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: BankHomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Wallet Balance'), findsOneWidget);
    expect(find.text('38,704.25\$'), findsOneWidget);
    expect(find.text('Notification'), findsOneWidget);
    expect(find.byKey(const ValueKey('bank-menu-toggle')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Bank dashboard fits cleanly on a compact narrow screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: BankHomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Wallet Balance'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('bank-menu-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Gas'), findsOneWidget);
    expect(find.text('Withdraw'), findsOneWidget);
    expect(find.text('Report'), findsOneWidget);
    expect(find.text('Request'), findsOneWidget);
    expect(find.text('Bill'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Radial action menu animates open, completes flow, updates balance',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MaterialApp(home: BankHomeScreen()));
      await tester.pumpAndSettle();

      // Open radial menu.
      await tester.tap(find.byKey(const ValueKey('bank-menu-toggle')));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // Tap Gas action -> confirm default 34.45$ refill.
      await tester.tap(find.byKey(const ValueKey('bank-action-gas')));
      await tester.pumpAndSettle();
      expect(find.text('Refill Car'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('confirm-gas')));
      await tester.pumpAndSettle();

      // Arrived on animated TransactionDone receipt screen.
      expect(find.text('Done'), findsOneWidget);
      expect(
        find.text('You successfully have refilled the car.'),
        findsOneWidget,
      );
      expect(find.text('34.45'), findsOneWidget);

      // Tap Ok to return to home and verify balance updated.
      await tester.tap(find.byKey(const ValueKey('transaction-ok')));
      await tester.pumpAndSettle();

      expect(find.text('Wallet Balance'), findsOneWidget);
      expect(find.text('38,669.80\$'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Wallet balance can be hidden and revealed', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: BankHomeScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('38,704.25\$'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('hidden-balance')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('hidden-balance')));
    await tester.pumpAndSettle();
    expect(find.text('38,704.25\$'), findsOneWidget);
  });

  testWidgets(
    'TransactionDone renders standalone and triggers receipt feedback',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MaterialApp(home: TransactionDone()));
      await tester.pumpAndSettle();

      expect(find.text('Done'), findsOneWidget);
      expect(find.text('25'), findsOneWidget);
      expect(find.text('34.45'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('receipt-action-share')));
      await tester.pumpAndSettle();
      expect(find.text('Receipt link ready to share'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('receipt-copy-id')));
      await tester.pumpAndSettle();
      expect(find.text('Copied #BK-48291 to clipboard'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Spending report sheet opens with animated category bars', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: BankHomeScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('bank-menu-toggle')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('bank-action-report')));
    await tester.pumpAndSettle();

    expect(find.text('Spending Report'), findsOneWidget);
    expect(find.text('Fuel & Transit'), findsOneWidget);
    expect(find.text('RECENT ENTRIES'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Recent activity list shows 10 items and supports filtering', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: BankHomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('RECENT ACTIVITY'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);
    expect(find.text('Shell Station'), findsOneWidget);

    // Six roomy rows sit fully clear of the floating + button.
    final visibleRows = [
      'Shell Station',
      'Liam Brooks',
      'City Electric',
      'Stripe Payout',
      'Blue Bottle Coffee',
      'Noah Carter',
    ];
    for (final title in visibleRows) {
      expect(find.text(title), findsOneWidget);
    }
    final toggleTop = tester
        .getRect(find.byKey(const ValueKey('bank-menu-toggle')))
        .top;
    final sixthRowBottom = tester
        .getRect(find.byKey(const ValueKey('bank-activity-5')))
        .bottom;
    expect(sixthRowBottom, lessThanOrEqualTo(toggleTop));

    // The rest of the feed scrolls up from behind the button.
    await tester.drag(
      find.byKey(const ValueKey('bank-activity-list-card')),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    expect(find.text('Cloud+ Storage'), findsOneWidget);
    expect(find.text('Delta Air Lines'), findsOneWidget);
    await tester.drag(
      find.byKey(const ValueKey('bank-activity-list-card')),
      const Offset(0, 300),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('bank-see-all')));
    await tester.pumpAndSettle();
    expect(find.text('Transactions'), findsOneWidget);
    expect(find.text('10 items'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tx-filter-income')));
    await tester.pumpAndSettle();
    expect(find.text('3 items'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tx-filter-expenses')));
    await tester.pumpAndSettle();
    expect(find.text('7 items'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Instant deposit morphs, lands on the balance and highlights the new row',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MaterialApp(home: BankHomeScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('bank-add-funds')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('confirm-deposit')));
      await tester.pumpAndSettle();

      // Default preset is 250.00$.
      expect(find.text('38,954.25\$'), findsOneWidget);
      expect(find.text('Wallet Deposit'), findsOneWidget);
      expect(find.text('11'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
