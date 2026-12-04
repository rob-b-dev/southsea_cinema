import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// Test fixture: a booking with the given number, summary and total.
Booking buildBooking(int number, String summary, double total) => Booking(
      bookingNumber: number,
      summary: summary,
      total: total,
      date: '01/11/2026 10:00',
    );

void main() {
  final db = CinemaDatabase.instance;

  // Before each test: a fresh, empty in-memory database (no sample bookings).
  setUp(() async {
    sqfliteFfiInit();
    db.setDatabase(
      await databaseFactoryFfiNoIsolate.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(version: 1, onCreate: db.createTables),
      ),
    );
  });

  // After each test, even a failed one: close it so no rows leak.
  tearDown(db.close);

  test('insertBooking stores a booking and returns its id', () async {
    final id = await db.insertBooking(buildBooking(1001, '1 x Test Film', 7.5));
    expect(id, greaterThan(0));

    final bookings = await db.getAllBookings();
    expect(bookings.length, 1);
    expect(bookings[0].id, id);
    expect(bookings[0].summary, '1 x Test Film');
    expect(bookings[0].total, 7.5);
  });

  test('getNextBookingNumber starts at 1001 and increments the maximum',
      () async {
    expect(await db.getNextBookingNumber(), 1001);

    await db.insertBooking(buildBooking(1005, 'Booking', 5.0));
    expect(await db.getNextBookingNumber(), 1006);
  });

  test('getAllBookings returns the highest booking number first', () async {
    await db.insertBooking(buildBooking(1001, 'First', 5.0));
    await db.insertBooking(buildBooking(1003, 'Third', 9.0));
    await db.insertBooking(buildBooking(1002, 'Second', 7.0));

    final numbers = [
      for (final booking in await db.getAllBookings()) booking.bookingNumber,
    ];
    expect(numbers, [1003, 1002, 1001]);
  });
}
