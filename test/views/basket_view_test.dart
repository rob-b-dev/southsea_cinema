import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/models/ticket_item.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/views/basket_view.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// Builds a test film with the given title.
Movie buildMovie(String title) => Movie(
      id: title,
      title: title,
      synopsis: 'Test synopsis.',
      ageRating: 'PG',
      screeningTime: 'Friday 20 Nov 2026  19:00',
      price: 7.50,
      posterPath: 'assets/images/test.png',
    );

final movie = buildMovie('Test Film');

void main() {
  final basket = BasketRepository.instance;
  final db = CinemaDatabase.instance;

  // Empty basket and a fresh, empty in-memory database before each test.
  setUp(() async {
    basket.clear();
    sqfliteFfiInit();
    db.setDatabase(
      await databaseFactoryFfiNoIsolate.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(version: 1, onCreate: db.createTables),
      ),
    );
  });

  tearDown(db.close);

  // Database work is real async work, so it runs inside runAsync.
  Future<void> showBasket(WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(const MaterialApp(home: BasketView()));
      await tester.pumpAndSettle();
    });
    await tester.pump();
  }

  Future<void> tapCheckout(WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.tap(find.text('Checkout'));
      await tester.pumpAndSettle();
    });
    await tester.pump();
  }

  testWidgets('shows empty messages and no checkout when empty', (
    WidgetTester tester,
  ) async {
    await showBasket(tester);

    expect(find.text('Your basket is empty'), findsOneWidget);
    expect(find.text('No bookings yet'), findsOneWidget);
    expect(find.text('Checkout'), findsNothing);
  });

  testWidgets('shows items and total, and removes an item', (
    WidgetTester tester,
  ) async {
    basket.addItem(TicketItem(movie: movie, quantity: 2));
    await showBasket(tester);

    expect(find.text('2 x Test Film - £15.00'), findsOneWidget);
    expect(find.text('Total: £15.00'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pump();

    expect(find.text('Your basket is empty'), findsOneWidget);
  });

  testWidgets('deleting the middle film keeps the other two', (
    WidgetTester tester,
  ) async {
    for (final title in ['First', 'Middle', 'Last']) {
      basket.addItem(TicketItem(movie: buildMovie(title), quantity: 1));
    }
    await showBasket(tester);

    await tester.tap(find.byKey(const Key('delete1'))); // Index 1 = middle.
    await tester.pump();

    expect(find.text('1 x First - £7.50'), findsOneWidget);
    expect(find.text('1 x Middle - £7.50'), findsNothing);
    expect(find.text('1 x Last - £7.50'), findsOneWidget);
  });

  testWidgets('checkout saves a numbered booking and clears the basket', (
    WidgetTester tester,
  ) async {
    basket.addItem(TicketItem(movie: movie, quantity: 2));
    await showBasket(tester);
    await tapCheckout(tester);

    final bookings = await tester.runAsync(db.getAllBookings);
    expect(bookings, isNotNull);
    expect(bookings!.length, 1);
    expect(bookings[0].bookingNumber, 1001);
    expect(bookings[0].summary, '2 x Test Film');
    expect(bookings[0].total, 15.00);

    expect(basket.getItems(), isEmpty);
    expect(find.text('Booking 1001 saved'), findsOneWidget);
    expect(find.text('Booking #1001'), findsOneWidget); // Listed below.
  });

  testWidgets('checkout keeps the basket when saving fails', (
    WidgetTester tester,
  ) async {
    basket.addItem(TicketItem(movie: movie, quantity: 2));
    await showBasket(tester);
    // Removing the table makes the next save throw an error.
    await tester.runAsync(() async {
      await (await db.database).execute('DROP TABLE bookings');
    });
    await tapCheckout(tester);

    expect(basket.getItems().length, 1);
    expect(find.text('2 x Test Film - £15.00'), findsOneWidget);
    expect(find.textContaining('Could not save your booking'), findsOneWidget);
  });

  testWidgets('lists past bookings highest number first', (
    WidgetTester tester,
  ) async {
    await tester.runAsync(() async {
      for (final number in [1001, 1002]) {
        await db.insertBooking(
          Booking(
            bookingNumber: number,
            summary: 'Summary $number',
            total: 6.0,
            date: '01/11/2026 10:00',
          ),
        );
      }
    });
    await showBasket(tester);

    expect(find.text('Summary 1002\n01/11/2026 10:00'), findsOneWidget);
    // A smaller y position means higher up the screen.
    final newestY = tester.getTopLeft(find.text('Booking #1002')).dy;
    final oldestY = tester.getTopLeft(find.text('Booking #1001')).dy;
    expect(newestY, lessThan(oldestY));
  });

  testWidgets('shows an error when bookings cannot be loaded', (
    WidgetTester tester,
  ) async {
    await tester.runAsync(() async {
      await (await db.database).execute('DROP TABLE bookings');
    });
    await showBasket(tester);

    expect(find.textContaining('Could not load bookings'), findsOneWidget);
  });
}
