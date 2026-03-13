import 'package:flutter/material.dart';
import 'package:cartelera_cine/modelos/item_carrito.dart';
import 'package:cartelera_cine/tema/tema_app.dart';

/// ============================================================
/// CarritoLateral — Panel "Your Tray" de dulcería.
/// Muestra items con +/-, subtotal, tax 8%, total y confirmar.
/// ============================================================
class CarritoLateral extends StatelessWidget {
  final List<ItemCarrito> items;
  final VoidCallback alConfirmar;
  final ValueChanged<ItemCarrito> alIncrementar;
  final ValueChanged<ItemCarrito> alDecrementar;
  final ValueChanged<ItemCarrito> alEliminar;

  const CarritoLateral({
    super.key,
    required this.items,
    required this.alConfirmar,
    required this.alIncrementar,
    required this.alDecrementar,
    required this.alEliminar,
  });

  double get _subtotal =>
      items.fold(0.0, (total, item) => total + item.subtotal);
  double get _impuesto => _subtotal * 0.08;
  double get _total => _subtotal + _impuesto;
  int get _totalItems =>
      items.fold(0, (total, item) => total + item.cantidad);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: TemaApp.superficie,
        borderRadius: TemaApp.bordeRedondeado24,
        border: Border.all(color: TemaApp.bordeSutil),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ─── Header ───
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Your Tray',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: TemaApp.acento,
                  borderRadius: TemaApp.bordeRedondeado8,
                ),
                child: Text(
                  '$_totalItems ITEMS',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // ─── Items del carrito ───
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.shopping_bag_outlined,
                        color: TemaApp.textoSecundario.withValues(alpha: 0.3),
                        size: 48),
                    const SizedBox(height: 12),
                    const Text(
                      'Tu bandeja está vacía',
                      style: TextStyle(
                          color: TemaApp.textoSecundario, fontSize: 14),
                    ),
                  ],
                ),
              ),
            )
          else
            ...items.map((item) => _buildItemCarrito(context, item)),

          if (items.isNotEmpty) ...[
            const Divider(color: TemaApp.bordeSutil, height: 32),

            // ─── Subtotal ───
            _buildFilaPrecio('Subtotal', '\$${_subtotal.toStringAsFixed(2)}'),
            const SizedBox(height: 8),
            _buildFilaPrecio('Tax (8%)', '\$${_impuesto.toStringAsFixed(2)}'),
            const SizedBox(height: 12),

            // ─── Total ───
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                ),
                Text(
                  '\$${_total.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ─── Botón Confirmar ───
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: alConfirmar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: TemaApp.acento,
                  shape: RoundedRectangleBorder(
                    borderRadius: TemaApp.bordeRedondeado24,
                  ),
                ),
                child: const Text(
                  'Confirm Order',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ─── Info recogida ───
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: TemaApp.textoSecundario.withValues(alpha: 0.4),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Collect at Counter 4',
                  style: TextStyle(
                    color: TemaApp.textoSecundario,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildItemCarrito(BuildContext context, ItemCarrito item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          // Mini imagen
          ClipRRect(
            borderRadius: TemaApp.bordeRedondeado8,
            child: Image.network(
              item.producto.imagenUrl,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 48,
                height: 48,
                color: TemaApp.fondoPrincipal,
                child: const Icon(Icons.fastfood_rounded,
                    color: TemaApp.textoSecundario, size: 20),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Info y controles
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.producto.nombre,
                  style: const TextStyle(
                    color: TemaApp.textoPrimario,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                // Controles de cantidad
                Row(
                  children: [
                    _buildBotonCantidad(
                        Icons.remove, () => alDecrementar(item)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        '${item.cantidad}',
                        style: const TextStyle(
                          color: TemaApp.textoPrimario,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _buildBotonCantidad(
                        Icons.add, () => alIncrementar(item)),
                  ],
                ),
              ],
            ),
          ),

          // Precio y eliminar
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              GestureDetector(
                onTap: () => alEliminar(item),
                child: const Icon(Icons.close,
                    color: TemaApp.textoSecundario, size: 16),
              ),
              const SizedBox(height: 8),
              Text(
                '\$${item.subtotal.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: TemaApp.textoPrimario,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBotonCantidad(IconData icono, VoidCallback alPresionar) {
    return GestureDetector(
      onTap: alPresionar,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: TemaApp.fondoPrincipal,
          borderRadius: TemaApp.bordeRedondeado4,
          border: Border.all(color: TemaApp.bordeSutil),
        ),
        child: Icon(icono, color: TemaApp.acento, size: 14),
      ),
    );
  }

  Widget _buildFilaPrecio(String label, String valor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(
                color: TemaApp.textoSecundario, fontSize: 13)),
        Text(valor,
            style: const TextStyle(
                color: TemaApp.textoPrimario, fontSize: 13)),
      ],
    );
  }
}
