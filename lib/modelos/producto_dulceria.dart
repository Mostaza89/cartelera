// Modelo: ProductoDulceria
// Representa un producto del menú de dulcería/snacks del cine.

class ProductoDulceria {
  final String id;
  final String nombre;
  final String descripcion;
  final double precio;
  final String imagenUrl;
  final String categoria; // "Combos", "Popcorn", "Sodas & Drinks", "Candies"
  final bool esMasVendido;

  ProductoDulceria({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.precio,
    required this.imagenUrl,
    required this.categoria,
    this.esMasVendido = false,
  });

  /// Crea una instancia desde un mapa JSON.
  factory ProductoDulceria.desdeJson(Map<String, dynamic> json) {
    return ProductoDulceria(
      id: json['id'] as String? ?? '',
      nombre: json['name'] as String? ?? '',
      descripcion: json['description'] as String? ?? '',
      precio: (json['price'] as num?)?.toDouble() ?? 0.0,
      imagenUrl: json['imageUrl'] as String? ?? '',
      categoria: json['category'] as String? ?? '',
      esMasVendido: json['isBestSeller'] as bool? ?? false,
    );
  }
}
