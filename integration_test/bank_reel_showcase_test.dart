import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:simple_food_ui/Bank%20App/bankhome_screen.dart';

/// Scripted walkthrough of the Bank App for recording an Instagram reel.
///
/// Run on a device/simulator while screen recording:
///   `flutter test integration_test/bank_reel_showcase_test.dart -d DEVICE_ID`
///
/// Story beats (~55s):
///   1. Launch — balance counts up, orb sweeps, rows cascade in.
///   2. Quick actions — blur rises, radial menu blooms.
///   3. Pay for gas — preset change, CTA morphs into progress → check.
///   4. Receipt — circular reveal, confetti, amount count-up, share.
///   5. Back home — balance ticks, delta chip floats, new row glows in.
///   6. Spending report, instant deposit, filtered history, receipt from list.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // Render every frame (not just pumped ones) so the recording is smooth.
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('plays the bank app reel flow', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: BankHomeScreen(),
      ),
    );
    await tester.pumpAndSettle();
    await _hold(tester, 3);

    // Beat 2 — quick actions.
    await tester.tap(find.byKey(const ValueKey('bank-menu-toggle')));
    await tester.pumpAndSettle();
    await _hold(tester, 2);

    // Beat 3 — pay for gas.
    await tester.tap(find.byKey(const ValueKey('bank-action-gas')));
    await tester.pumpAndSettle();
    await _hold(tester, 1);
    await tester.tap(find.text('50.00\$'));
    await tester.pumpAndSettle();
    await _hold(tester, 1);
    await tester.tap(find.byKey(const ValueKey('confirm-gas')));
    await tester.pumpAndSettle();

    // Beat 4 — receipt.
    await _hold(tester, 3);
    await tester.tap(find.byKey(const ValueKey('receipt-action-share')));
    await tester.pumpAndSettle();
    await _hold(tester, 2);

    // Beat 5 — back home, balance lands.
    await tester.tap(find.byKey(const ValueKey('transaction-ok')));
    await tester.pumpAndSettle();
    await _hold(tester, 4);

    // Beat 6a — spending report.
    await tester.tap(find.byKey(const ValueKey('bank-menu-toggle')));
    await tester.pumpAndSettle();
    await _hold(tester, 1);
    await tester.tap(find.byKey(const ValueKey('bank-action-report')));
    await tester.pumpAndSettle();
    await _hold(tester, 4);
    await _dismissSheet(tester);

    // Beat 6b — instant deposit.
    await tester.tap(find.byKey(const ValueKey('bank-add-funds')));
    await tester.pumpAndSettle();
    await _hold(tester, 2);
    await tester.tap(find.byKey(const ValueKey('confirm-deposit')));
    await tester.pumpAndSettle();
    await _hold(tester, 4);

    // Beat 6c — filtered history.
    await tester.tap(find.byKey(const ValueKey('bank-see-all')));
    await tester.pumpAndSettle();
    await _hold(tester, 2);
    await tester.tap(find.byKey(const ValueKey('tx-filter-income')));
    await tester.pumpAndSettle();
    await _hold(tester, 2);
    await tester.tap(find.byKey(const ValueKey('tx-filter-expenses')));
    await tester.pumpAndSettle();
    await _hold(tester, 2);
    await _dismissSheet(tester);

    // Beat 6d — open a receipt straight from the list (reveal from the row).
    await tester.tap(find.byKey(const ValueKey('bank-activity-4')));
    await tester.pumpAndSettle();
    await _hold(tester, 4);
    await tester.tap(find.byKey(const ValueKey('transaction-ok')));
    await tester.pumpAndSettle();
    await _hold(tester, 3);
  });
}

/// Taps the dimmed area above a bottom sheet to close it.
Future<void> _dismissSheet(WidgetTester tester) async {
  await tester.tapAt(const Offset(200, 60));
  await tester.pumpAndSettle();
  await _hold(tester, 1);
}

Future<void> _hold(WidgetTester tester, int seconds) async {
  await tester.runAsync(() => Future<void>.delayed(Duration(seconds: seconds)));
}
