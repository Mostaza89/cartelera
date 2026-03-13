// Modelo: Asiento
// Representa un asiento individual en la sala de cine.

/// Estados posibles de un asiento.
enum EstadoAsiento { disponible, ocupado, seleccionado }

class Asiento {
  final int fila;
  final int columna;
  final String etiqueta; // Ej: "A5", "B3"
  EstadoAsiento estado;

  Asiento({
    required this.fila,
    required this.columna,
    required this.etiqueta,
    this.estado = EstadoAsiento.disponible,
  });

  /// Verifica si el asiento puede ser seleccionado.
  bool get estaDisponible => estado == EstadoAsiento.disponible;

  /// Verifica si el asiento está seleccionado.
  bool get estaSeleccionado => estado == EstadoAsiento.seleccionado;

  /// Verifica si el asiento está ocupado.
  bool get estaOcupado => estado == EstadoAsiento.ocupado;

  /// Alterna el estado entre disponible y seleccionado.
  void alternarSeleccion() {
    if (estado == EstadoAsiento.disponible) {
      estado = EstadoAsiento.seleccionado;
    } else if (estado == EstadoAsiento.seleccionado) {
      estado = EstadoAsiento.disponible;
    }
    // Si está ocupado, no se puede cambiar
  }
}
