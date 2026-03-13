import 'package:flutter/material.dart';
import 'package:cartelera_cine/modelos/reserva.dart';
import 'package:cartelera_cine/tema/tema_app.dart';
import 'package:cartelera_cine/widgets/tarjeta_confirmacion.dart';

/// ============================================================
/// PantallaConfirmacion — Muestra la reserva confirmada.
/// Card centrada con datos del ticket, código QR y botón.
/// ============================================================
class PantallaConfirmacion extends StatelessWidget {
  final Reserva reserva;

  const PantallaConfirmacion({super.key, required this.reserva});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TemaApp.fondoPrincipal,
      body: SafeArea(
        child: SingleChildScrollView(
          child: TarjetaConfirmacion(
            reserva: reserva,
            alVolverInicio: () {
              // Regresar a la pantalla de inicio
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
        ),
      ),
    );
  }
}
