import 'package:flutter/material.dart';
import 'package:cartelera_cine/modelos/reserva.dart';
import 'package:cartelera_cine/tema/tema_app.dart';

/// ============================================================
/// TarjetaConfirmacion — Card centrada de reserva confirmada.
/// Muestra check, datos del ticket, código QR ficticio y botones.
/// ============================================================
class TarjetaConfirmacion extends StatelessWidget {
  final Reserva reserva;
  final VoidCallback alVolverInicio;

  const TarjetaConfirmacion({
    super.key,
    required this.reserva,
    required this.alVolverInicio,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 420,
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: TemaApp.superficie,
          borderRadius: TemaApp.bordeRedondeado24,
          border: Border.all(color: TemaApp.bordeSutil),
          boxShadow: TemaApp.sombraCard,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ─── Icono de check ───
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: TemaApp.verdeConfirmacion.withValues(alpha: 0.15),
              ),
              child: const Icon(
                Icons.check_rounded,
                color: TemaApp.verdeConfirmacion,
                size: 36,
              ),
            ),
            const SizedBox(height: 20),

            // ─── Título ───
            Text(
              '¡Reserva Confirmada!',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 6),

            // ─── Subtítulo del cine ───
            Text(
              reserva.nombreCine,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    letterSpacing: 2,
                    fontSize: 12,
                  ),
            ),
            const SizedBox(height: 24),

            // ─── Separador ───
            Divider(color: TemaApp.bordeSutil, height: 1),
            const SizedBox(height: 24),

            // ─── Label PELÍCULA ───
            Text(
              'PELÍCULA',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: TemaApp.acento,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              reserva.pelicula.titulo,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            // ─── Hora y Asientos ───
            Divider(color: TemaApp.bordeSutil, height: 1),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildInfoItem(context, 'HORA', reserva.horario),
                _buildInfoItem(
                    context, 'ASIENTOS', reserva.etiquetasAsientos),
              ],
            ),
            const SizedBox(height: 24),

            // ─── Código de reserva ───
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: TemaApp.fondoPrincipal,
                borderRadius: TemaApp.bordeRedondeado16,
                border: Border.all(color: TemaApp.bordeSutil),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CÓDIGO DE RESERVA',
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(
                                letterSpacing: 1.5,
                                fontSize: 10,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          reserva.codigo,
                          style: const TextStyle(
                            color: TemaApp.verdeConfirmacion,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // QR ficticio
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: TemaApp.superficie,
                      borderRadius: TemaApp.bordeRedondeado8,
                      border: Border.all(color: TemaApp.bordeSutil),
                    ),
                    child: const Icon(
                      Icons.qr_code_2_rounded,
                      color: TemaApp.textoPrimario,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // ─── Botón "Volver al Inicio" ───
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: alVolverInicio,
                style: ElevatedButton.styleFrom(
                  backgroundColor: TemaApp.acento,
                  shape: RoundedRectangleBorder(
                    borderRadius: TemaApp.bordeRedondeado16,
                  ),
                ),
                child: const Text(
                  'Volver al Inicio',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ─── Link "Descargar Ticket PDF" ───
            TextButton(
              onPressed: () {},
              child: const Text(
                'Descargar Ticket PDF',
                style: TextStyle(
                  color: TemaApp.textoSecundario,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ─── Pie de página ───
            Text(
              'Se ha enviado una copia de tu reserva a tu correo electrónico.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    color: TemaApp.textoSecundario.withValues(alpha: 0.7),
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(BuildContext context, String label, String valor) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                letterSpacing: 1.5,
                fontSize: 11,
              ),
        ),
        const SizedBox(height: 6),
        Text(
          valor,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}
