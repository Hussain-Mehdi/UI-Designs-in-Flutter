import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_food_ui/Advanture%20app/advanture_home.dart';
import 'package:simple_food_ui/Advanture%20app/advanture_splash.dart';
import 'package:simple_food_ui/Advanture%20app/adventure_transition.dart';
import 'package:simple_food_ui/Advanture%20app/model.dart';

Widget _app(
  WidgetTester tester, {
  Size size = const Size(393, 852),
  Widget home = const AdventureHome(),
}) {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  return MaterialApp(builder: _reducedMotion, home: home);
}

/// Applies reduced motion app-wide so sheets and routes see it too.
Widget _reducedMotion(BuildContext context, Widget? child) => MediaQuery(
  data: MediaQuery.of(context).copyWith(disableAnimations: true),
  child: child!,
);

Finder _key(String k) => find.byKey(ValueKey(k));

String _total(WidgetTester tester) => tester
    .widget<Text>(
      find.descendant(of: _key('trail-total'), matching: find.byType(Text)),
    )
    .data!;

Future<void> _chip(WidgetTester tester, TrailActivity a) async {
  // Rewind the chip row, then scroll right until the chip is built.
  await tester.drag(_key('trail-chips'), const Offset(2000, 0));
  await tester.pumpAndSettle();
  final chip = _key('trail-chip-${a.name}');
  await tester.dragUntilVisible(
    chip,
    _key('trail-chips'),
    const Offset(-120, 0),
  );
  await tester.pumpAndSettle();
  await tester.tap(chip);
  await tester.pumpAndSettle();
  // dragUntilVisible also scrolls the page; bring the search field back.
  await tester.drag(_key('trail-explore-scroll'), const Offset(0, 1000));
  await tester.pumpAndSettle();
}

/// Scrolls [f] to the middle of its scrollable, clear of the booking bar.
Future<void> _reveal(WidgetTester tester, Finder f) async {
  await Scrollable.ensureVisible(tester.element(f), alignment: 0.5);
  await tester.pumpAndSettle();
}

Future<void> _openRainier(WidgetTester tester) async {
  await tester.tap(_key('trail-card-rainier'));
  await tester.pumpAndSettle();
  expect(_key('trail-detail-name'), findsOneWidget);
}

void main() {
  setUp(TrailStore.reset);

  testWidgets('splash hands off to home with US-only destinations', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester, home: const AdvantureSplash()));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.byType(AdvantureSplash), findsNothing);
    expect(find.byType(AdventureHome), findsOneWidget);
    expect(find.text(TrailStore.travelerName), findsOneWidget);
    expect(find.text('5 trips'), findsOneWidget);

    const banned = ['K2', 'Nanga', 'Everest', 'Pakistan', 'Karakoram', 'Asia'];
    for (final d in destinations) {
      final text = '${d.name} ${d.trail} ${d.region} ${d.park} ${d.about}';
      for (final b in banned) {
        expect(text.contains(b), isFalse, reason: '${d.id}: $b');
      }
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('activity chips and search filter the carousel', (tester) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();

    await _chip(tester, TrailActivity.offRoad);
    expect(find.text('2 trips'), findsOneWidget);
    expect(_key('trail-card-sneffels'), findsOneWidget);
    expect(_key('trail-card-whitney'), findsOneWidget);
    expect(_key('trail-card-rainier'), findsNothing);

    await _chip(tester, TrailActivity.desert);
    expect(find.text('1 trip'), findsOneWidget);
    expect(_key('trail-card-whitney'), findsOneWidget);

    await _chip(tester, TrailActivity.all);
    await tester.enterText(_key('trail-search'), 'colorado');
    await tester.pumpAndSettle();
    expect(find.text('1 trip'), findsOneWidget);
    expect(_key('trail-card-sneffels'), findsOneWidget);

    await tester.enterText(_key('trail-search'), 'alaska');
    await tester.pumpAndSettle();
    expect(find.text('No trips found'), findsOneWidget);
    await tester.tap(_key('trail-clear-filters'));
    await tester.pumpAndSettle();
    expect(find.text('5 trips'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hearts sync with the saved tab', (tester) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();

    await tester.tap(_key('trail-fav-rainier'));
    await tester.pumpAndSettle();
    expect(TrailStore.isFavorite('rainier'), isTrue);

    await tester.tap(_key('trail-tab-1'));
    await tester.pumpAndSettle();
    expect(find.text('2 peaks on your list'), findsOneWidget);
    expect(_key('trail-saved-rainier'), findsOneWidget);
    expect(_key('trail-saved-teton'), findsOneWidget);

    await tester.tap(_key('trail-saved-fav-teton'));
    await tester.pumpAndSettle();
    expect(_key('trail-saved-teton'), findsNothing);
    expect(find.text('1 peak on your list'), findsOneWidget);

    await tester.tap(_key('trail-saved-fav-rainier'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing saved yet'), findsOneWidget);
    await tester.tap(_key('trail-saved-explore'));
    await tester.pumpAndSettle();
    expect(TrailStore.tab.value, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('detail shows stats, scrubbable elevation and dates', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await _openRainier(tester);

    expect(find.text('Mount Rainier'), findsWidgets);
    expect(find.text('14,411'), findsOneWidget);
    expect(find.text('5.5'), findsOneWidget);
    expect(find.text('+1,700 ft gain'), findsOneWidget);

    final chart = _key('trail-elevation');
    await _reveal(tester, chart);
    final gesture = await tester.startGesture(tester.getCenter(chart));
    await gesture.moveBy(const Offset(30, 0));
    await tester.pump();
    expect(find.textContaining('ft \u00b7 mi'), findsOneWidget);
    await gesture.up();
    await tester.pump();
    expect(find.text('+1,700 ft gain'), findsOneWidget);

    await _reveal(tester, _key('trail-read-more'));
    await tester.tap(_key('trail-read-more'));
    await tester.pumpAndSettle();
    expect(find.text('Show less'), findsOneWidget);

    await _reveal(tester, _key('trail-date-4'));
    await tester.tap(_key('trail-date-4'));
    await tester.pumpAndSettle();

    await tester.tap(_key('trail-detail-back'));
    await tester.pumpAndSettle();
    expect(_key('trail-detail-name'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('booking flow lands on the trips tab with a ticket', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester));
    await tester.pumpAndSettle();
    await _openRainier(tester);

    await tester.tap(_key('trail-book'));
    await tester.pumpAndSettle();
    final date = DateUtils.dateOnly(DateTime.now())
        .add(const Duration(days: 3));
    expect(find.text(formatTripDate(date)), findsOneWidget);
    expect(_total(tester), '\$378');

    await tester.tap(_key('trail-guests-plus'));
    await tester.pumpAndSettle();
    await tester.tap(_key('trail-gear'));
    await tester.pumpAndSettle();
    expect(_total(tester), '\$${3 * (189 + 35)}');

    await tester.tap(_key('trail-confirm'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    expect(find.text('You\u2019re going to Mount Rainier!'), findsOneWidget);
    expect(TrailStore.bookings.value, hasLength(1));
    final code = TrailStore.bookings.value.first.code;
    expect(find.text(code), findsOneWidget);

    await tester.tap(_key('trail-view-trips'));
    await tester.pumpAndSettle();
    expect(_key('trail-detail-name'), findsNothing);
    expect(TrailStore.tab.value, 2);
    expect(find.text('1 upcoming trip'), findsOneWidget);
    expect(find.text(code), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('switching tabs fully fades out the previous tab', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    // Full motion on purpose: the bug only shows when the fade animates.
    await tester.pumpWidget(const MaterialApp(home: AdventureHome()));
    await tester.pump(const Duration(seconds: 2));

    double opacityOf(Finder content) => tester
        .renderObject<RenderAnimatedOpacity>(
          find
              .ancestor(of: content, matching: find.byType(AnimatedOpacity))
              .first,
        )
        .opacity
        .value;

    await tester.tap(_key('trail-tab-2'));
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(opacityOf(_key('trail-explore-scroll')), 0);
    expect(opacityOf(find.text('My trips')), 1);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('cards open and close with the ridgeline reveal', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: AdventureHome()));
    await tester.pump(const Duration(seconds: 2));

    expect(find.byType(Hero), findsNothing);
    await tester.tap(_key('trail-card-rainier'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(RidgeReveal), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(RidgeReveal), findsOneWidget);
    // Once settled the page is no longer clipped by the ridge.
    expect(
      find.ancestor(
        of: _key('trail-detail-name'),
        matching: find.byType(ClipPath),
      ),
      findsNothing,
    );

    await tester.tap(_key('trail-detail-back'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.ancestor(
        of: _key('trail-detail-name'),
        matching: find.byType(ClipPath),
      ),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 1));
    expect(_key('trail-detail-name'), findsNothing);
  });

  testWidgets('compact 360x640 renders every screen without overflow', (
    tester,
  ) async {
    await tester.pumpWidget(_app(tester, size: const Size(360, 640)));
    await tester.pumpAndSettle();
    await tester.drag(_key('trail-explore-scroll'), const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.drag(_key('trail-explore-scroll'), const Offset(0, 900));
    await tester.pumpAndSettle();

    // The floating nav bar covers the lower half of the card on this size.
    await tester.tapAt(
      tester.getTopLeft(_key('trail-card-rainier')) + const Offset(60, 60),
    );
    await tester.pumpAndSettle();
    await tester.drag(_key('trail-detail-scroll'), const Offset(0, -1200));
    await tester.pumpAndSettle();
    await tester.tap(_key('trail-book'));
    await tester.pumpAndSettle();
    await tester.tap(_key('trail-confirm'));
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();
    expect(_key('trail-view-trips'), findsOneWidget);
    await tester.tap(_key('trail-view-trips'));
    await tester.pumpAndSettle();
    await tester.tap(_key('trail-tab-1'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
