// One completed checkout, saved as one row in the SQLite bookings table.
class Booking {
  final int? id; // Null until SQLite assigns one on insert.
  final int bookingNumber;
  final String summary; // e.g. "2 x Spirited Away, 1 x Back to the Future".
  final double total;
  final String date;

  const Booking({
    this.id,
    required this.bookingNumber,
    required this.summary,
    required this.total,
    required this.date,
  });

  // Converts to a database row; keys are column names.
  Map<String, Object?> toMap() => {
        // Collection if; a new booking leaves id out so SQLite generates it.
        if (id != null) 'id': id,
        'booking_number': bookingNumber,
        'summary': summary,
        'total': total,
        'date': date,
      };

  // Builds a Booking from a database row (same pattern as Movie.fromJson).
  factory Booking.fromMap(Map<String, Object?> map) {
    return Booking(
      id: map['id'] as int?,
      bookingNumber: map['booking_number'] as int,
      summary: map['summary'] as String,
      // SQLite may return 6 instead of 6.0, so read num then convert.
      total: (map['total'] as num).toDouble(),
      date: map['date'] as String,
    );
  }
}
