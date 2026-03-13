import 'package:flutter/material.dart';
import 'package:cartelera_cine/tema/tema_app.dart';

/// ============================================================
/// BarraNavegacion — AppBar unificada estilo CineBox v3.
/// Tabs: Movies, Snacks, My Bookings + búsqueda funcional +
/// carrito con badge dinámico + avatar de usuario.
/// ============================================================
class BarraNavegacion extends StatefulWidget implements PreferredSizeWidget {
  final int tabActiva;
  final ValueChanged<int> alCambiarTab;
  final int itemsCarrito;

  const BarraNavegacion({
    super.key,
    required this.tabActiva,
    required this.alCambiarTab,
    this.itemsCarrito = 0,
  });

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  State<BarraNavegacion> createState() => _BarraNavegacionState();
}

class _BarraNavegacionState extends State<BarraNavegacion> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: TemaApp.superficie,
        border: Border(
          bottom: BorderSide(color: TemaApp.bordeSutil, width: 1),
        ),
      ),
      child: Row(
        children: [
          // ─── Logo CineBox ───
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: TemaApp.acento,
              borderRadius: TemaApp.bordeRedondeado8,
            ),
            child: const Icon(Icons.movie_creation_rounded,
                color: Colors.white, size: 18),
          ),
          const SizedBox(width: 10),
          Text(
            'CineBox',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
          ),
          Text(
            ' v3',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w400,
                  fontSize: 14,
                  color: TemaApp.textoSecundario,
                ),
          ),
          const SizedBox(width: 32),

          // ─── Tabs de navegación ───
          _buildTab(context, 'Movies', 0),
          _buildTab(context, 'Snacks', 1),
          _buildTab(context, 'My Bookings', 2),

          const Spacer(),

          // ─── Icono de carrito con badge dinámico ───
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_bag_outlined,
                    color: TemaApp.textoPrimario, size: 22),
                onPressed: () => widget.alCambiarTab(1),
              ),
              if (widget.itemsCarrito > 0)
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: TemaApp.acento,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${widget.itemsCarrito}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTab(BuildContext context, String texto, int indice) {
    final esActiva = widget.tabActiva == indice;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => widget.alCambiarTab(indice),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: esActiva ? TemaApp.acento : Colors.transparent,
                  width: 2,
                ),
              ),
            ),
            child: Text(
              texto,
              style: TextStyle(
                color: esActiva
                    ? TemaApp.textoPrimario
                    : TemaApp.textoSecundario,
                fontWeight: esActiva ? FontWeight.w700 : FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
