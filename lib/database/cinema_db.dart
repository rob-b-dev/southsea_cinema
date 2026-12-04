import 'package:path/path.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:sqflite/sqflite.dart';

class CinemaDatabase {
  CinemaDatabase._internal();

  static final instance = CinemaDatabase._internal();

  static Database? _database;

  void setDatabase(Database? db) => _database = db;

  Future<Database> get database async =>
      _database ??= await _initDB('cinema_data.db');

  Future<Database> _initDB(String fileName) async {
    final filePath = join(await getDatabasesPath(), fileName);
    return openDatabase(filePath, version: 1, onCreate: _createDB);
  }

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

  Future<int> insertBooking(Booking booking) async {
    final db = await database;
    return db.insert('bookings', booking.toMap());
  }

  Future<List<Booking>> getAllBookings() async {
    final db = await database;
    final rows = await db.query('bookings', orderBy: 'booking_number DESC');
    return [for (final row in rows) Booking.fromMap(row)];
  }

  Future<int> getNextBookingNumber() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT MAX(booking_number) AS max_num FROM bookings',
    );
    final max = rows.first['max_num'] as int?;
    return max == null ? 1001 : max + 1;
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
