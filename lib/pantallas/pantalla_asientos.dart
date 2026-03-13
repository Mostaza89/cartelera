import 'package:flutter/material.dart';
import 'package:cartelera_cine/modelos/pelicula.dart';
import 'package:cartelera_cine/modelos/asiento.dart';
import 'package:cartelera_cine/modelos/reserva.dart';
import 'package:cartelera_cine/tema/tema_app.dart';
import 'package:cartelera_cine/widgets/grilla_asientos.dart';
import 'package:cartelera_cine/widgets/selector_horarios.dart';
import 'package:cartelera_cine/pantallas/pantalla_confirmacion.dart';

/// ============================================================
/// PantallaAsientos — Selección de asientos y horarios.
/// Grid interactivo con 3 secciones, selector de horario y
/// barra inferior con total y botón de confirmar.
/// ============================================================
class PantallaAsientos extends StatefulWidget {
  final Pelicula pelicula;
  final ValueChanged<Reserva>? alConfirmarReserva;

  const PantallaAsientos({
    super.key,
    required this.pelicula,
    this.alConfirmarReserva,
  });

  @override
  State<PantallaAsientos> createState() => _PantallaAsientosState();
}

class _PantallaAsientosState extends State<PantallaAsientos> {
  late String _horarioSeleccionado;
  late List<List<Asiento>> _seccionIzquierda;
  late List<List<Asiento>> _seccionCentral;
  late List<List<Asiento>> _seccionDerecha;

  // Precio por asiento (simulado)
  static const double _precioPorAsiento = 7250;

  @override
  void initState() {
    super.initState();
    _horarioSeleccionado = widget.pelicula.horarios.isNotEmpty
        ? widget.pelicula.horarios.first
        : '';
    _inicializarAsientos();
  }

  /// Genera la distribución de asientos en 3 secciones.
  void _inicializarAsientos() {
    // Sección izquierda: 2 columnas, 5 filas
    _seccionIzquierda = _generarSeccion(5, 2, ocupadosAleatorios: [
      [0, 1], [2, 0], [2, 1],
    ]);

    // Sección central: 4 columnas, 5 filas
    _seccionCentral = _generarSeccion(5, 4, ocupadosAleatorios: [
      [1, 2], [1, 3], [3, 0], [3, 1], [3, 2], [3, 3], [4, 2], [4, 3],
    ]);

    // Sección derecha: 2 columnas, 5 filas
    _seccionDerecha = _generarSeccion(5, 2, ocupadosAleatorios: [
      [0, 0], [3, 0], [3, 1],
    ]);
  }

  List<List<Asiento>> _generarSeccion(int filas, int columnas,
      {List<List<int>> ocupadosAleatorios = const []}) {
    return List.generate(filas, (fila) {
      return List.generate(columnas, (col) {
        final estaOcupado = ocupadosAleatorios
            .any((pos) => pos[0] == fila && pos[1] == col);
        return Asiento(
          fila: fila,
          columna: col,
          etiqueta: '${String.fromCharCode(65 + fila)}${col + 1}',
          estado: estaOcupado
              ? EstadoAsiento.ocupado
              : EstadoAsiento.disponible,
        );
      });
    });
  }

  List<Asiento> get _asientosSeleccionados {
    final todos = [
      ..._seccionIzquierda.expand((fila) => fila),
      ..._seccionCentral.expand((fila) => fila),
      ..._seccionDerecha.expand((fila) => fila),
    ];
    return todos.where((a) => a.estaSeleccionado).toList();
  }

  double get _precioTotal => _asientosSeleccionados.length * _precioPorAsiento;

  void _alPresionarAsiento(Asiento asiento) {
    setState(() {
      asiento.alternarSeleccion();
    });
  }

  void _confirmarReserva() {
    if (_asientosSeleccionados.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Selecciona al menos un asiento.'),
          backgroundColor: TemaApp.superficie,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: TemaApp.bordeRedondeado12,
          ),
        ),
      );
      return;
    }

    if (_horarioSeleccionado.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Selecciona un horario.'),
          backgroundColor: TemaApp.superficie,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: TemaApp.bordeRedondeado12,
          ),
        ),
      );
      return;
    }

    final reserva = Reserva(
      codigo: Reserva.generarCodigo(),
      pelicula: widget.pelicula,
      horario: _horarioSeleccionado,
      asientosSeleccionados: _asientosSeleccionados,
      precioTotal: _precioTotal,
    );

    // ─── GUARDAR reserva en estado global ───
    widget.alConfirmarReserva?.call(reserva);

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            PantallaConfirmacion(reserva: reserva),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TemaApp.fondoPrincipal,
      appBar: AppBar(
        backgroundColor: TemaApp.fondoPrincipal,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: TemaApp.textoPrimario, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Selección de Asientos',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(
              'Cine Hoyts • Sala 4 • 2D Atmos',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    color: TemaApp.textoSecundario,
                  ),
            ),
          ],
        ),
        actions: [
          Container(
            width: 40,
            height: 40,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: TemaApp.acento.withValues(alpha: 0.2),
              border: Border.all(
                  color: TemaApp.acento.withValues(alpha: 0.5)),
            ),
            child: const Icon(Icons.info_outline_rounded,
                color: TemaApp.acento, size: 20),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              children: [
                const SizedBox(height: 32),

                // ─── Grid de asientos ───
                Expanded(
                  child: SingleChildScrollView(
                    child: GrillaAsientos(
                      seccionIzquierda: _seccionIzquierda,
                      seccionCentral: _seccionCentral,
                      seccionDerecha: _seccionDerecha,
                      alPresionarAsiento: _alPresionarAsiento,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // ─── Selector de horarios ───
                SelectorHorarios(
                  horarios: widget.pelicula.horarios,
                  horarioSeleccionado: _horarioSeleccionado,
                  alSeleccionar: (horario) {
                    setState(() => _horarioSeleccionado = horario);
                  },
                ),

                const SizedBox(height: 16),

                // ─── Barra inferior ───
                _buildBarraInferior(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBarraInferior() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: TemaApp.superficie,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(24),
        ),
        border: Border(
          top: BorderSide(color: TemaApp.bordeSutil),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Info de asientos y precio
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_asientosSeleccionados.length} Asientos seleccionados',
                style: const TextStyle(
                  color: TemaApp.textoSecundario,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '\$${_precioTotal.toStringAsFixed(0)}',
                style: Theme.of(context)
                    .textTheme
                    .displayMedium
                    ?.copyWith(fontSize: 28),
              ),
            ],
          ),

          // Botón confirmar
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: _confirmarReserva,
              style: ElevatedButton.styleFrom(
                backgroundColor: TemaApp.acento,
                padding: const EdgeInsets.symmetric(horizontal: 32),
                shape: RoundedRectangleBorder(
                  borderRadius: TemaApp.bordeRedondeado24,
                ),
                elevation: 0,
              ),
              child: const Text(
                'Confirmar Reserva',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
