import 'package:flutter/material.dart';
import 'package:cartelera_cine/modelos/usuario.dart';
import 'package:cartelera_cine/modelos/reserva.dart';
import 'package:cartelera_cine/tema/tema_app.dart';
import 'package:cartelera_cine/utilidades/responsive_layout.dart';
import 'package:cartelera_cine/widgets/tarjeta_ticket.dart';
import 'package:cartelera_cine/datos/repositorio_peliculas.dart';

/// ============================================================
/// PantallaPerfil — "My Bookings" con perfil, tickets y historial.
/// Panel izquierdo con avatar/stats, derecho con tickets.
/// ============================================================
class PantallaPerfil extends StatelessWidget {
  final Usuario usuario;
  final List<Reserva> reservas;
  final RepositorioPeliculas repositorioPeliculas;
  final VoidCallback alCerrarSesion;

  const PantallaPerfil({
    super.key,
    required this.usuario,
    required this.reservas,
    required this.repositorioPeliculas,
    required this.alCerrarSesion,
  });

  @override
  Widget build(BuildContext context) {
    final movil = esMovil(context);

    if (movil) {
      return _buildLayoutMovil(context);
    }
    return _buildLayoutEscritorio(context);
  }

  Widget _buildLayoutEscritorio(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ─── Panel izquierdo: Perfil ───
          SizedBox(width: 300, child: _buildPanelPerfil(context)),
          const SizedBox(width: 32),
          // ─── Panel derecho: Tickets + Historial ───
          Expanded(child: _buildPanelTickets(context)),
        ],
      ),
    );
  }

  Widget _buildLayoutMovil(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildPanelPerfil(context),
          const SizedBox(height: 24),
          _buildPanelTickets(context),
        ],
      ),
    );
  }

  // ─── PANEL DE PERFIL ──────────────────────────────────────
  Widget _buildPanelPerfil(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: TemaApp.superficie,
        borderRadius: TemaApp.bordeRedondeado24,
        border: Border.all(color: TemaApp.bordeSutil),
      ),
      child: Column(
        children: [
          // Avatar
          Stack(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: TemaApp.fondoPrincipal,
                child: Icon(Icons.person_rounded,
                    color: TemaApp.textoSecundario.withValues(alpha: 0.5),
                    size: 60),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: TemaApp.acento,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.edit_rounded,
                      color: Colors.white, size: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Nombre
          Text(
            usuario.nombre,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            usuario.membresia,
            style: const TextStyle(
              color: TemaApp.acento,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),

          // Stats
          Row(
            children: [
              _buildStatCard(
                  context, '${usuario.peliculasVistas}', 'WATCHED'),
              const SizedBox(width: 12),
              _buildStatCard(context, '${usuario.puntos}', 'POINTS'),
            ],
          ),
          const SizedBox(height: 24),

          // Menú
          _buildOpcionMenu(
              Icons.confirmation_number_rounded, 'My Tickets', true),
          _buildOpcionMenu(
              Icons.history_rounded, 'Watch History', false),
          _buildOpcionMenu(
              Icons.favorite_rounded, 'Watchlist', false),
          _buildOpcionMenu(
              Icons.payment_rounded, 'Payment Methods', false),

          const SizedBox(height: 16),
          // Cerrar sesión
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: alCerrarSesion,
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Cerrar Sesión'),
              style: OutlinedButton.styleFrom(
                foregroundColor: TemaApp.badgeRojo,
                side: BorderSide(
                    color: TemaApp.badgeRojo.withValues(alpha: 0.3)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: TemaApp.bordeRedondeado12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String valor, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: TemaApp.fondoPrincipal,
          borderRadius: TemaApp.bordeRedondeado12,
          border: Border.all(color: TemaApp.bordeSutil),
        ),
        child: Column(
          children: [
            Text(
              valor,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: TemaApp.textoSecundario,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOpcionMenu(IconData icono, String texto, bool activa) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: activa ? TemaApp.acento : Colors.transparent,
        borderRadius: TemaApp.bordeRedondeado12,
      ),
      child: Row(
        children: [
          Icon(icono,
              size: 20,
              color: activa ? Colors.white : TemaApp.textoSecundario),
          const SizedBox(width: 12),
          Text(
            texto,
            style: TextStyle(
              color: activa ? Colors.white : TemaApp.textoSecundario,
              fontSize: 14,
              fontWeight: activa ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ─── PANEL DE TICKETS ─────────────────────────────────────
  Widget _buildPanelTickets(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ─── Upcoming Tickets ───
        Row(
          children: [
            Text(
              'Upcoming Tickets',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(width: 12),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: TemaApp.verdeConfirmacion,
                borderRadius: TemaApp.bordeRedondeado8,
              ),
              child: Text(
                '${reservas.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () {},
              child: const Text(
                'View All',
                style: TextStyle(
                  color: TemaApp.acento,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Tarjetas de tickets
        if (reservas.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.confirmation_number_outlined,
                      color: TemaApp.textoSecundario.withValues(alpha: 0.3),
                      size: 60),
                  const SizedBox(height: 12),
                  const Text(
                    'No tienes tickets pendientes.',
                    style: TextStyle(
                        color: TemaApp.textoSecundario, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '¡Compra entradas en la cartelera!',
                    style: TextStyle(
                        color: TemaApp.textoSecundario, fontSize: 13),
                  ),
                ],
              ),
            ),
          )
        else
          ...reservas.map((r) => TarjetaTicket(reserva: r)),

        const SizedBox(height: 32),

        // ─── Recent History ───
        Row(
          children: [
            Text(
              'Recent History',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            TextButton(
              onPressed: () {},
              child: const Text(
                'View All',
                style: TextStyle(
                  color: TemaApp.acento,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Posters de historial
        SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: repositorioPeliculas.peliculas.take(4).length,
            itemBuilder: (context, index) {
              final pelicula = repositorioPeliculas.peliculas[index];
              return Container(
                width: 130,
                margin: const EdgeInsets.only(right: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: TemaApp.bordeRedondeado12,
                      child: Image.network(
                        pelicula.urlPoster,
                        width: 130,
                        height: 160,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(
                          width: 130,
                          height: 160,
                          color: TemaApp.superficie,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      pelicula.titulo,
                      style: const TextStyle(
                        color: TemaApp.textoPrimario,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
