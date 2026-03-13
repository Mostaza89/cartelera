import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:cartelera_cine/modelos/producto_dulceria.dart';

/// ============================================================
/// RepositorioDulceria
/// Carga productos de dulcería desde JSON y provee filtros.
/// ============================================================
class RepositorioDulceria {
  List<ProductoDulceria> _productos = [];
  List<String> _categorias = [];

  List<ProductoDulceria> get productos => _productos;
  List<String> get categorias => _categorias;

  /// Carga los datos desde el archivo JSON en assets.
  Future<void> cargarDatos() async {
    try {
      final String respuesta =
          await rootBundle.loadString('assets/data/dulceria_mock.json');
      final datos = json.decode(respuesta);

      if (datos['products'] != null) {
        _productos = (datos['products'] as List)
            .map((i) => ProductoDulceria.desdeJson(i))
            .toList();
      }
      if (datos['categories'] != null) {
        _categorias = List<String>.from(datos['categories'] as List);
      }
    } catch (e) {
      debugPrint('Error cargando datos de dulcería: $e');
    }
  }

  /// Filtra productos por categoría.
  List<ProductoDulceria> obtenerPorCategoria(String categoria) {
    if (categoria.toLowerCase() == 'todos') return _productos;
    return _productos
        .where((p) => p.categoria.toLowerCase() == categoria.toLowerCase())
        .toList();
  }

  /// Obtiene los productos más vendidos.
  List<ProductoDulceria> obtenerMasVendidos() {
    return _productos.where((p) => p.esMasVendido).toList();
  }
}
