import 'package:flutter/material.dart';
import 'package:cartelera_cine/datos/repositorio_peliculas.dart';
import 'package:cartelera_cine/modelos/reserva.dart';
import 'package:cartelera_cine/tema/tema_app.dart';
import 'package:cartelera_cine/utilidades/responsive_layout.dart';

/// ============================================================
/// PantallaAdmin — Dashboard de administrador.
/// Stats dinámicos, tabla de reservas, capacidad de salas.
/// ============================================================
class PantallaAdmin extends StatelessWidget {
  final List<Reserva> reservas;
  final double ingresosDulceria;
  final RepositorioPeliculas repositorioPeliculas;
  final VoidCallback alCerrarSesion;

  const PantallaAdmin({
    super.key,
    required this.reservas,
    this.ingresosDulceria = 0.0,
    required this.repositorioPeliculas,
    required this.alCerrarSesion,
  });

  /// Ingresos por boletos + dulcería
  double get _ingresosBoleteria =>
      reservas.fold(0.0, (total, r) => total + r.precioTotal);

  double get _ingresosTotales => _ingresosBoleteria + ingresosDulceria;

  int get _asientosVendidos =>
      reservas.fold(0, (total, r) => total + r.asientosSeleccionados.length);

  int get _peliculasEnCartelera => repositorioPeliculas.peliculas.length;

  @override
  Widget build(BuildContext context) {
    final movil = esMovil(context);

    return Scaffold(
      backgroundColor: TemaApp.fondoPrincipal,
      appBar: AppBar(
        backgroundColor: TemaApp.superficie,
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
            const Text('CineBox Admin'),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: alCerrarSesion,
            icon: const Icon(Icons.logout_rounded,
                color: TemaApp.textoSecundario, size: 18),
            label: const Text(
              'Cerrar Sesión',
              style: TextStyle(color: TemaApp.textoSecundario, fontSize: 13),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(movil ? 16 : 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Título ───
            Text(
              'Dashboard',
              style: Theme.of(context)
                  .textTheme
                  .displayLarge
                  ?.copyWith(fontSize: movil ? 24 : 32),
            ),
            const SizedBox(height: 6),
            Text(
              'Resumen general del cine',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 28),

            // ─── Stats Cards ───
            movil
                ? Column(
                    children: [
                      _buildStatCard(context, 'Reservas Totales',
                          '${reservas.length}', Icons.confirmation_number_rounded,
                          TemaApp.acento),
                      const SizedBox(height: 12),
                      _buildStatCard(context, 'Ingresos Totales',
                          '\$${_ingresosTotales.toStringAsFixed(0)}',
                          Icons.attach_money_rounded, TemaApp.verdeConfirmacion),
                      const SizedBox(height: 12),
                      _buildStatCard(context, 'Asientos Vendidos',
                          '$_asientosVendidos', Icons.event_seat_rounded,
                          TemaApp.amarilloRating),
                      const SizedBox(height: 12),
                      _buildStatCard(context, 'Películas en Cartelera',
                          '$_peliculasEnCartelera', Icons.movie_rounded, TemaApp.acentoClaro),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(context, 'Reservas Totales',
                            '${reservas.length}',
                            Icons.confirmation_number_rounded, TemaApp.acento),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildStatCard(context, 'Ingresos Totales',
                            '\$${_ingresosTotales.toStringAsFixed(0)}',
                            Icons.attach_money_rounded,
                            TemaApp.verdeConfirmacion),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildStatCard(context, 'Asientos Vendidos',
                            '$_asientosVendidos', Icons.event_seat_rounded,
                            TemaApp.amarilloRating),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildStatCard(context, 'Películas',
                            '$_peliculasEnCartelera', Icons.movie_rounded, TemaApp.acentoClaro),
                      ),
                    ],
                  ),

            const SizedBox(height: 32),

            // ─── Tabla de Reservas ───
            Text(
              'Reservas Recientes',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontSize: 20),
            ),
            const SizedBox(height: 16),

            Container(
              decoration: BoxDecoration(
                color: TemaApp.superficie,
                borderRadius: TemaApp.bordeRedondeado16,
                border: Border.all(color: TemaApp.bordeSutil),
              ),
              child: reservas.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(40),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(Icons.inbox_rounded,
                                color: TemaApp.textoSecundario
                                    .withValues(alpha: 0.3),
                                size: 60),
                            const SizedBox(height: 12),
                            const Text(
                              'No hay reservas registradas todavía.',
                              style: TextStyle(
                                  color: TemaApp.textoSecundario,
                                  fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ClipRRect(
                      borderRadius: TemaApp.bordeRedondeado16,
                      child: DataTable(
                        headingRowColor:
                            WidgetStateProperty.all(TemaApp.fondoPrincipal),
                        dataRowColor:
                            WidgetStateProperty.all(TemaApp.superficie),
                        columns: const [
                          DataColumn(
                              label: Text('Código',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: TemaApp.acento))),
                          DataColumn(
                              label: Text('Película',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: TemaApp.acento))),
                          DataColumn(
                              label: Text('Horario',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: TemaApp.acento))),
                          DataColumn(
                              label: Text('Asientos',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: TemaApp.acento))),
                          DataColumn(
                              label: Text('Total',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: TemaApp.acento))),
                          DataColumn(
                              label: Text('Estado',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: TemaApp.acento))),
                        ],
                        rows: reservas.map((r) {
                          return DataRow(cells: [
                            DataCell(Text(r.codigo,
                                style: const TextStyle(
                                    color: TemaApp.verdeConfirmacion,
                                    fontWeight: FontWeight.w700))),
                            DataCell(Text(r.pelicula.titulo,
                                style: const TextStyle(
                                    color: TemaApp.textoPrimario))),
                            DataCell(Text(r.horario,
                                style: const TextStyle(
                                    color: TemaApp.textoSecundario))),
                            DataCell(Text(r.etiquetasAsientos,
                                style: const TextStyle(
                                    color: TemaApp.textoSecundario))),
                            DataCell(Text(
                                '\$${r.precioTotal.toStringAsFixed(0)}',
                                style: const TextStyle(
                                    color: TemaApp.textoPrimario,
                                    fontWeight: FontWeight.w600))),
                            DataCell(Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: TemaApp.verdeConfirmacion
                                    .withValues(alpha: 0.15),
                                borderRadius: TemaApp.bordeRedondeado4,
                              ),
                              child: const Text('Confirmada',
                                  style: TextStyle(
                                      color: TemaApp.verdeConfirmacion,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700)),
                            )),
                          ]);
                        }).toList(),
                      ),
                    ),
            ),

            const SizedBox(height: 32),

            // ─── Capacidad de salas ───
            Text(
              'Capacidad de Salas',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontSize: 20),
            ),
            const SizedBox(height: 16),

            movil
                ? Column(
                    children: _buildSalaCards(context),
                  )
                : Row(
                    children: _buildSalaCards(context)
                        .map((w) => Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(right: 12),
                                child: w,
                              ),
                            ))
                        .toList(),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String label, String valor,
      IconData icono, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: TemaApp.superficie,
        borderRadius: TemaApp.bordeRedondeado16,
        border: Border.all(color: TemaApp.bordeSutil),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: TemaApp.bordeRedondeado12,
            ),
            child: Icon(icono, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                    color: TemaApp.textoSecundario, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Text(
                valor,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSalaCards(BuildContext context) {
    final salas = [
      {'nombre': 'IMAX Screen 1', 'capacidad': 150, 'ocupado': 87},
      {'nombre': 'Screen 2 - 2D', 'capacidad': 120, 'ocupado': 45},
      {'nombre': 'Screen 3 - 3D', 'capacidad': 100, 'ocupado': 92},
      {'nombre': 'Sala VIP', 'capacidad': 40, 'ocupado': 38},
    ];

    return salas.map((sala) {
      final capacidad = sala['capacidad'] as int;
      final ocupado = sala['ocupado'] as int;
      final porcentaje = (ocupado / capacidad);

      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: TemaApp.superficie,
          borderRadius: TemaApp.bordeRedondeado12,
          border: Border.all(color: TemaApp.bordeSutil),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              sala['nombre'] as String,
              style: const TextStyle(
                color: TemaApp.textoPrimario,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('$ocupado / $capacidad',
                    style: const TextStyle(
                        color: TemaApp.textoSecundario, fontSize: 12)),
                Text('${(porcentaje * 100).toInt()}%',
                    style: TextStyle(
                      color: porcentaje > 0.8
                          ? TemaApp.badgeRojo
                          : TemaApp.verdeConfirmacion,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    )),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: TemaApp.bordeRedondeado4,
              child: LinearProgressIndicator(
                value: porcentaje,
                backgroundColor: TemaApp.fondoPrincipal,
                color: porcentaje > 0.8
                    ? TemaApp.badgeRojo
                    : TemaApp.acento,
                minHeight: 6,
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
}
