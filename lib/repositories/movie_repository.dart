import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:southsea_cinema/models/movie.dart';

class MovieRepository {
  Future<List<Movie>> loadMoviesFromAsset() async {
    final text = await rootBundle.loadString('assets/data/movies.json');
    final jsonList = jsonDecode(text) as List<dynamic>;
    return [
      for (final item in jsonList) Movie.fromJson(item as Map<String, dynamic>),
    ];
  }
}
