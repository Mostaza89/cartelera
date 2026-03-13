class Movie {
  final String id;
  final String title;
  final String synopsis;
  final String director;
  final List<String> cast;
  final String posterUrl;
  final String backdropUrl;
  final int duration;
  final String rating;
  final List<String> genres;
  final DateTime releaseDate;
  final List<String> showtimes;
  final bool isTrending;
  final int audienceScore;

  Movie({
    required this.id,
    required this.title,
    required this.synopsis,
    required this.director,
    required this.cast,
    required this.posterUrl,
    required this.backdropUrl,
    required this.duration,
    required this.rating,
    required this.genres,
    required this.releaseDate,
    required this.showtimes,
    required this.isTrending,
    required this.audienceScore,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Desconocido',
      synopsis: json['synopsis'] as String? ?? '',
      director: json['director'] as String? ?? '',
      cast: (json['cast'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      posterUrl: json['posterUrl'] as String? ?? '',
      backdropUrl: json['backdropUrl'] as String? ?? '',
      duration: json['duration'] as int? ?? 0,
      rating: json['rating'] as String? ?? '',
      genres: (json['genres'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      releaseDate: json['releaseDate'] != null 
          ? DateTime.tryParse(json['releaseDate']) ?? DateTime.now() 
          : DateTime.now(),
      showtimes: (json['showtimes'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      isTrending: json['isTrending'] as bool? ?? false,
      audienceScore: json['audienceScore'] as int? ?? 0,
    );
  }
}


