import 'package:cartelera_cine/modelos/producto_dulceria.dart';

// Modelo: ItemCarrito
// Representa un producto agregado al carrito de dulcería.

class ItemCarrito {
  final ProductoDulceria producto;
  int cantidad;

  ItemCarrito({
    required this.producto,
    this.cantidad = 1,
  });

  /// Precio total de este item (precio × cantidad).
  double get subtotal => producto.precio * cantidad;

  /// Incrementa la cantidad en 1.
  void incrementar() => cantidad++;

  /// Decrementa la cantidad (mínimo 1).
  void decrementar() {
    if (cantidad > 1) cantidad--;
  }
}
