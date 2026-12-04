import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/booking.dart';

void main() {
  const booking = Booking(
    bookingNumber: 1004,
    summary: '2 x Spirited Away',
    total: 15.00,
    date: '01/11/2026 09:05',
  );

  test('a new booking has no id and converts to a map without one', () {
    expect(booking.id, isNull);
    expect(booking.toMap(), {
      'booking_number': 1004,
      'summary': '2 x Spirited Away',
      'total': 15.00,
      'date': '01/11/2026 09:05',
    });
  });

  test('a database row converts back into a booking', () {
    final row = <String, Object?>{
      'id': 7,
      'booking_number': 1010,
      'summary': '1 x Back to the Future',
      'total': 6.0,
      'date': '02/11/2026 10:20',
    };
    final restored = Booking.fromMap(row);

    expect(restored.id, 7);
    expect(restored.bookingNumber, 1010);
    expect(restored.summary, '1 x Back to the Future');
    expect(restored.total, 6.0);
    expect(restored.date, '02/11/2026 10:20');
    expect(restored.toMap(), row);
  });

  test('whole-number SQLite totals become doubles', () {
    final row = booking.toMap();
    row['total'] = 6;
    final restored = Booking.fromMap(row);

    expect(restored.total, 6.0);
    expect(restored.total, isA<double>());
  });
}
