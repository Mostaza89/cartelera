import 'package:flutter/material.dart';
import 'package:cartelera_cine/datos/repositorio_dulceria.dart';
import 'package:cartelera_cine/modelos/producto_dulceria.dart';
import 'package:cartelera_cine/modelos/item_carrito.dart';
import 'package:cartelera_cine/tema/tema_app.dart';
import 'package:cartelera_cine/utilidades/responsive_layout.dart';
import 'package:cartelera_cine/widgets/tarjeta_producto.dart';
import 'package:cartelera_cine/widgets/carrito_lateral.dart';

/// ============================================================
/// PantallaDulceria — Menú de dulcería "The Candy Bar".
/// Grid de productos con carrito lateral y filtros por categoría.
/// ============================================================
class PantallaDulceria extends StatefulWidget {
  final RepositorioDulceria repositorio;
  final String busqueda;
  final ValueChanged<int>? alCambiarCarrito;
  final ValueChanged<double>? alConfirmarCompra;

  const PantallaDulceria({
    super.key,
    required this.repositorio,
    this.busqueda = '',
    this.alCambiarCarrito,
    this.alConfirmarCompra,
  });

  @override
  State<PantallaDulceria> createState() => _PantallaDulceriaState();
}

class _PantallaDulceriaState extends State<PantallaDulceria> {
  String _categoriaSeleccionada = 'Todos';
  final List<ItemCarrito> _carrito = [];
  bool _mostrarCarritoMovil = false;

  List<ProductoDulceria> get _productosFiltrados {
    List<ProductoDulceria> resultado =
        widget.repositorio.obtenerPorCategoria(_categoriaSeleccionada);

    // Aplicar búsqueda global
    final termino = widget.busqueda.toLowerCase();
    if (termino.isNotEmpty) {
      resultado = resultado.where((p) {
        return p.nombre.toLowerCase().contains(termino) ||
            p.categoria.toLowerCase().contains(termino) ||
            p.descripcion.toLowerCase().contains(termino);
      }).toList();
    }

    return resultado;
  }

  int get _totalItemsCarrito =>
      _carrito.fold(0, (total, item) => total + item.cantidad);

  double get _totalPrecioCarrito =>
      _carrito.fold(0.0, (total, item) => total + item.subtotal);

  void _agregarAlCarrito(ProductoDulceria producto) {
    setState(() {
      final existente = _carrito.indexWhere(
          (item) => item.producto.id == producto.id);
      if (existente >= 0) {
        _carrito[existente].incrementar();
      } else {
        _carrito.add(ItemCarrito(producto: producto));
      }
    });
    _reportarCarrito();
  }

  void _incrementar(ItemCarrito item) {
    setState(() => item.incrementar());
    _reportarCarrito();
  }

  void _decrementar(ItemCarrito item) {
    setState(() {
      if (item.cantidad <= 1) {
        _carrito.removeWhere((i) => i.producto.id == item.producto.id);
      } else {
        item.decrementar();
      }
    });
    _reportarCarrito();
  }

  void _eliminar(ItemCarrito item) {
    setState(() {
      _carrito.removeWhere((i) => i.producto.id == item.producto.id);
    });
    _reportarCarrito();
  }

  void _confirmarOrden() {
    if (_carrito.isEmpty) return;

    // Calcular total con 8% tax y reportar al estado global
    final totalConTax = _totalPrecioCarrito * 1.08;
    widget.alConfirmarCompra?.call(totalConTax);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ ¡Orden confirmada! Total: \$${totalConTax.toStringAsFixed(2)} — Recoge en Counter 4.'),
        backgroundColor: TemaApp.verdeConfirmacion,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: TemaApp.bordeRedondeado12,
        ),
      ),
    );
    setState(() => _carrito.clear());
    _reportarCarrito();
  }

  /// Reporta la cantidad de items al main para el badge del nav
  void _reportarCarrito() {
    widget.alCambiarCarrito?.call(_totalItemsCarrito);
  }

  @override
  Widget build(BuildContext context) {
    final movil = esMovil(context);

    return Scaffold(
      backgroundColor: TemaApp.fondoPrincipal,
      // FAB para ver carrito en móvil
      floatingActionButton: movil && _carrito.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () =>
                  setState(() => _mostrarCarritoMovil = !_mostrarCarritoMovil),
              backgroundColor: TemaApp.acento,
              icon: const Icon(Icons.shopping_bag_rounded, color: Colors.white),
              label: Text(
                '$_totalItemsCarrito items',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w700),
              ),
            )
          : null,
      body: Stack(
        children: [
          Row(
            children: [
              // ─── Contenido principal ───
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    // Header "The Candy Bar"
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          movil ? 16 : 32, movil ? 16 : 32, movil ? 16 : 32, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'The Candy Bar',
                              style: Theme.of(context)
                                  .textTheme
                                  .displayLarge
                                  ?.copyWith(fontSize: movil ? 24 : 32),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Complete your movie experience with our fresh snacks.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),

                    // ─── Chips de categoría ───
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: movil ? 16 : 32, vertical: 16),
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children:
                              widget.repositorio.categorias.map((cat) {
                            final esActivo =
                                _categoriaSeleccionada == cat;
                            return GestureDetector(
                              onTap: () => setState(
                                  () => _categoriaSeleccionada = cat),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 10),
                                decoration: BoxDecoration(
                                  color: esActivo
                                      ? TemaApp.acento
                                      : Colors.transparent,
                                  borderRadius: TemaApp.bordeRedondeado24,
                                  border: Border.all(
                                    color: esActivo
                                        ? TemaApp.acento
                                        : TemaApp.bordeSutil,
                                  ),
                                ),
                                child: Text(
                                  cat,
                                  style: TextStyle(
                                    color: esActivo
                                        ? Colors.white
                                        : TemaApp.textoSecundario,
                                    fontWeight: esActivo
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),

                    // ─── Grid de productos ───
                    SliverPadding(
                      padding: EdgeInsets.symmetric(
                        horizontal: movil ? 16 : 32, vertical: 8),
                      sliver: SliverGrid(
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: movil ? 2 : (esTablet(context) ? 2 : 3),
                          childAspectRatio: 0.7,
                          crossAxisSpacing: movil ? 12 : 20,
                          mainAxisSpacing: movil ? 12 : 20,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            return TarjetaProducto(
                              producto: _productosFiltrados[index],
                              alAgregar: () => _agregarAlCarrito(
                                  _productosFiltrados[index]),
                            );
                          },
                          childCount: _productosFiltrados.length,
                        ),
                      ),
                    ),

                    // ─── Sección "Popular Sweets" ───
                    SliverToBoxAdapter(
                      child: _buildPopularSweets(movil),
                    ),

                    // ─── Footer ───
                    SliverToBoxAdapter(
                      child: _buildFooter(),
                    ),
                  ],
                ),
              ),

              // ─── Carrito lateral (solo escritorio) ───
              if (!movil)
                SingleChildScrollView(
                  child: CarritoLateral(
                    items: _carrito,
                    alConfirmar: _confirmarOrden,
                    alIncrementar: _incrementar,
                    alDecrementar: _decrementar,
                    alEliminar: _eliminar,
                  ),
                ),
            ],
          ),

          // ─── Bottom sheet del carrito (móvil) ───
          if (movil && _mostrarCarritoMovil)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Material(
                child: CarritoLateral(
                  items: _carrito,
                  alConfirmar: () {
                    _confirmarOrden();
                    setState(() => _mostrarCarritoMovil = false);
                  },
                  alIncrementar: _incrementar,
                  alDecrementar: _decrementar,
                  alEliminar: _eliminar,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPopularSweets(bool movil) {
    final populares = widget.repositorio.obtenerMasVendidos();
    if (populares.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        movil ? 16 : 32, 32, movil ? 16 : 32, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Popular Sweets',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontSize: 20),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 130,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: widget.repositorio.productos.take(4).length,
              itemBuilder: (context, index) {
                final prod = widget.repositorio.productos[index];
                return Container(
                  width: 100,
                  margin: const EdgeInsets.only(right: 20),
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: TemaApp.bordeRedondeado12,
                        child: Image.network(
                          prod.imagenUrl,
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                            width: 80,
                            height: 80,
                            color: TemaApp.superficie,
                            child: const Icon(Icons.fastfood_rounded,
                                color: TemaApp.textoSecundario, size: 30),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        prod.nombre,
                        style: const TextStyle(
                          color: TemaApp.textoPrimario,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '\$${prod.precio.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: TemaApp.acento,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      margin: const EdgeInsets.only(top: 32),
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      decoration: const BoxDecoration(
        color: TemaApp.superficie,
        border: Border(
          top: BorderSide(color: TemaApp.bordeSutil),
        ),
      ),
      child: Row(
        children: [
          // Logo
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: TemaApp.acento,
              borderRadius: TemaApp.bordeRedondeado8,
            ),
            child: const Icon(Icons.movie_creation_rounded,
                color: Colors.white, size: 14),
          ),
          const SizedBox(width: 8),
          const Text(
            'CineBox v3',
            style: TextStyle(
              color: TemaApp.textoPrimario,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          const Text(
            '© 2024 CineBox Entertainment. All rights reserved.',
            style: TextStyle(color: TemaApp.textoSecundario, fontSize: 12),
          ),
          const Spacer(),
          ..._buildFooterLinks(),
        ],
      ),
    );
  }

  List<Widget> _buildFooterLinks() {
    return ['Privacy', 'Terms', 'Help'].map((link) {
      return Padding(
        padding: const EdgeInsets.only(left: 16),
        child: Text(
          link,
          style: const TextStyle(
            color: TemaApp.textoSecundario,
            fontSize: 12,
          ),
        ),
      );
    }).toList();
  }
}
