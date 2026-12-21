// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:simple_food_ui/main.dart';
import 'package:simple_food_ui/doctor_appointment_UI/doctor_dashboard.dart';
import 'package:simple_food_ui/doctor_appointment_UI/doctor_detail.dart';
import 'package:simple_food_ui/doctor_appointment_UI/doctor_search.dart';

void main() {
  testWidgets('UI gallery renders', (WidgetTester tester) async {
    await tester.pumpWidget(Dashboard());

    expect(find.text('Flutter UI Gallery'), findsWidgets);
    expect(find.text('Doctor Appointment'), findsOneWidget);
  });

  testWidgets('Doctor dashboard renders', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: DoctorDashboard()));

    expect(find.text('Find your doctor'), findsOneWidget);
    expect(find.text('Featured profiles'), findsOneWidget);
  });

  testWidgets('Dashboard search opens animated doctor search', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: DoctorDashboard()));
    await tester.pump(const Duration(milliseconds: 1200));

    await tester.tap(find.byType(TextField));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.byType(DoctorSearchScreen), findsOneWidget);
    expect(find.text('in good hands.'), findsOneWidget);
    expect(find.text('Find care by specialty'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Omar');
    await tester.pump();
    expect(find.text('Search results'), findsOneWidget);
    expect(find.text('Dr. Omar F. Abou Ezzeddine'), findsWidgets);
  });

  testWidgets('Doctor detail renders', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: DoctorDetail()));
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('Doctor profile'), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.back), findsOneWidget);
    expect(
      find.image(const AssetImage('images/doctorappimages/doctor2.png')),
      findsOneWidget,
    );
    expect(find.text('Book appointment'), findsOneWidget);

    await tester.dragUntilVisible(
      find.byKey(const ValueKey('appointment-date-2')),
      find.byType(ListView).first,
      const Offset(0, -120),
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('appointment-date-2')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('appointment-date-2')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.dragUntilVisible(
      find.text('02:30 PM'),
      find.byType(ListView).first,
      const Offset(0, -120),
    );
    await tester.tap(find.text('02:30 PM'));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Book appointment'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Confirm your visit'), findsOneWidget);
    expect(find.text('Dr. Amelia Wilson'), findsWidgets);
    expect(find.textContaining(' • '), findsOneWidget);
    expect(find.text('02:30 PM'), findsWidgets);

    await tester.tap(find.text('Confirm booking'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Booking...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 850));
    expect(find.text('Confirmed!'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Appointment booked'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('appointment-booked-check')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('appointment-count-badge')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('appointment-flight')), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('appointment-flight')), findsNothing);
  });
}
