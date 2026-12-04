import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/models/ticket_item.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/utils/format_price.dart';
import 'package:southsea_cinema/widgets/app_bar.dart';
import 'package:southsea_cinema/widgets/cinema_button.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';

class MovieListingView extends StatefulWidget {
  final Movie movie;

  const MovieListingView({super.key, required this.movie});

  @override
  State<MovieListingView> createState() => _MovieListingViewState();
}

class _MovieListingViewState extends State<MovieListingView> {
  int _ticketQuantity = 1;
  String _bookingMessage = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CinemaAppBar(),
      drawer: const NavDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Text(
              '${widget.movie.title} (${widget.movie.ageRating})',
              style: cinemaHeaderStyle,
            ),
            Image.asset(
              widget.movie.posterPath,
              width: 100,
              height: 150,
              fit: BoxFit.cover,
            ),
            Text(widget.movie.screeningTime),
            Text(
              widget.movie.synopsis,
              style: const TextStyle(color: AppColors.textMuted),
            ),
            Text('Tickets (${formatPrice(widget.movie.price)} each)'),
            DropdownMenu<int>(
              initialSelection: _ticketQuantity,
              onSelected: (int? value) {
                if (value != null) {
                  setState(() {
                    _ticketQuantity = value;
                  });
                }
              },
              dropdownMenuEntries: [
                for (var i = 1; i <= 5; i++)
                  DropdownMenuEntry(value: i, label: '$i'),
              ],
            ),
            CinemaButton(
              label: 'Add to order',
              onPressed: () {
                BasketRepository.instance.addItem(
                  TicketItem(movie: widget.movie, quantity: _ticketQuantity),
                );
                setState(() {
                  _bookingMessage =
                      'Added $_ticketQuantity tickets to the order';
                });
              },
            ),
            Text(
              _bookingMessage,
              style: const TextStyle(color: AppColors.brand),
            ),
          ],
        ),
      ),
    );
  }
}
