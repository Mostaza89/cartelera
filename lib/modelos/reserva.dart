import 'dart:math';
import 'package:cartelera_cine/modelos/pelicula.dart';
import 'package:cartelera_cine/modelos/asiento.dart';

/// ============================================================
/// Modelo: Reserva
/// Representa el resumen de una compra de boletos confirmada.
/// ============================================================
class Reserva {
  final String codigo; // Ej: "CS-9283-XK"
  final Pelicula pelicula;
  final String horario;
  final List<Asiento> asientosSeleccionados;
  final double precioTotal;
  final String nombreCine;
  final String sala;

  Reserva({
    required this.codigo,
    required this.pelicula,
    required this.horario,
    required this.asientosSeleccionados,
    required this.precioTotal,
    this.nombreCine = 'CINESTAR PREMIUM',
    this.sala = 'Sala 4 • 2D Atmos',
  });

  /// Genera un código de reserva aleatorio (ej: "CS-9283-XK").
  static String generarCodigo() {
    final random = Random();
    final numeros = (1000 + random.nextInt(9000)).toString();
    final letras = String.fromCharCodes(
      List.generate(2, (_) => 65 + random.nextInt(26)),
    );
    return 'CS-$numeros-$letras';
  }

  /// Texto con las etiquetas de los asientos, separados por coma.
  String get etiquetasAsientos =>
      asientosSeleccionados.map((a) => a.etiqueta).join(', ');
}
