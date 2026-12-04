import 'package:flutter/material.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/movie_repository.dart';
import 'package:southsea_cinema/widgets/app_bar.dart';
import 'package:southsea_cinema/widgets/movie_card.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  List<Movie>? _movies;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  Future<void> _loadMovies() async {
    try {
      final movies = await MovieRepository().loadMoviesFromAsset();
      if (!mounted) return;
      setState(() => _movies = movies);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = 'Could not load films: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final movies = _movies;
    final error = _error;

    final Widget body;
    if (error != null) {
      body = Center(child: Text(error));
    } else if (movies == null) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      body = ListView(
        children: [for (final movie in movies) MovieCard(movie: movie)],
      );
    }

    return Scaffold(
      appBar: const CinemaAppBar(),
      drawer: const NavDrawer(),
      body: body,
    );
  }
}
