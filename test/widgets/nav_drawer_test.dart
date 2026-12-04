import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';

void main() {
  // A page with the drawer, plus a stand-in page for the basket route.
  Future<void> openDrawer(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(appBar: AppBar(), drawer: const NavDrawer()),
        routes: {'/basket': (context) => const Text('Basket page')},
      ),
    );
    await tester.tap(find.byIcon(Icons.menu)); // The drawer's menu button.
    await tester.pumpAndSettle();
  }

  testWidgets('drawer lists every page', (WidgetTester tester) async {
    await openDrawer(tester);

    expect(find.text('Southsea Cinema'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('My Basket'), findsOneWidget);
    expect(find.text('My Settings'), findsOneWidget);
  });

  testWidgets('tapping a tile opens its route', (WidgetTester tester) async {
    await openDrawer(tester);
    await tester.tap(find.text('My Basket'));
    await tester.pumpAndSettle();

    expect(find.text('Basket page'), findsOneWidget);
  });

  testWidgets('close button closes the drawer', (WidgetTester tester) async {
    await openDrawer(tester);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.text('My Basket'), findsNothing);
  });
}
