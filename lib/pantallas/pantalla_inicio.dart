import 'package:flutter/material.dart';
import 'package:cartelera_cine/datos/repositorio_peliculas.dart';
import 'package:cartelera_cine/modelos/pelicula.dart';
import 'package:cartelera_cine/modelos/reserva.dart';
import 'package:cartelera_cine/modelos/usuario.dart';
import 'package:cartelera_cine/tema/tema_app.dart';
import 'package:cartelera_cine/utilidades/responsive_layout.dart';
import 'package:cartelera_cine/widgets/tarjeta_pelicula.dart';
import 'package:cartelera_cine/widgets/barra_lateral.dart';
import 'package:cartelera_cine/widgets/banner_destacado.dart';
import 'package:cartelera_cine/pantallas/pantalla_detalle.dart';

/// ============================================================
/// PantallaInicio — Home / Cartelera principal.
/// Buscador local funcional + filtros + banner + grid.
/// ============================================================
class PantallaInicio extends StatefulWidget {
  final RepositorioPeliculas repositorio;
  final ValueChanged<Reserva> alConfirmarReserva;
  final Usuario? usuarioActual;
  final VoidCallback alPresionarUsuario;

  const PantallaInicio({
    super.key,
    required this.repositorio,
    required this.alConfirmarReserva,
    this.usuarioActual,
    required this.alPresionarUsuario,
  });

  @override
  State<PantallaInicio> createState() => _PantallaInicioState();
}

class _PantallaInicioState extends State<PantallaInicio> {
  String _categoriaSeleccionada = 'Todos';
  final TextEditingController _buscarController = TextEditingController();
  String _busquedaLocal = '';

  @override
  void dispose() {
    _buscarController.dispose();
    super.dispose();
  }

  /// Combina filtro de categoría + búsqueda local + búsqueda global.
  List<Pelicula> get _peliculasFiltradas {
    // 1. Filtrar por categoría
    List<Pelicula> resultado =
        widget.repositorio.obtenerPorCategoria(_categoriaSeleccionada);

    // 2. Aplicar búsqueda
    final termino = _busquedaLocal.toLowerCase();

    if (termino.isNotEmpty) {
      resultado = resultado.where((p) {
        return p.titulo.toLowerCase().contains(termino) ||
            p.director.toLowerCase().contains(termino) ||
            p.generos.any((g) => g.toLowerCase().contains(termino));
      }).toList();
    }

    return resultado;
  }

  void _alSeleccionarCategoria(String categoria) {
    setState(() {
      _categoriaSeleccionada = categoria;
    });
  }

  void _navegarADetalle(Pelicula pelicula) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            PantallaDetalle(
          pelicula: pelicula,
          repositorio: widget.repositorio,
          alConfirmarReserva: widget.alConfirmarReserva,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final movil = esMovil(context);
    final peliculas = _peliculasFiltradas;

    return Scaffold(
      drawer: movil
          ? Drawer(
              backgroundColor: TemaApp.superficie,
              child: BarraLateral(
                categoriaSeleccionada: _categoriaSeleccionada,
                categorias: widget.repositorio.categorias,
                alSeleccionarCategoria: (cat) {
                  _alSeleccionarCategoria(cat);
                  Navigator.pop(context);
                },
                usuarioLogueado: widget.usuarioActual,
                alPresionarUsuario: widget.alPresionarUsuario,
              ),
            )
          : null,
      appBar: movil ? _buildAppBarMovil() : null,
      body: Row(
        children: [
          if (!movil)
            BarraLateral(
              categoriaSeleccionada: _categoriaSeleccionada,
              categorias: widget.repositorio.categorias,
              alSeleccionarCategoria: _alSeleccionarCategoria,
              usuarioLogueado: widget.usuarioActual,
              alPresionarUsuario: widget.alPresionarUsuario,
            ),
          Expanded(
            child: Column(
              children: [
                // Barra superior con buscador local (solo escritorio)
                if (!movil) _buildBarraSuperior(),
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(child: _buildEncabezado()),
                      SliverToBoxAdapter(child: _buildBannerDestacado()),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                              movil ? 16 : 32, 32, movil ? 16 : 32, 16),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _busquedaLocal.isNotEmpty
                                      ? 'Resultados de búsqueda (${peliculas.length})'
                                      : _categoriaSeleccionada == 'Todos'
                                          ? 'Todas las Películas'
                                          : _categoriaSeleccionada,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(fontSize: 20),
                                ),
                              ),
                              if (_busquedaLocal.isNotEmpty)
                                TextButton.icon(
                                  onPressed: () {
                                    _buscarController.clear();
                                    setState(() => _busquedaLocal = '');
                                  },
                                  icon: const Icon(Icons.close_rounded,
                                      size: 16, color: TemaApp.acento),
                                  label: const Text('Limpiar',
                                      style: TextStyle(
                                          color: TemaApp.acento, fontSize: 13)),
                                ),
                            ],
                          ),
                        ),
                      ),
                      _buildGridPeliculas(peliculas),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  AppBar _buildAppBarMovil() {
    return AppBar(
      title: Row(
        children: [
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
          const Text('CineBox'),
        ],
      ),
      actions: [
        // Búsqueda móvil — abre bottom sheet
        IconButton(
          icon: const Icon(Icons.search_rounded, color: TemaApp.textoPrimario),
          onPressed: () => _mostrarBusquedaMovil(),
        ),
        IconButton(
          icon: const Icon(Icons.notifications_none_rounded,
              color: TemaApp.textoPrimario),
          onPressed: () {},
        ),
      ],
    );
  }

  void _mostrarBusquedaMovil() {
    showModalBottomSheet(
      context: context,
      backgroundColor: TemaApp.superficie,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: TemaApp.fondoPrincipal,
                  borderRadius: TemaApp.bordeRedondeado12,
                  border: Border.all(color: TemaApp.bordeSutil),
                ),
                child: TextField(
                  autofocus: true,
                  onChanged: (texto) {
                    setState(() => _busquedaLocal = texto);
                  },
                  decoration: const InputDecoration(
                    hintText: 'Buscar por título, director o género...',
                    prefixIcon: Icon(Icons.search_rounded,
                        color: TemaApp.textoSecundario, size: 20),
                    border: InputBorder.none,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                  style: const TextStyle(
                      color: TemaApp.textoPrimario, fontSize: 14),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Buscar'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBarraSuperior() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
      color: TemaApp.fondoPrincipal,
      child: Row(
        children: [
          // Campo de búsqueda LOCAL funcional
          Expanded(
            flex: 2,
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: TemaApp.superficie,
                borderRadius: TemaApp.bordeRedondeado12,
                border: Border.all(color: TemaApp.bordeSutil),
              ),
              child: TextField(
                controller: _buscarController,
                onChanged: (texto) {
                  setState(() => _busquedaLocal = texto);
                },
                decoration: InputDecoration(
                  hintText: 'Buscar por título, director o género...',
                  prefixIcon: const Icon(Icons.search_rounded,
                      color: TemaApp.textoSecundario, size: 20),
                  suffixIcon: _busquedaLocal.isNotEmpty
                      ? GestureDetector(
                          onTap: () {
                            _buscarController.clear();
                            setState(() => _busquedaLocal = '');
                          },
                          child: const Icon(Icons.close_rounded,
                              color: TemaApp.textoSecundario, size: 18),
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                style: const TextStyle(
                    color: TemaApp.textoPrimario, fontSize: 14),
              ),
            ),
          ),
          const Spacer(flex: 2),
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded,
                color: TemaApp.textoSecundario),
            onPressed: () {},
          ),
          const SizedBox(width: 4),
          IconButton(
            icon: const Icon(Icons.settings_rounded,
                color: TemaApp.textoSecundario),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildEncabezado() {
    final movil = esMovil(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
          movil ? 16 : 32, movil ? 16 : 24, movil ? 16 : 32, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CineBox Explorar',
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge
                          ?.copyWith(fontSize: movil ? 24 : 32),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Explora las últimas tendencias y estrenos exclusivos.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              if (!movil) ...[
                const SizedBox(width: 16),
                _buildFiltrosRapidos(),
              ],
            ],
          ),
          if (movil) ...[
            const SizedBox(height: 16),
            _buildChipsCategoriasMovil(),
          ],
        ],
      ),
    );
  }

  Widget _buildFiltrosRapidos() {
    final filtros = ['Todos', '2024', 'Premios', 'Dobladas'];
    return Row(
      children: filtros.map((filtro) {
        final esActivo =
            filtro == 'Todos' && _categoriaSeleccionada == 'Todos';
        return Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: esActivo ? TemaApp.acento : Colors.transparent,
              border: Border.all(
                color: esActivo ? TemaApp.acento : TemaApp.bordeSutil,
              ),
              borderRadius: TemaApp.bordeRedondeado24,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  filtro,
                  style: TextStyle(
                    color: esActivo
                        ? TemaApp.textoPrimario
                        : TemaApp.textoSecundario,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: esActivo
                      ? TemaApp.textoPrimario
                      : TemaApp.textoSecundario,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildChipsCategoriasMovil() {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: widget.repositorio.categorias.length,
        itemBuilder: (context, index) {
          final cat = widget.repositorio.categorias[index];
          final esSeleccionada = cat == _categoriaSeleccionada;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(cat),
              selected: esSeleccionada,
              onSelected: (_) => _alSeleccionarCategoria(cat),
              backgroundColor: TemaApp.superficie,
              selectedColor: TemaApp.acento,
              labelStyle: TextStyle(
                color: esSeleccionada ? Colors.white : TemaApp.textoSecundario,
                fontWeight:
                    esSeleccionada ? FontWeight.bold : FontWeight.normal,
                fontSize: 13,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: TemaApp.bordeRedondeado24,
                side: BorderSide(
                  color:
                      esSeleccionada ? TemaApp.acento : TemaApp.bordeSutil,
                ),
              ),
              showCheckmark: false,
            ),
          );
        },
      ),
    );
  }

  Widget _buildBannerDestacado() {
    final destacada = widget.repositorio.obtenerDestacada();
    if (destacada == null) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: esMovil(context) ? 8 : 16),
      child: BannerDestacado(
        pelicula: destacada,
        alPresionar: () => _navegarADetalle(destacada),
      ),
    );
  }

  SliverPadding _buildGridPeliculas(List<Pelicula> peliculas) {
    // ─── Sin resultados ───
    if (peliculas.isEmpty) {
      return SliverPadding(
        padding: const EdgeInsets.all(40),
        sliver: SliverToBoxAdapter(
          child: Center(
            child: Column(
              children: [
                Icon(Icons.search_off_rounded,
                    color: TemaApp.textoSecundario.withValues(alpha: 0.3),
                    size: 80),
                const SizedBox(height: 16),
                Text(
                  _busquedaLocal.isNotEmpty
                      ? 'No se encontraron películas para "$_busquedaLocal".'
                      : 'No se encontraron películas en esta categoría.',
                  style: const TextStyle(
                      color: TemaApp.textoSecundario, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Intenta con otro término o categoría.',
                  style: TextStyle(
                      color: TemaApp.textoSecundario, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final movil = esMovil(context);
    final tablet = esTablet(context);
    int columnas = movil ? 2 : (tablet ? 3 : 5);
    final padding = movil ? 16.0 : 32.0;

    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: padding, vertical: 8),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columnas,
          childAspectRatio: 0.58,
          crossAxisSpacing: movil ? 16 : 24,
          mainAxisSpacing: movil ? 20 : 32,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            return TarjetaPelicula(
              pelicula: peliculas[index],
              alPresionar: () => _navegarADetalle(peliculas[index]),
            );
          },
          childCount: peliculas.length,
        ),
      ),
    );
  }
}
