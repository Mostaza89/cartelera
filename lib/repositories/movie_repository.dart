import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:cartelera_cine/models/movie.dart';

class MovieRepository {
  List<Movie> _movies = [];
  List<String> _categories = [];

  List<Movie> get movies => _movies;
  List<String> get categories => _categories;

  Future<void> loadData() async {
    try {
      final String response = await rootBundle.loadString('assets/data/movies_mock.json');
      final data = await json.decode(response);
      
      if (data['movies'] != null) {
        _movies = (data['movies'] as List).map((i) => Movie.fromJson(i)).toList();
      }
      if (data['categories'] != null) {
        _categories = List<String>.from(data['categories'] as List);
      }
    } catch (e) {
      debugPrint("Error cargando datos: $e");
    }
  }

  // Lógica de Categorización y Filtrado
  List<Movie> getTrendingMovies() {
    return _movies.where((movie) => movie.isTrending).toList();
  }

  List<Movie> getMoviesByCategory(String category) {
    if (category.toLowerCase() == 'todos') {
      return _movies;
    }
    if (category.toLowerCase() == 'tendencias') {
      return getTrendingMovies();
    }
    if (category.toLowerCase() == 'estrenos') {
      // Simularemos estrenos basándonos en fechas recientes o limitando la lista a los más nuevos.
      final now = DateTime.now();
      return _movies.where((movie) => 
        now.difference(movie.releaseDate).inDays < 30).toList(); // Últimos 30 días
    }
    
    return _movies.where((movie) => 
        movie.genres.any((genre) => genre.toLowerCase() == category.toLowerCase())).toList();
  }

  List<Movie> getMoviesByAgeRating(String rating) {
    return _movies.where((movie) => movie.rating == rating).toList();
  }

  List<Movie> getTopRatedMovies() {
    // Ordenamos por la puntuación del agente de crítica
    List<Movie> sorted = List.from(_movies);
    sorted.sort((a, b) => b.audienceScore.compareTo(a.audienceScore));
    return sorted;
  }
}
