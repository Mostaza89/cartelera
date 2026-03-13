import 'package:flutter/material.dart';
import 'package:cartelera_cine/modelos/asiento.dart';
import 'package:cartelera_cine/tema/tema_app.dart';

/// ============================================================
/// GrillaAsientos — Grid interactivo de asientos de cine.
/// 3 secciones separadas por pasillos con leyenda de colores.
/// ============================================================
class GrillaAsientos extends StatelessWidget {
  final List<List<Asiento>> seccionIzquierda;
  final List<List<Asiento>> seccionCentral;
  final List<List<Asiento>> seccionDerecha;
  final ValueChanged<Asiento> alPresionarAsiento;

  const GrillaAsientos({
    super.key,
    required this.seccionIzquierda,
    required this.seccionCentral,
    required this.seccionDerecha,
    required this.alPresionarAsiento,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ─── Indicador de PANTALLA ───
        _buildIndicadorPantalla(context),
        const SizedBox(height: 40),

        // ─── Grid de asientos ───
        ...List.generate(_obtenerFilas(), (fila) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Sección izquierda
                ..._buildFilaSeccion(fila, seccionIzquierda),
                const SizedBox(width: 24),
                // Sección central
                ..._buildFilaSeccion(fila, seccionCentral),
                const SizedBox(width: 24),
                // Sección derecha
                ..._buildFilaSeccion(fila, seccionDerecha),
              ],
            ),
          );
        }),

        const SizedBox(height: 32),

        // ─── Leyenda ───
        _buildLeyenda(),
      ],
    );
  }

  int _obtenerFilas() {
    return [
      seccionIzquierda.length,
      seccionCentral.length,
      seccionDerecha.length,
    ].reduce((a, b) => a > b ? a : b);
  }

  List<Widget> _buildFilaSeccion(int fila, List<List<Asiento>> seccion) {
    if (fila >= seccion.length) {
      // Fila vacía si esta sección tiene menos filas
      final dummyCols = seccion.isNotEmpty ? seccion.first.length : 2;
      return List.generate(
        dummyCols,
        (_) => const SizedBox(width: 44, height: 40),
      );
    }

    return seccion[fila].map((asiento) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: _buildAsientoWidget(asiento),
      );
    }).toList();
  }

  Widget _buildAsientoWidget(Asiento asiento) {
    Color colorFondo;
    Color? colorBorde;
    Widget? contenido;

    switch (asiento.estado) {
      case EstadoAsiento.disponible:
        colorFondo = TemaApp.textoSecundario.withValues(alpha: 0.2);
        break;
      case EstadoAsiento.seleccionado:
        colorFondo = TemaApp.acento;
        colorBorde = TemaApp.acentoClaro;
        contenido = Text(
          asiento.etiqueta,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        );
        break;
      case EstadoAsiento.ocupado:
        colorFondo = TemaApp.textoSecundario.withValues(alpha: 0.08);
        break;
    }

    return MouseRegion(
      cursor: asiento.estaOcupado
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          if (!asiento.estaOcupado) {
            alPresionarAsiento(asiento);
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: colorFondo,
            borderRadius: TemaApp.bordeRedondeado8,
            border: colorBorde != null
                ? Border.all(color: colorBorde, width: 1.5)
                : null,
            boxShadow: asiento.estaSeleccionado
                ? [
                    BoxShadow(
                      color: TemaApp.acento.withValues(alpha: 0.5),
                      blurRadius: 10,
                    )
                  ]
                : [],
          ),
          child: Center(child: contenido),
        ),
      ),
    );
  }

  Widget _buildIndicadorPantalla(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 50),
      child: Column(
        children: [
          Container(
            height: 4,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.transparent, TemaApp.acento, Colors.transparent],
              ),
              borderRadius: TemaApp.bordeRedondeado4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'P A N T A L L A',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  letterSpacing: 6,
                  color: TemaApp.textoSecundario.withValues(alpha: 0.6),
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeyenda() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _itemLeyenda(
            TemaApp.textoSecundario.withValues(alpha: 0.2), 'Disponible'),
        const SizedBox(width: 24),
        _itemLeyenda(TemaApp.acento, 'Seleccionado'),
        const SizedBox(width: 24),
        _itemLeyenda(
            TemaApp.textoSecundario.withValues(alpha: 0.08), 'Ocupado'),
      ],
    );
  }

  Widget _itemLeyenda(Color color, String texto) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: TemaApp.bordeRedondeado4,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          texto,
          style: const TextStyle(
            color: TemaApp.textoSecundario,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
