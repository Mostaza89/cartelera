import 'package:flutter/material.dart';
import 'package:cartelera_cine/tema/tema_app.dart';

/// ============================================================
/// SelectorHorarios — Widget horizontal para elegir horarios.
/// Muestra pastillas con hora, borde púrpura cuando está activa.
/// ============================================================
class SelectorHorarios extends StatelessWidget {
  final List<String> horarios;
  final String horarioSeleccionado;
  final ValueChanged<String> alSeleccionar;

  const SelectorHorarios({
    super.key,
    required this.horarios,
    required this.horarioSeleccionado,
    required this.alSeleccionar,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Etiqueta de sección
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            'HORARIOS DISPONIBLES',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  letterSpacing: 2,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        const SizedBox(height: 16),

        // Lista horizontal de horarios
        SizedBox(
          height: 52,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: horarios.length,
            itemBuilder: (context, index) {
              final horario = horarios[index];
              final estaSeleccionado = horario == horarioSeleccionado;

              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => alSeleccionar(horario),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      decoration: BoxDecoration(
                        color: estaSeleccionado
                            ? TemaApp.acento.withValues(alpha: 0.15)
                            : Colors.transparent,
                        border: Border.all(
                          color: estaSeleccionado
                              ? TemaApp.acento
                              : TemaApp.bordeSutil,
                          width: estaSeleccionado ? 1.5 : 1,
                        ),
                        borderRadius: TemaApp.bordeRedondeado12,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        horario,
                        style: TextStyle(
                          color: estaSeleccionado
                              ? TemaApp.acento
                              : TemaApp.textoSecundario,
                          fontWeight: estaSeleccionado
                              ? FontWeight.w700
                              : FontWeight.w500,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
