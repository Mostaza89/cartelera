import 'package:flutter/material.dart';
import 'package:cartelera_cine/datos/repositorio_peliculas.dart';
import 'package:cartelera_cine/modelos/pelicula.dart';
import 'package:cartelera_cine/modelos/reserva.dart';
import 'package:cartelera_cine/tema/tema_app.dart';
import 'package:cartelera_cine/utilidades/responsive_layout.dart';
import 'package:cartelera_cine/pantallas/pantalla_asientos.dart';

/// ============================================================
/// PantallaDetalle — Vista detallada de una película.
/// Muestra backdrop, poster flotante, info, sinopsis y relacionadas.
/// ============================================================
class PantallaDetalle extends StatelessWidget {
  final Pelicula pelicula;
  final RepositorioPeliculas repositorio;
  final ValueChanged<Reserva>? alConfirmarReserva;

  const PantallaDetalle({
    super.key,
    required this.pelicula,
    required this.repositorio,
    this.alConfirmarReserva,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TemaApp.fondoPrincipal,
      body: esMovil(context) || esTablet(context)
          ? _buildLayoutMovil(context)
          : _buildLayoutEscritorio(context),
    );
  }

  // ─── LAYOUT MÓVIL / TABLET ───────────────────────────────
  Widget _buildLayoutMovil(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // AppBar con backdrop
        SliverAppBar(
          expandedHeight: 300,
          pinned: true,
          backgroundColor: TemaApp.fondoPrincipal,
          leading: _buildBotonVolver(context),
          actions: [
            _buildBotonCircular(Icons.share_rounded, () {}),
            const SizedBox(width: 8),
            _buildBotonCircular(Icons.favorite_rounded, () {},
                color: TemaApp.acento),
            const SizedBox(width: 12),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  pelicula.urlFondo,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      Container(color: TemaApp.superficie),
                ),
                // Gradiente inferior
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        TemaApp.fondoPrincipal.withValues(alpha: 0.9),
                        TemaApp.fondoPrincipal,
                      ],
                      stops: const [0.3, 0.8, 1.0],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Contenido
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: _buildContenidoDetalle(context, esMovilLayout: true),
          ),
        ),
      ],
    );
  }

  // ─── LAYOUT ESCRITORIO ────────────────────────────────────
  Widget _buildLayoutEscritorio(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // ─── Backdrop grande ───
          Stack(
            clipBehavior: Clip.none,
            children: [
              // Imagen backdrop
              SizedBox(
                height: 400,
                width: double.infinity,
                child: Image.network(
                  pelicula.urlFondo,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      Container(color: TemaApp.superficie),
                ),
              ),
              // Gradiente
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        TemaApp.fondoPrincipal.withValues(alpha: 0.6),
                        TemaApp.fondoPrincipal,
                      ],
                      stops: const [0.2, 0.7, 1.0],
                    ),
                  ),
                ),
              ),
              // AppBar
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    child: Row(
                      children: [
                        _buildBotonVolver(context),
                        const SizedBox(width: 12),
                        Text(
                          'Detalle de Película',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const Spacer(),
                        _buildBotonCircular(Icons.share_rounded, () {}),
                        const SizedBox(width: 12),
                        _buildBotonCircular(Icons.favorite_rounded, () {},
                            color: TemaApp.acento),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          // ─── Contenido principal (poster + info) ───
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Transform.translate(
              offset: const Offset(0, -80),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Poster flotante
                  Hero(
                    tag: 'poster_${pelicula.id}',
                    child: Container(
                      width: 220,
                      height: 320,
                      decoration: BoxDecoration(
                        borderRadius: TemaApp.bordeRedondeado16,
                        boxShadow: TemaApp.sombraCard,
                        border: Border.all(
                          color: TemaApp.bordeSutil,
                          width: 2,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: TemaApp.bordeRedondeado16,
                        child: Image.network(
                          pelicula.urlPoster,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            color: TemaApp.superficie,
                            child: const Icon(Icons.movie_outlined,
                                color: TemaApp.textoSecundario, size: 60),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 40),
                  // Info a la derecha
                  Expanded(
                    child: _buildContenidoDetalle(context,
                        esMovilLayout: false),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── CONTENIDO REUTILIZABLE ─────────────────────────────
  Widget _buildContenidoDetalle(BuildContext context,
      {required bool esMovilLayout}) {
    final relacionadas = repositorio.obtenerRelacionadas(pelicula);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Título
        Text(
          pelicula.titulo,
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                fontSize: esMovilLayout ? 28 : 36,
                height: 1.15,
              ),
        ),
        const SizedBox(height: 10),

        // Director • Duración • Rating
        Row(
          children: [
            Text(
              pelicula.director,
              style: const TextStyle(
                color: TemaApp.acento,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 12),
            Text('•',
                style: TextStyle(
                    color: TemaApp.textoSecundario.withValues(alpha: 0.5))),
            const SizedBox(width: 12),
            Text(
              '${pelicula.duracion} min',
              style: const TextStyle(
                  color: TemaApp.textoSecundario, fontSize: 14),
            ),
            const SizedBox(width: 12),
            Text('•',
                style: TextStyle(
                    color: TemaApp.textoSecundario.withValues(alpha: 0.5))),
            const SizedBox(width: 12),
            const Icon(Icons.star_rounded,
                color: TemaApp.amarilloRating, size: 16),
            const SizedBox(width: 4),
            Text(
              '${pelicula.puntuacion}% Rating',
              style: const TextStyle(
                color: TemaApp.amarilloRating,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Tags de género
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: pelicula.generos.map((genero) {
            return Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                border: Border.all(
                  color: TemaApp.acento.withValues(alpha: 0.4),
                ),
                borderRadius: TemaApp.bordeRedondeado24,
              ),
              child: Text(
                genero,
                style: const TextStyle(
                  color: TemaApp.acentoClaro,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 28),

        // Botones "Comprar Entradas" y "Ver Horarios"
        Row(
          children: [
            Expanded(
              flex: 3,
              child: SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () => _navegarAAsientos(context),
                  icon: const Icon(Icons.confirmation_number_rounded,
                      size: 20),
                  label: const Text('Comprar Entradas',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: TemaApp.acento,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: TemaApp.bordeRedondeado16,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.schedule_rounded,
                    size: 20),
                label: const Text('Horarios'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: TemaApp.textoPrimario,
                  side:
                      const BorderSide(color: TemaApp.bordeSutil, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: TemaApp.bordeRedondeado16,
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 36),

        // ─── Sinopsis y Relacionadas ───
        esMovilLayout
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSeccionSinopsis(context),
                  const SizedBox(height: 32),
                  _buildInfoCards(context),
                  const SizedBox(height: 32),
                  if (relacionadas.isNotEmpty)
                    _buildSeccionRelacionadas(context, relacionadas),
                  const SizedBox(height: 40),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sinopsis (izquierda)
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSeccionSinopsis(context),
                        const SizedBox(height: 28),
                        _buildInfoCards(context),
                      ],
                    ),
                  ),
                  const SizedBox(width: 40),
                  // Relacionadas (derecha)
                  if (relacionadas.isNotEmpty)
                    Expanded(
                      flex: 2,
                      child: _buildSeccionRelacionadas(
                          context, relacionadas),
                    ),
                ],
              ),
        if (!esMovilLayout) const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildSeccionSinopsis(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Sinopsis',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontSize: 20),
            ),
            const SizedBox(width: 8),
            Container(
              width: 32,
              height: 3,
              decoration: BoxDecoration(
                color: TemaApp.acento,
                borderRadius: TemaApp.bordeRedondeado4,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          pelicula.sinopsis,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                height: 1.7,
                color: TemaApp.textoSecundario.withValues(alpha: 0.9),
              ),
        ),
      ],
    );
  }

  Widget _buildInfoCards(BuildContext context) {
    return Row(
      children: [
        _buildInfoCard(context, 'DIRECTOR', pelicula.director),
        const SizedBox(width: 12),
        _buildInfoCard(context, 'AÑO', pelicula.anio.toString()),
        const SizedBox(width: 12),
        _buildInfoCard(context, 'IDIOMA', pelicula.idioma),
      ],
    );
  }

  Widget _buildInfoCard(BuildContext context, String label, String valor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: TemaApp.superficie.withValues(alpha: 0.7),
          borderRadius: TemaApp.bordeRedondeado12,
          border: Border.all(color: TemaApp.bordeSutil),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    letterSpacing: 1.5,
                    fontSize: 10,
                    color: TemaApp.acento,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              valor,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontSize: 15),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeccionRelacionadas(
      BuildContext context, List<Pelicula> relacionadas) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Relacionadas',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontSize: 20),
            ),
            const SizedBox(width: 8),
            Container(
              width: 32,
              height: 3,
              decoration: BoxDecoration(
                color: TemaApp.acento,
                borderRadius: TemaApp.bordeRedondeado4,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...relacionadas.take(3).map((rel) {
          return _buildTarjetaRelacionada(context, rel);
        }),
      ],
    );
  }

  Widget _buildTarjetaRelacionada(BuildContext context, Pelicula rel) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => PantallaDetalle(
                  pelicula: rel,
                  repositorio: repositorio,
                ),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: TemaApp.superficie.withValues(alpha: 0.5),
              borderRadius: TemaApp.bordeRedondeado12,
              border: Border.all(color: TemaApp.bordeSutil),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: TemaApp.bordeRedondeado8,
                  child: Image.network(
                    rel.urlPoster,
                    width: 50,
                    height: 65,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 50,
                      height: 65,
                      color: TemaApp.superficie,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rel.titulo,
                        style: const TextStyle(
                          color: TemaApp.textoPrimario,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        rel.generos.take(2).join(', '),
                        style: const TextStyle(
                          color: TemaApp.textoSecundario,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _navegarAAsientos(BuildContext context) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            PantallaAsientos(
              pelicula: pelicula,
              alConfirmarReserva: alConfirmarReserva,
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          final tween = Tween(begin: begin, end: end)
              .chain(CurveTween(curve: Curves.easeOut));
          return SlideTransition(
              position: animation.drive(tween), child: child);
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  Widget _buildBotonVolver(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back_ios_new_rounded,
          color: TemaApp.textoPrimario, size: 20),
      onPressed: () => Navigator.pop(context),
    );
  }

  Widget _buildBotonCircular(IconData icono, VoidCallback alPresionar,
      {Color? color}) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color?.withValues(alpha: 0.2) ??
            TemaApp.superficie.withValues(alpha: 0.8),
        border: Border.all(
          color: color?.withValues(alpha: 0.5) ?? TemaApp.bordeSutil,
        ),
      ),
      child: IconButton(
        icon: Icon(icono, size: 18),
        color: color ?? TemaApp.textoPrimario,
        onPressed: alPresionar,
        padding: EdgeInsets.zero,
      ),
    );
  }
}
