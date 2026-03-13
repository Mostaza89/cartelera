import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:cartelera_cine/modelos/pelicula.dart';

/// ============================================================
/// RepositorioPeliculas
/// Carga datos desde JSON y provee funciones de filtrado.
/// ============================================================
class RepositorioPeliculas {
  List<Pelicula> _peliculas = [];
  List<String> _categorias = [];

  /// Lista completa de películas cargadas.
  List<Pelicula> get peliculas => _peliculas;

  /// Lista de categorías disponibles.
  List<String> get categorias => _categorias;

  /// Carga los datos desde el archivo JSON en assets.
  Future<void> cargarDatos() async {
    try {
      final String respuesta =
          await rootBundle.loadString('assets/data/movies_mock.json');
      final datos = json.decode(respuesta);

      if (datos['movies'] != null) {
        _peliculas = (datos['movies'] as List)
            .map((i) => Pelicula.desdeJson(i))
            .toList();
      }
      if (datos['categories'] != null) {
        _categorias = List<String>.from(datos['categories'] as List);
      }
    } catch (e) {
      debugPrint('Error cargando datos: $e');
    }
  }

  /// Obtiene las películas que son tendencia.
  List<Pelicula> obtenerTendencias() {
    return _peliculas.where((p) => p.esTendencia).toList();
  }

  /// Filtra películas por categoría.
  List<Pelicula> obtenerPorCategoria(String categoria) {
    if (categoria.toLowerCase() == 'todos') {
      return _peliculas;
    }
    if (categoria.toLowerCase() == 'tendencias') {
      return obtenerTendencias();
    }
    if (categoria.toLowerCase() == 'estrenos') {
      final ahora = DateTime.now();
      return _peliculas
          .where((p) => ahora.difference(p.fechaEstreno).inDays < 30)
          .toList();
    }

    return _peliculas
        .where((p) => p.generos
            .any((g) => g.toLowerCase() == categoria.toLowerCase()))
        .toList();
  }

  /// Obtiene películas ordenadas por mayor puntuación.
  List<Pelicula> obtenerMejorPuntuadas() {
    final ordenadas = List<Pelicula>.from(_peliculas);
    ordenadas.sort((a, b) => b.puntuacion.compareTo(a.puntuacion));
    return ordenadas;
  }

  /// Obtiene la película destacada (la de mayor puntuación que sea tendencia).
  Pelicula? obtenerDestacada() {
    final tendencias = obtenerTendencias();
    if (tendencias.isEmpty) return _peliculas.isNotEmpty ? _peliculas.first : null;
    tendencias.sort((a, b) => b.puntuacion.compareTo(a.puntuacion));
    return tendencias.first;
  }

  /// Obtiene películas relacionadas por género.
  List<Pelicula> obtenerRelacionadas(Pelicula pelicula, {int limite = 4}) {
    return _peliculas
        .where((p) =>
            p.id != pelicula.id &&
            p.generos.any((g) => pelicula.generos.contains(g)))
        .take(limite)
        .toList();
  }
}
