import 'package:path/path.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:sqflite/sqflite.dart';

// Singleton database helper; screens call these methods instead of writing SQL.
class CinemaDatabase {
  // Private constructor, so the only helper is CinemaDatabase.instance.
  CinemaDatabase._internal();

  static final instance = CinemaDatabase._internal();

  static Database? _database; // Open connection; null until first used.

  // Lets tests supply their own in-memory database.
  void setDatabase(Database? db) => _database = db;

  // Getter: callers write `await database`. Opens the file only once.
  Future<Database> get database async =>
      _database ??= await _initDB('cinema_data.db');

  Future<Database> _initDB(String fileName) async {
    // join adds the right path separator (/ or \) for the operating system.
    final filePath = join(await getDatabasesPath(), fileName);
    // onCreate only runs the first time the file is created.
    return openDatabase(filePath, version: 1, onCreate: _createDB);
  }

  // Public so tests can create an empty table without the sample bookings.
  Future<void> createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS bookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        booking_number INTEGER NOT NULL,
        summary TEXT NOT NULL,
        total REAL NOT NULL,
        date TEXT NOT NULL
      )
    ''');
  }

  // Creates the table, then seeds two sample bookings.
  Future<void> _createDB(Database db, int version) async {
    await createTables(db, version);
    const samples = [
      Booking(
        bookingNumber: 1002,
        summary: '2 x Spirited Away',
        total: 15.00,
        date: '18/10/2026 19:45',
      ),
      Booking(
        bookingNumber: 1001,
        summary: '1 x Back to the Future',
        total: 6.00,
        date: '02/10/2026 20:10',
      ),
    ];
    for (final booking in samples) {
      await db.insert('bookings', booking.toMap());
    }
  }

  // INSERT; returns the id SQLite generated for the new row.
  Future<int> insertBooking(Booking booking) async {
    final db = await database;
    return db.insert('bookings', booking.toMap());
  }

  // SELECT, highest booking number first.
  Future<List<Booking>> getAllBookings() async {
    final db = await database;
    final rows = await db.query('bookings', orderBy: 'booking_number DESC');
    return [for (final row in rows) Booking.fromMap(row)];
  }

  // Next number is one more than the current maximum; 1001 when empty.
  Future<int> getNextBookingNumber() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT MAX(booking_number) AS max_num FROM bookings',
    );
    // MAX gives null on an empty table.
    final max = rows.first['max_num'] as int?;
    return max == null ? 1001 : max + 1;
  }

  Future<void> close() async {
    await _database?.close(); // ?. skips the call when no connection is open.
    _database = null;
  }
}
