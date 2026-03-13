/// ============================================================
/// Modelo: Pelicula
/// Representa una película en la cartelera con toda su info.
/// ============================================================
class Pelicula {
  final String id;
  final String titulo;
  final String sinopsis;
  final String director;
  final List<String> elenco;
  final String urlPoster;
  final String urlFondo;
  final int duracion; // en minutos
  final String clasificacion; // PG, PG-13, R, etc.
  final List<String> generos;
  final DateTime fechaEstreno;
  final List<String> horarios;
  final bool esTendencia;
  final int puntuacion; // 0–100
  final int anio;
  final String idioma;

  Pelicula({
    required this.id,
    required this.titulo,
    required this.sinopsis,
    required this.director,
    required this.elenco,
    required this.urlPoster,
    required this.urlFondo,
    required this.duracion,
    required this.clasificacion,
    required this.generos,
    required this.fechaEstreno,
    required this.horarios,
    required this.esTendencia,
    required this.puntuacion,
    required this.anio,
    required this.idioma,
  });

  /// Crea una instancia de [Pelicula] desde un mapa JSON.
  factory Pelicula.desdeJson(Map<String, dynamic> json) {
    final fecha = json['releaseDate'] != null
        ? DateTime.tryParse(json['releaseDate']) ?? DateTime.now()
        : DateTime.now();

    return Pelicula(
      id: json['id'] as String? ?? '',
      titulo: json['title'] as String? ?? 'Desconocido',
      sinopsis: json['synopsis'] as String? ?? '',
      director: json['director'] as String? ?? '',
      elenco: (json['cast'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      urlPoster: json['posterUrl'] as String? ?? '',
      urlFondo: json['backdropUrl'] as String? ?? '',
      duracion: json['duration'] as int? ?? 0,
      clasificacion: json['rating'] as String? ?? '',
      generos: (json['genres'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      fechaEstreno: fecha,
      horarios: (json['showtimes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      esTendencia: json['isTrending'] as bool? ?? false,
      puntuacion: json['audienceScore'] as int? ?? 0,
      anio: json['year'] as int? ?? fecha.year,
      idioma: json['language'] as String? ?? 'Español',
    );
  }
}
