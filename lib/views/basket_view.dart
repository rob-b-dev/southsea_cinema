import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/ticket_item.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/utils/format_price.dart';
import 'package:southsea_cinema/widgets/app_bar.dart';
import 'package:southsea_cinema/widgets/cinema_button.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';

// Basket page; stateful because removing items, checking out and loading
// past bookings all rebuild it.
class BasketView extends StatefulWidget {
  const BasketView({super.key});

  @override
  State<BasketView> createState() => _BasketViewState();
}

class _BasketViewState extends State<BasketView> {
  final _basket = BasketRepository.instance;
  String _message = ''; // Shown after checkout.

  // Past bookings; both null while loading, one is set when loading finishes.
  List<Booking>? _bookings;
  String? _bookingsError;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    try {
      final bookings = await CinemaDatabase.instance.getAllBookings();
      if (!mounted) return; // The user may have left the page during the await.
      setState(() => _bookings = bookings);
    } catch (error) {
      if (!mounted) return;
      setState(() => _bookingsError = 'Could not load bookings: $error');
    }
  }

  // e.g. "2 x Spirited Away, 1 x Back to the Future".
  String _buildSummary(List<TicketItem> items) =>
      items.map((item) => '${item.quantity} x ${item.movie.title}').join(', ');

  // e.g. "04/12/2026 09:05"; padLeft adds the leading zero.
  String _formatDate(DateTime now) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return '${twoDigits(now.day)}/${twoDigits(now.month)}/${now.year} '
        '${twoDigits(now.hour)}:${twoDigits(now.minute)}';
  }

  // Saves the booking first and only clears the basket if the save worked.
  Future<void> _checkout(List<TicketItem> items) async {
    try {
      final db = CinemaDatabase.instance;
      final bookingNumber = await db.getNextBookingNumber();
      await db.insertBooking(
        Booking(
          bookingNumber: bookingNumber,
          summary: _buildSummary(items),
          total: _basket.total,
          date: _formatDate(DateTime.now()),
        ),
      );
      _basket.clear();
      if (!mounted) return;
      setState(() => _message = 'Booking $bookingNumber saved');
      await _loadBookings(); // Show the new booking in the list below.
    } catch (error) {
      // Basket is left untouched so the user can try again.
      if (!mounted) return;
      setState(() => _message = 'Could not save your booking: $error');
    }
  }

  Widget _buildBookingCard(Booking booking) {
    return Card(
      child: ListTile(
        title: Text('Booking #${booking.bookingNumber}'),
        subtitle: Text('${booking.summary}\n${booking.date}'),
        isThreeLine: true,
        trailing: Text(formatPrice(booking.total)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _basket.getItems();
    // Local copies let Dart promote the nullable fields after the null checks.
    final bookings = _bookings;
    final bookingsError = _bookingsError;

    return Scaffold(
      appBar: const CinemaAppBar(),
      drawer: const NavDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            const Text('Your basket', style: cinemaHeaderStyle),
            if (items.isEmpty) const Text('Your basket is empty'),
            // indexed pairs each item with its position, needed for removeItem.
            for (final (index, item) in items.indexed)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${item.quantity} x ${item.movie.title} - '
                      '${formatPrice(item.lineTotal)}',
                    ),
                  ),
                  IconButton(
                    key: Key('delete$index'), // Lets tests tap one button.
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => setState(() => _basket.removeItem(index)),
                  ),
                ],
              ),
            // Spread (...) inserts both widgets only when the basket has items.
            if (items.isNotEmpty) ...[
              Text('Total: ${formatPrice(_basket.total)}'),
              CinemaButton(
                label: 'Checkout',
                onPressed: () => _checkout(items),
              ),
            ],
            Text(_message, style: const TextStyle(color: AppColors.brand)),
            const Text('Past bookings', style: cinemaHeaderStyle),
            // Error, loading, empty or list: exactly one branch is shown.
            if (bookingsError != null)
              Text(bookingsError)
            else if (bookings == null)
              const Center(child: CircularProgressIndicator())
            else if (bookings.isEmpty)
              const Text('No bookings yet')
            else
              for (final booking in bookings) _buildBookingCard(booking),
          ],
        ),
      ),
    );
  }
}
