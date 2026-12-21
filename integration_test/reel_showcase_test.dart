import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:simple_food_ui/doctor_appointment_UI/doctor_dashboard.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('plays the doctor appointment reel flow', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: DoctorDashboard()));
    await tester.pumpAndSettle();
    await _hold(tester, 5);

    await tester.tap(find.byType(TextField).first);
    await tester.pumpAndSettle();
    await _hold(tester, 4);

    await tester.tap(find.byTooltip('Filter by specialty'));
    await tester.pumpAndSettle();
    await _hold(tester, 4);

    await tester.tap(find.text('Cardiology').last);
    await tester.pumpAndSettle();
    await _hold(tester, 4);

    final doctor = find.text('Dr. Omar F. Abou Ezzeddine').first;
    await tester.ensureVisible(doctor);
    await tester.tap(doctor);
    await tester.pumpAndSettle();
    await _hold(tester, 9);

    await tester.ensureVisible(find.text('Choose a sample date'));
    await tester.pumpAndSettle();
    await _hold(tester, 3);

    final date = find.byKey(const ValueKey('appointment-date-2'));
    await tester.ensureVisible(date);
    await tester.pumpAndSettle();
    await _hold(tester, 3);
    await tester.tap(date);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Sample appointment times'));
    await tester.pumpAndSettle();

    final time = find.text('02:30 PM');
    await tester.ensureVisible(time);
    await tester.pumpAndSettle();
    await tester.tap(time);
    await tester.pumpAndSettle();
    await _hold(tester, 4);

    await tester.tap(find.text('Book appointment'));
    await tester.pumpAndSettle();
    await _hold(tester, 7);

    await tester.tap(find.text('Confirm booking'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    await _hold(tester, 3);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    await _hold(tester, 9);
  });
}

Future<void> _hold(WidgetTester tester, int seconds) async {
  await tester.runAsync(
    () => Future<void>.delayed(Duration(seconds: seconds)),
  );
}
