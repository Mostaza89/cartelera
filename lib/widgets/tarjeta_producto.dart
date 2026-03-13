import 'package:flutter/material.dart';
import 'package:cartelera_cine/modelos/producto_dulceria.dart';
import 'package:cartelera_cine/tema/tema_app.dart';

/// ============================================================
/// TarjetaProducto — Card de producto de dulcería.
/// Muestra imagen, badge BEST SELLER, nombre, descripción,
/// precio y botón  "+ Add".
/// ============================================================
class TarjetaProducto extends StatefulWidget {
  final ProductoDulceria producto;
  final VoidCallback alAgregar;

  const TarjetaProducto({
    super.key,
    required this.producto,
    required this.alAgregar,
  });

  @override
  State<TarjetaProducto> createState() => _TarjetaProductoState();
}

class _TarjetaProductoState extends State<TarjetaProducto> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.translationValues(0, _hover ? -4 : 0, 0),
        decoration: BoxDecoration(
          color: TemaApp.superficie,
          borderRadius: TemaApp.bordeRedondeado16,
          border: Border.all(
            color: _hover ? TemaApp.acento.withValues(alpha: 0.5) : TemaApp.bordeSutil,
          ),
          boxShadow: _hover ? TemaApp.sombraAcento : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Imagen del producto ───
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16)),
                    child: Image.network(
                      widget.producto.imagenUrl,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      loadingBuilder: (ctx, child, progreso) {
                        if (progreso == null) return child;
                        return Container(
                          color: TemaApp.fondoPrincipal,
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: TemaApp.acento, strokeWidth: 2),
                          ),
                        );
                      },
                      errorBuilder: (ctx, err, st) => Container(
                        color: TemaApp.fondoPrincipal,
                        child: const Center(
                          child: Icon(Icons.fastfood_rounded,
                              color: TemaApp.textoSecundario, size: 40),
                        ),
                      ),
                    ),
                  ),
                  // Badge BEST SELLER
                  if (widget.producto.esMasVendido)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: TemaApp.acento,
                          borderRadius: TemaApp.bordeRedondeado8,
                        ),
                        child: const Text(
                          'BEST SELLER',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // ─── Info del producto ───
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.producto.nombre,
                      style: const TextStyle(
                        color: TemaApp.textoPrimario,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.producto.descripcion,
                      style: const TextStyle(
                        color: TemaApp.textoSecundario,
                        fontSize: 12,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '\$${widget.producto.precio.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: TemaApp.acento,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        GestureDetector(
                          onTap: widget.alAgregar,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: TemaApp.acento,
                              borderRadius: TemaApp.bordeRedondeado8,
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.add, color: Colors.white, size: 14),
                                SizedBox(width: 4),
                                Text(
                                  'Add',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
