import 'package:flutter/material.dart';
import 'package:cartelera_cine/modelos/reserva.dart';
import 'package:cartelera_cine/tema/tema_app.dart';

/// ============================================================
/// TarjetaTicket — Card de ticket para "My Bookings".
/// Muestra poster, título, badge CONFIRMED, fecha, sala, QR.
/// ============================================================
class TarjetaTicket extends StatelessWidget {
  final Reserva reserva;
  final VoidCallback? alPresionarVerTicket;

  const TarjetaTicket({
    super.key,
    required this.reserva,
    this.alPresionarVerTicket,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: TemaApp.superficie,
        borderRadius: TemaApp.bordeRedondeado16,
        border: Border.all(color: TemaApp.bordeSutil),
      ),
      child: Row(
        children: [
          // ─── Poster de la película ───
          ClipRRect(
            borderRadius: TemaApp.bordeRedondeado12,
            child: Image.network(
              reserva.pelicula.urlPoster,
              width: 100,
              height: 140,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 100,
                height: 140,
                color: TemaApp.fondoPrincipal,
                child: const Icon(Icons.movie_outlined,
                    color: TemaApp.textoSecundario, size: 40),
              ),
            ),
          ),
          const SizedBox(width: 20),

          // ─── Info del ticket ───
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Título + Badge
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        reserva.pelicula.titulo,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: TemaApp.verdeConfirmacion.withValues(alpha: 0.15),
                        borderRadius: TemaApp.bordeRedondeado8,
                        border: Border.all(
                          color: TemaApp.verdeConfirmacion.withValues(alpha: 0.5),
                        ),
                      ),
                      child: const Text(
                        'CONFIRMED',
                        style: TextStyle(
                          color: TemaApp.verdeConfirmacion,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Fecha y Hora
                Row(
                  children: [
                    _buildInfoLabel('DATE & TIME'),
                    const SizedBox(width: 40),
                    _buildInfoLabel('LOCATION'),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '${_fechaFormateada()} • ${reserva.horario}',
                      style: const TextStyle(
                        color: TemaApp.textoPrimario,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 24),
                    Text(
                      '${reserva.sala} • ${reserva.nombreCine}',
                      style: const TextStyle(
                        color: TemaApp.textoPrimario,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Asientos
                _buildInfoLabel('SEATS'),
                const SizedBox(height: 4),
                Text(
                  reserva.etiquetasAsientos,
                  style: const TextStyle(
                    color: TemaApp.textoPrimario,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 14),

                // Botones
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {},
                      child: Row(
                        children: [
                          Icon(Icons.calendar_today_rounded,
                              color: TemaApp.acento, size: 14),
                          const SizedBox(width: 6),
                          Text(
                            'Add to Calendar',
                            style: TextStyle(
                              color: TemaApp.acento,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: alPresionarVerTicket,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: TemaApp.acento),
                          borderRadius: TemaApp.bordeRedondeado8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.confirmation_number_rounded,
                                color: TemaApp.acento, size: 14),
                            const SizedBox(width: 6),
                            Text(
                              'Show Ticket',
                              style: TextStyle(
                                color: TemaApp.acento,
                                fontSize: 12,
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

          const SizedBox(width: 16),

          // ─── QR Code placeholder ───
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: TemaApp.bordeRedondeado12,
            ),
            child: const Center(
              child: Icon(Icons.qr_code_2_rounded,
                  color: Colors.black87, size: 60),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoLabel(String texto) {
    return Text(
      texto,
      style: const TextStyle(
        color: TemaApp.textoSecundario,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1,
      ),
    );
  }

  String _fechaFormateada() {
    final ahora = DateTime.now();
    final meses = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final dias = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${dias[ahora.weekday - 1]}, ${ahora.day} ${meses[ahora.month - 1]}';
  }
}
